#!/bin/bash
# Run with an optional installation path to test without any checkout.
set -euo pipefail
root=$(mktemp -d /tmp/swiftlets-cli.XXXXXXXX)
pid=
cleanup() {
    local status=$?
    if [[ -n "$pid" ]]; then
        kill "$pid" 2>/dev/null || true
        wait "$pid" 2>/dev/null || true
    fi
    if [[ $status != 0 && -f "$root/server.log" ]]; then tail -20 "$root/server.log"; fi
    rm -rf "$root"
}
trap cleanup EXIT
if [[ $# == 0 ]]; then
    SWIFTLETS_BUILD_CONFIGURATION=debug "$(dirname "$0")/../install-cli.sh" "$root/install"
else
    cp -R "$1" "$root/install"
fi
mv "$root/install" "$root/Swiftlets Tools"
for tool in swiftlets swiftlets-server; do
    version=$("$root/Swiftlets Tools/$tool" --version)
    if [[ "$version" != "0.3.0" ]]; then
        echo "Expected $tool 0.3.0, got $version" >&2
        exit 1
    fi
done
mkdir "$root/fake" "$root/My Sites"
export PATH="$root/fake:$root/Swiftlets Tools:$PATH"
export TRAP_FILE="$root/wrong-server"
cat > "$root/fake/swiftlets-server" <<'SH'
#!/bin/sh
touch "$TRAP_FILE"
exit 99
SH
chmod +x "$root/fake/swiftlets-server"
port=$((18000 + RANDOM % 12000))
base="http://127.0.0.1:$port"
fetch() { curl --noproxy '*' -fsS --max-time 10 "$base$1"; }
missing() {
    local code
    code=$(curl --noproxy '*' -sS --max-time 5 -o /dev/null -w '%{http_code}' "$base$1")
    [[ "$code" == 404 ]]
}
start() {
    swiftlets serve --port "$port" > "$root/server.log" 2>&1 &
    pid=$!
    for attempt in {1..100}; do
        kill -0 "$pid" || return 1
        if fetch / > "$root/home" 2>/dev/null; then break; fi
        sleep 0.1
    done
    grep -Fq '<title>My Website</title>' "$root/home"
    grep -Fq '<h1>Hello, World!</h1><p>Welcome to my website.</p>' "$root/home"
    test ! -e "$TRAP_FILE"
}
stop() {
    kill -TERM "$pid"
    wait "$pid" || true
    pid=
    if fetch / >/dev/null 2>&1; then
        echo 'Server still listening after terminating serve' >&2
        exit 1
    fi
}

cd "$root/My Sites"
swiftlets new "My Website"
cd "My Website"
[[ -d .git && ! -e Makefile && ! -e Package.swift && ! -e web/bin ]]
swiftlets build
start
missing /src/index.swift
missing /index.webbin
echo 'PASS: relocated new, build and serve'

mkdir -p "src/first page/shared" src/second
cat > "src/first page/shared/Title Text.swift" <<'SWIFT'
let sharedTitle = "First page"
SWIFT
cat > "src/first page/index.swift" <<'SWIFT'
import Swiftlets
@main
struct Page: SwiftletMain {
    var title = "First"
    var body: some HTMLElement { H1(sharedTitle) }
}
SWIFT
sed 's/H1(sharedTitle)/H1("Second page")/' "src/first page/index.swift" > src/second/index.swift
swiftlets build
fetch /first%20page/ | grep -Fq 'First page'
fetch /second/ | grep -Fq 'Second page'
missing /first%20page/index.webbin
missing /first%20page/index.swift
test ! -e "bin/first page/shared/Title Text"
echo 'let sharedTitle = "Changed page"' > "src/first page/shared/Title Text.swift"
swiftlets build > "$root/rebuild"
grep -Fq 'Built: 1  Skipped: 2' "$root/rebuild"
fetch /first%20page/ | grep -Fq 'Changed page'
echo 'PASS: nested routes, spaces and shared component rebuild'

echo asset > web/second/keep.txt
echo custom > bin/second/keep
chmod +x bin/second/keep
echo custom > web/second/keep.webbin
rm src/second/index.swift src/index.swift
swiftlets build
missing /
missing /second/
[[ ! -e bin/index && ! -e web/index.webbin && ! -e bin/second/index && ! -e web/second/index.webbin ]]
build-site . --clean
[[ ! -e "bin/first page/index" && ! -e "web/first page/index.webbin" ]]
grep -qx asset web/second/keep.txt
grep -qx custom bin/second/keep
grep -qx custom web/second/keep.webbin
echo 'PASS: deleted pages and nested clean preserve custom files'
# Keep a working home page while checking that the listener disappears.
sed 's/H1(sharedTitle)/H1("Welcome to Swiftlets!")/' "src/first page/index.swift" > src/index.swift
swiftlets build index
fetch / | grep -Fq 'Welcome to Swiftlets!'
stop
echo 'PASS: stopping serve releases its port'

# An author's replacement at a generated path must survive both rebuild and clean.
echo replacement > bin/index
if swiftlets build index; then echo "build replaced a custom file" >&2; exit 1; fi
build-site . --clean
grep -qx replacement bin/index
test ! -e web/index.webbin
echo 'PASS: edited outputs are protected'

mkdir "$root/empty"
cd "$root/empty"
swiftlets init
swiftlets build --clean
rm -rf bin .build
test -f web/index.webbin
swiftlets build
[[ -x bin/index && -f .build/swiftlets-routes/index.route ]]
start
stop
echo 'PASS: rebuild from sources and generated markers alone'

rm -rf bin .build
echo handwritten > web/index.webbin
if swiftlets build; then echo "build replaced a custom marker" >&2; exit 1; fi
grep -qx handwritten web/index.webbin
test ! -e bin/index
echo 'PASS: untracked handwritten marker is protected'

mkdir -p "$root/existing/src"
cd "$root/existing"
echo original > src/index.swift
echo other > src/keep.txt
if swiftlets init; then echo "init overwrote an existing page" >&2; exit 1; fi
grep -qx original src/index.swift
[[ ! -e .gitignore && ! -e web && ! -e README.md ]]
swiftlets init --force
grep -Fq 'H1("Hello, World!")' src/index.swift
grep -qx other src/keep.txt
cd "$root"
swiftlets new 'site & sample' --skip-git
cd 'site & sample'
test ! -e .git
mv src/index.swift src/media.swift
swiftlets build media
test -x bin/media
test -s web/media.webbin
echo 'PASS: init, clean rebuild, overwrite protection and explicit force'
