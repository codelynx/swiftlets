# RFC — Bound route processes, request bodies and output

**Status** — Revised for implementation · 31 December 2026

**Base** — [Server path and process I/O patch](server-paths-and-process-io.md), `ca8cb44`

**Public deployment remains on hold pending implementation review.**

## Scope and evidence

The reviewer observed 60 concurrent route processes for 60 slow requests. Keep static requests responsive and reject excess dynamic work immediately. Start with 32 slots so a burst of 20 requests allowed by the sample nginx configuration can fit on an idle server. The reviewer measured up to 17 MB per contact route with a 1 MiB form on macOS. Thirty-two such children would use about 544 MB before server overhead on the documented 2 GB host. This estimate is specific to that workload.

Three standalone runs per payload on Amazon Linux 2 ARM64 measured the portfolio contact executable with `wait4`. A 64-byte form used 20,088–20,344 KiB peak RSS and took 4–5 ms. A 1 MiB form used 32,128–32,600 KiB and took 259–270 ms. Summing 32 peak RSS values gives about 1 GiB, double-counts shared pages and omits server memory. These tests used a 6 GiB container. Validate total memory on the 2 GB deployment host before release.

The first prerequisite was verified with the approved launcher on Amazon Linux 2 ARM64 and Swift 6.0.3. A native route reported server PID 2620 in group 2, child PID 2631 leading group 2631, and grandchild PID 2635 in group 2631. The reviewer observed the same isolation on macOS. The implementation checks group ownership at runtime before sending a group signal.

The detached-child test exposed an additional Linux constraint. A descendant inherited Foundation’s exit-monitor socket, delaying reaping of the direct child. On Linux, [RouteLauncher](../../../Sources/RouteLauncher/RouteLauncher.c) now creates the group and performs a direct exec and waitpid. The final launcher also passed the group check. macOS retains Foundation Process. Each admitted worker uses nonblocking pipes and poll to service both outputs and stdin without waiting on a NIO event loop.

## Policy

On Linux, route children run at a nice value 10 higher than the server's (capped at 19) to give the HTTP event loops more CPU time. The two-vCPU EC2 systemd service sets `SWIFTLETS_MAX_CHILDREN=16`. The server default remains 32.

Limits are inclusive. Configure only the first three settings through the server environment. Reject invalid, nonpositive or overflowing values at startup. Keep the remaining settings fixed.

| Environment variable or constant | Default | On excess |
| --- | ---: | --- |
| `SWIFTLETS_MAX_CHILDREN` | 32 | 503 with `Retry-After: 1`, no queue |
| `SWIFTLETS_MAX_BODY_BYTES` | 1 MiB | 413 |
| `SWIFTLETS_ROUTE_TIMEOUT_MS` | 30000 | 504 and terminate the route group |
| Buffered body bytes across all channels | 16 MiB | 503 with `Retry-After: 1` |
| Body receipt from request head | 15 seconds | 408 |
| Rejected upload drain | 1 second | Close connection |
| Output drain after route exit | 1 second | Close remaining pipes and use collected output |
| Raw stdout before response decoding | 4 MiB | 502 and terminate the route group |
| Diagnostic tail | 16 KiB | Keep draining stderr and mark truncation |
| Termination grace | 1 second | Force termination of surviving group members |

## Admission and HTTP responses

Use a shared counter across all event loops. Inspect Content-Length for early rejection only. Reserve actual body bytes as they arrive, including chunked data, before appending. Empty declarations consume no budget. Release the reservation on rejection, upload disconnect, timeout or handoff once the buffer is discarded. Reject `SWIFTLETS_MAX_BODY_BYTES` above the 16 MiB aggregate limit at startup. Base64 copies, response parsing, static files and client write buffers are outside this counter.

For an early error, send one complete response with Connection close, stop accepting work on that connection, discard further input and close after a bounded drain. Avoid resetting a connection with unread upload data immediately after writing the error. Never dispatch a pipelined request from that connection.

Acquire a dynamic slot before creating route storage, encoding stdin or launching a child. Static files and unresolved paths bypass the process limit. Count launching and terminating children. A failed launch returns its slot. Do not queue work or wait for capacity on an event loop.

## Deadlines and cleanup

Measure elapsed time with a monotonic clock. Start the route deadline at admission and include launch, stdin, stdout, stderr and exit. The first terminal outcome wins. Send no partial stdout. Preserve the successful early-stdin-close behavior and log the diagnostic tail even on nonzero exit. Other execution failures remain HTTP 500.

Once the server observes the direct child exit, it releases the slot, closes stdin and drains stdout and stderr until both reach EOF or one second elapses. Additional output never extends this window. The original route deadline still applies. If it expires during the drain, the server returns HTTP 504 even if the child exited successfully.

On deadline or overflow, respond once, stop I/O and send TERM to the owned process group. Escalate to KILL after the grace period if necessary. Never target the server group or an unrelated new leader. Close server pipe endpoints even when a detached descendant retains its end. Release capacity once the direct child has been reaped. Do not wait indefinitely for descendant EOF or cleanup callbacks. If the direct child remains alive, retain its slot and report the failure. A process cap covers direct route children, not arbitrary descendants.

**Deferred** — Active cancellation on client disconnect and graceful shutdown. The reviewer observed that SwiftNIO pauses reads while a route runs. A disconnect may only become visible at response time. Suppress late writes when closure is known and rely on the route deadline otherwise. Service shutdown remains the responsibility of the service manager.

## Acceptance and release

- Hold two configured slots, check immediate 503 and Retry-After, serve a static file, then verify recovery. Repeat with 60 simultaneous requests at the default cap.
- Exercise exact and excessive declared and chunked bodies, concurrent partial uploads, idle declarations, timeout, rejection delivery and recovery of aggregate capacity.
- Test a blocked writer, an uncooperative child and descendant, and a detached pipe holder. Confirm 504, group termination and slot recovery.
- Verify exact and excessive stdout, noisy stderr beyond 512 KiB, failure diagnostics, failed launch, early stdin close and pipeline ordering.
- Run `swift build`, `swift test`, `./tools/test-server.sh` and `./tools/test-server-limits.sh` on macOS and Linux. Before any release run `./build-server` and verify the binary selected by `./run-site` on loopback. A debug build alone does not update the installed server.
