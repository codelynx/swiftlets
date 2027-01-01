#!/bin/bash
# Run after swift build. Exercise real route executables in an isolated site.
set -euo pipefail
cd "$(dirname "$0")/.."
server="$PWD/.build/debug/swiftlets-server"
site=$(mktemp -d /tmp/swiftlets-http.XXXXXXXX)
pid=
cleanup() {
    if [ -n "$pid" ]; then
        kill "$pid" 2>/dev/null || true
        wait "$pid" 2>/dev/null || true
    fi
    rm -rf "$site"
}
trap cleanup EXIT

mkdir -p "$site/src/docs/.res" "$site/src/.res"
cp sites/ben-portfolio/src/contact.swift "$site/src/"
echo -n shared > "$site/src/.res/footer"
echo -n root > "$site/src/.res/title"
echo -n nearest > "$site/src/docs/.res/title"
cat > "$site/src/docs/index.swift" <<'SWIFT'
import Swiftlets
import Foundation

@main
struct Check: SwiftletMain {
    @JSONBody(default: 7) var number: Int?
    var title = "Check"
    var body: some HTMLElement {
        let context = SwiftletContextKey.current!
        let resources = context.resources
        let heading = try? resources.read(named: "title").string()
        let footer = try? resources.read(named: "footer").string()
        return P("\(context.routePath) \(heading ?? "-") \(footer ?? "-") \(number ?? -1)")
    }
}
SWIFT
./build-site "$site"
cd "$site"
echo public > web/health.txt
echo private > src/private.txt
ln -s ../src/private.txt web/alias.txt
ln -s ../src web/linked
ln -s contact.webbin web/marker.webbin
touch web/linked-bin.webbin web/duplex.webbin
ln -s contact bin/linked-bin
# This child fills stderr before consuming stdin, then sends a response.
cat > bin/duplex <<'SH'
#!/bin/bash
printf '%0262144d' 0 >&2
cat > /dev/null
printf 'complete'
SH
cat > bin/failing <<'SH'
#!/bin/bash
echo 'fixture diagnostic before exit' >&2
exit 3
SH
cat > bin/ignore-input <<'SH'
#!/bin/bash
printf 'ignored'
SH
chmod +x bin/duplex bin/failing bin/ignore-input
touch web/failing.webbin web/ignore-input.webbin web/signal.webbin
# Inspect the inherited disposition before a shell or Swift runtime can change it.
clang -x c -o bin/signal - <<'C'
#include <signal.h>
#include <stdio.h>
int main(void) {
    struct sigaction action;
    if (sigaction(SIGPIPE, NULL, &action) != 0) return 1;
    puts(action.sa_handler == SIG_DFL ? "default" : "ignored");
    return 0;
}
C
port=$((13000 + RANDOM % 13000))
base="http://127.0.0.1:$port"
"$server" . --host 127.0.0.1 --port "$port" --debug > server.log 2>&1 &
pid=$!
fetch() { curl --noproxy '*' -fsS --max-time 10 "$@"; }
for attempt in {1..100}; do
    if ! kill -0 "$pid" 2>/dev/null; then cat server.log; exit 1; fi
    if fetch "$base/health.txt" > ready 2>/dev/null; then break; fi
    sleep 0.1
done
grep -qx public ready

for path in /../src/private.txt /%2e%2e/src/private.txt /alias.txt /linked/private.txt /contact.webbin /marker /linked-bin; do
    status=$(curl --noproxy '*' -sS --max-time 5 --path-as-is -o response -w '%{http_code}' "$base$path")
    if [ "$status" != 404 ]; then echo "Unexpected HTTP $status for $path" >&2; exit 1; fi
done

fetch -H 'Content-Type: application/json' -d 42 "$base/docs?lang=en" > response
grep -Fq '/docs nearest shared 42' response
fetch -H 'Content-Type: application/json' -d '' "$base/docs/" > response
grep -Fq '/docs/ nearest shared 7' response

mv src/docs/.res src/docs/saved
fetch "$base/docs" > response
grep -Fq '/docs root shared 7' response
ln -s saved src/docs/.res
status=$(curl --noproxy '*' -sS --max-time 5 -o response -w '%{http_code}' "$base/docs")
test "$status" = 500
grep -F 'Resource directory unavailable' server.log | grep -Fq '/src/docs/.res'
grep -Fq 'Rejected request path' server.log
grep -Fq 'No route found' server.log

fetch "$base/signal" > response
echo "Child SIGPIPE disposition: $(cat response)"
grep -qx default response

if [[ $(uname -s) == Linux ]]; then
    # Linux routes inherit the server's nice value plus 10, capped at 19.
    touch web/priority.webbin
    printf '#!/bin/sh\nexec nice\n' > bin/priority
    chmod +x bin/priority
    parent=$(ps -o ni= -p "$pid" | tr -d ' ')
    expected=$((parent + 10))
    if ((expected > 19)); then expected=19; fi
    child=$(fetch "$base/priority")
    echo "Nice values: server=$parent route=$child"
    test "$child" = "$expected"
    test "$(ps -o ni= -p "$pid" | tr -d ' ')" = "$parent"
fi

fetch -c cookies "$base/contact?set-theme=dark" > response
fetch -b cookies "$base/contact" > response
grep -Fq 'Current theme: dark' response
# Both the request and the rendered response exceed typical pipe capacities.
printf 'name=Ben+Lee&message=C%%2B%%2B+%0262144d+end' 0 > form
fetch --data-binary @form "$base/contact" > response
grep -Fq 'Thanks, Ben Lee!' response
grep -Fq 'C++ ' response
grep -Fq '0000 end' response
test "$(wc -c < response)" -gt 262144
status=$(curl --noproxy '*' -sS --max-time 10 --data-binary @form -o response -w '%{http_code}' "$base/failing")
test "$status" = 500
grep -Fq 'fixture diagnostic before exit' server.log
grep -Fq 'exit(3)' server.log

# Race early exits against stdin delivery. Check every response, including the large POST.
for batch in {1..25}; do
    workers=()
    for slot in {1..8}; do
        fetch "$base/ignore-input" > "result-$slot" &
        workers+=("$!")
    done
    for worker in "${workers[@]}"; do wait "$worker"; done
    for slot in {1..8}; do grep -qx ignored "result-$slot"; done
done
fetch --data-binary @form "$base/ignore-input" > response
grep -qx ignored response

fetch --data-binary @form "$base/duplex" > response
grep -qx complete response
fetch "$base/health.txt" > response
grep -qx public response
echo 'PASS: file boundaries, JSON, route resources, cookies, large forms, failed and early-exit children'
