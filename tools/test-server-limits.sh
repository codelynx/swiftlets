#!/bin/bash
# Run after swift build. Never bind outside loopback.
set -euo pipefail
cd "$(dirname "$0")/.."
server="$PWD/.build/debug/swiftlets-server"
site=$(mktemp -d /tmp/swiftlets-limits-test.XXXXXXXX)
pid=
stop() {
    if [ -n "$pid" ]; then
        kill "$pid" 2>/dev/null || true
        wait "$pid" 2>/dev/null || true
        pid=
    fi
}
cleanup() {
    result=$?
    stop
    if [ "$result" != 0 ] && [ -e server.log ]; then tail -20 server.log | cut -c1-180 >&2; fi
    rm -rf "$site"
}
trap cleanup EXIT
mkdir -p "$site"/{web,bin}
clang tools/fixtures/route-limits.c -o "$site/fixture"
clang tools/fixtures/upload-client.c -o "$site/uploads"
cd "$site"
for route in hold hang detached background exact over noisy ok; do
    cp fixture "bin/$route"
    touch "web/$route.webbin"
done
echo '#!/nonexistent/swiftlets-test-interpreter' > bin/broken
chmod +x bin/broken
touch web/broken.webbin
echo alive > web/health.txt
unset SWIFTLETS_MAX_CHILDREN SWIFTLETS_MAX_BODY_BYTES SWIFTLETS_ROUTE_TIMEOUT_MS
port=$((13000 + RANDOM % 13000))
base="http://127.0.0.1:$port"
fetch() { curl --noproxy '*' -sS --max-time 12 -H 'Expect:' "$@"; }
start() {
    stop
    env "$@" "$server" . --host 127.0.0.1 --port "$port" > server.log 2>&1 &
    pid=$!
    for attempt in {1..150}; do
        kill -0 "$pid" || return 1
        if fetch -f "$base/health.txt" > ready 2>/dev/null && grep -qx alive ready; then return; fi
        sleep 0.05
    done
    return 1
}
expect() {
    local expected=$1 actual
    shift
    actual=$(fetch -o response -D headers -w '%{http_code}' "$@")
    if [ "$actual" != "$expected" ]; then echo "Expected $expected, got $actual for $*" >&2; exit 1; fi
}
burst() {
    local limit=$1 total=$2
    mkdir -p var/hold
    rm -f var/hold/{ready-*,release} status-*
    workers=()
    for ((i=1;i<=total;i++)); do
        fetch -w '%{http_code}' -o /dev/null "$base/hold" > "status-$i" &
        workers+=("$!")
    done
    for attempt in {1..150}; do
        n=$(find var/hold -name 'ready-*' | wc -l)
        rejected=$(grep -l 503 status-* | wc -l || true)
        if [ "$n" -eq "$limit" ] && [ "$rejected" -eq "$((total-limit))" ]; then break; fi
        sleep 0.03
    done
    test "$n" -eq "$limit"
    expect 503 "$base/ok"
    grep -iq '^Retry-After: 1' headers
    expect 200 "$base/health.txt"
    touch var/hold/release
    for job in "${workers[@]}"; do wait "$job"; done
    test "$(grep -l 200 status-* | wc -l)" -eq "$limit"
    test "$(grep -l 503 status-* | wc -l)" -eq "$((total-limit))"
    expect 200 "$base/ok"
    echo "PASS: $total concurrent requests, $limit admitted, $((total-limit)) rejected, static file available"
}

for invalid in MAX_CHILDREN=0 MAX_BODY_BYTES=-1 MAX_BODY_BYTES=16777217 ROUTE_TIMEOUT_MS=9223372036854775807; do
    env "SWIFTLETS_$invalid" "$server" . --host 127.0.0.1 --port 0 > invalid.log 2>&1 &
    pid=$!
    for attempt in {1..50}; do
        if ! kill -0 "$pid" 2>/dev/null; then break; fi
        sleep 0.05
    done
    if kill -0 "$pid" 2>/dev/null || wait "$pid"; then exit 1; fi
    pid=
    grep -q "SWIFTLETS_${invalid%%=*}" invalid.log
done
echo 'PASS: invalid configuration rejected'

start
burst 32 60
./uploads "$port" &
uploadJob=$!
expect 200 "$base/exact"
test "$(wc -c < response)" -eq 4194304
expect 502 "$base/over"
test "$(wc -c < response)" -lt 100
expect 200 "$base/noisy"
grep -Fq '[truncated]' server.log
grep -Fq latest-diagnostic server.log
if grep -Fq old-diagnostic server.log; then exit 1; fi
echo 'PASS: stdout boundary and truncated stderr'
wait "$uploadJob"

start SWIFTLETS_MAX_CHILDREN=2 SWIFTLETS_MAX_BODY_BYTES=65536
burst 2 3
# The direct child exits with "ok", but its detached child holds both pipes for five seconds.
fetch -f --max-time 3 "$base/background" > response
grep -qx ok response
grep -Fq 'background diagnostic' server.log
echo 'PASS: returned route output before the detached pipe holder exited'
printf '%065536d' 0 > form
cp form excessive
printf x >> excessive
for encoding in 'Transfer-Encoding:' 'Transfer-Encoding: chunked'; do
    expect 200 -H "$encoding" --data-binary @form "$base/ok"
    expect 413 -H "$encoding" --data-binary @excessive "$base/ok"
    grep -iq '^Connection: close' headers
done
echo 'PASS: declared and chunked body boundaries'

start SWIFTLETS_MAX_CHILDREN=1 SWIFTLETS_ROUTE_TIMEOUT_MS=500 SWIFTLETS_MAX_BODY_BYTES=16777216
expect 500 "$base/broken"
expect 200 "$base/ok"
printf '%0262144d' 0 > large
expect 504 --data-binary @large "$base/hang"
expect 503 "$base/ok"
for attempt in {1..60}; do
    if fetch -f "$base/ok" > /dev/null 2>&1; then break; fi
    sleep 0.05
done
expect 200 "$base/ok"
test -s var/hang/heartbeat
before=$(wc -c < var/hang/heartbeat)
sleep 0.2
test "$before" = "$(wc -c < var/hang/heartbeat)"
expect 504 --data-binary @large "$base/detached"
sleep 0.3
expect 200 "$base/ok"
echo 'PASS: failed launch, blocked stdin, group termination and slot recovery with detached pipes'
