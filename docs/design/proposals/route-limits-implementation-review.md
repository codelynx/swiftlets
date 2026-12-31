# RFC — Commit review for route limits and child cleanup

**Decision requested** — Approve the implementation for commit to `develop`, or identify changes required before commit. Public deployment remains on hold.

**Review baseline** — `ca8cb44` · 31 December 2026 · [Agreed scope and limits](route-limits-and-cleanup.md)

## What needs review

The patch limits the number of direct route children and keeps static requests available under load. The most consequential change is how Linux launches and reaps children. Please review that change first, then check the accounting and failure cases below. The design decisions from the previous review stand unless the implementation reveals a problem.

### 1. Linux child ownership

The approved launcher gave each route a separate process group on both platforms. A second test exposed a Linux-specific problem. A detached descendant inherited Foundation’s exit-monitor socket. The direct child had already exited, but the server still considered its slot occupied until the descendant released the descriptor.

The patch keeps Foundation Process on macOS. On Linux, [RouteChild.swift](../../../Sources/SwiftletsServer/RouteChild.swift) prepares the environment and passes the executable, working directory and pipe descriptors to [RouteLauncher.c](../../../Sources/RouteLauncher/RouteLauncher.c). The child creates its process group, connects stdin, stdout and stderr, closes other descriptors and calls execve. The parent uses waitpid for the direct child. The small C target keeps Swift runtime calls out of the post-fork child.

Please check the descriptor cleanup fallback on older kernels, the handling of setup and exec failures, and the interval between checking process-group ownership and sending a signal. The Linux fixture confirmed that the route and grandchild shared a group distinct from the server’s group. It did not exercise identifier reuse.

### 2. Capacity and upload accounting

[ServerLimits.swift](../../../Sources/SwiftletsServer/ServerLimits.swift) shares counters across channels. The [HTTP handler](../../../Sources/SwiftletsServer/main.swift) checks declared lengths early and reserves body memory only as data arrives. It discards input for up to one second after an early error to let the client receive the response.

| Condition | Expected behavior |
| --- | --- |
| All 32 child slots busy | Dynamic request receives 503 with Retry-After of one second. Static files remain available |
| Body exceeds 1 MiB | 413 before route launch |
| Buffered bodies exceed 16 MiB in aggregate | 503 with Retry-After. Idle declarations reserve zero bytes |
| Upload takes longer than 15 seconds | 408 and bounded connection drain |
| Route exceeds 30 seconds | 504 and process-group cleanup |
| Raw stdout exceeds 4 MiB | 502 without partial route output |
| Stderr exceeds 16 KiB | Keep draining, retain the tail and mark truncation |

Only the child count, per-request body limit and route deadline are configurable. Check reservation release on early returns, pipelined requests and upload disconnects. In particular, a successful response must never release the same slot twice.

### 3. Pipe handling and termination

[RouteProcess.swift](../../../Sources/SwiftletsServer/RouteProcess.swift) assigns one worker thread to each admitted execution. It polls three nonblocking descriptors and checks a monotonic deadline between bounded reads and writes. This replaced an intermediate dispatch-source implementation that intermittently stalled or crashed during concurrent Linux early-exit tests.

A route may ignore stdin and still succeed on exit zero. A nonzero exit returns 500 and retains diagnostics. On timeout or output overflow, the worker closes its pipe ends, reports the failure, sends TERM and escalates to KILL after one second if necessary. Reaping the direct child releases its slot.

Two distinctions matter for review. The child count does not bound detached descendants or workers still draining inherited pipes. The deadline includes launch time, but the worker cannot interrupt a synchronous launch while it is inside that call. Please flag either behavior if it should block commit.

## Verification already performed

| Check | macOS ARM64, Swift 6.4.2 | Amazon Linux 2 ARM64, Swift 6.0.3 |
| --- | --- | --- |
| Debug build and XCTest | 57 passed | 57 passed |
| Existing HTTP regression suite | Passed | Passed |
| Limits and cleanup suite | Passed | Passed |
| 60 simultaneous dynamic requests | 32 admitted, 28 rejected | 32 admitted, 28 rejected |
| Static request during saturation | Passed | Passed |

The final Linux launcher also passed 1,000 additional early-exit requests in batches of eight. Linux peak RSS for the portfolio contact executable was about 20 MiB with a small form and 31–32 MiB with a 1 MiB form. The Linux container had 6 GiB of memory. Total memory use on the intended 2 GB host remains unverified.

## Independent reproduction

Apply the supplied diff once to a clean copy of the baseline. The review package includes a buildable subset under `base` and the original macOS and Linux logs. From the patched source root, run the following with Swift, Clang, Bash and curl available.

```sh
swift build
swift test
./tools/test-server.sh
./tools/test-server-limits.sh
```

The [existing HTTP suite](../../../tools/test-server.sh) exercises the route protocol and prior regressions. The [limits suite](../../../tools/test-server-limits.sh) covers admission, body accounting, deadlines, output limits, group termination and recovery while a detached process retains a pipe.

## Requested verdict

Please separate **commit blockers** from **deployment prerequisites**. For each blocker, include the file and line, expected behavior, observed behavior and a minimal reproduction. Active cancellation on client disconnect and graceful shutdown are deferred. Before any future deployment, verify memory on the target host and run `./build-server` so `./run-site` selects the reviewed binary.
