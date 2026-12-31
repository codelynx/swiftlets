# RFC — Restrict server file access and prevent route pipe deadlocks

**Status** — Revised after review · 31 December 2026

**Review target** — Uncommitted server changes on `develop` after the separate Bash fix in `fbdc395`

## Decision requested

Should Swiftlets merge the path validation and process I/O changes together? Please assess each fix independently. In particular, review the symlink policy, resource inheritance after a rejected directory, and child process behavior on failure. **Public deployment remains on hold.**

## What failed

The reviewer confirmed two failures in the server used by the [request handling RFC](request-handling-and-resource-context.md).

- Static file lookup appended the request path to the web root without checking where it led. The server returned Swift source and the package manifest over HTTP.
- A 30 KB form submission completed, while a 60 KB submission exceeded the reviewer’s six-second timeout. The server wrote the entire JSON envelope to stdin before starting the reader. It also waited for exit before draining stdout and stderr. Either ordering could stall when a pipe filled.

The observed sizes describe one reproduction. Pipe capacity and the encoded size of a request vary.

## 1. Use one validated path for routing and filesystem access

[SitePath](../../../Sources/SwiftletsServer/SitePath.swift) separates the query, requires a leading slash and percent-decodes each path component once. It rejects invalid encoding, dot segments, decoded separators, backslashes, NUL bytes and direct requests for a final component ending in `.webbin`, ignoring case. Repeated slashes collapse. A trailing slash still selects a directory index.

The [HTTP handler](../../../Sources/SwiftletsServer/main.swift) uses those components for static files, markers, executables, resource directories and route storage. The request envelope retains the original URI for query handling. Both server and legacy requests expose a decoded, query-free `routePath`. A supplied route path is used verbatim.

| Request | Expected behavior |
| --- | --- |
| `/` | Look up the root index |
| `/docs?lang=en` | Prefer a static file, then the exact route, then the directory index. Route context receives `/docs` |
| `/docs/` | Select the directory index and preserve the trailing slash in context |
| Invalid path or direct marker request | Return HTTP 404 |
| Symlink below the configured root | Reject that filesystem candidate, even if the link points inside the site |

The marker and executable now share a validated relative path. Marker contents no longer need to be read. Sites using symlinks for assets or executables must replace them with regular files under this policy.

**Boundary of the guarantee.** The operator controls the site root. The server checks each existing component below it with `lstat`. This also detects dangling links. A local writer could still replace a component between validation and use. The patch assumes a trusted, stable site tree and provides no process sandbox.

**Inheritance decision.** Only a missing directory permits inheritance. A symlink, a non-directory at the expected resource path or another lookup error aborts the request with HTTP 500. The server logs the path and returns a generic error to the client.

## 2. Service the child’s pipes independently

[RouteProcess](../../../Sources/SwiftletsServer/RouteProcess.swift) starts the child and drains stdout and stderr through independent DispatchIO readers. A worker writes stdin in a loop, retrying interrupted writes and handling short writes. On Linux the earlier DispatchIO write could remain pending after a child exited without consuming a large input.

A route that ignores stdin can still succeed. An early close (`EPIPE`) ends the write, and the server uses the output only after the streams drain and the child exits successfully. Other write errors, launch failures, read failures and nonzero exit statuses produce HTTP 500 on an active channel. The server logs stderr independently of exit status so a failed route retains its diagnostic.

The server ignores SIGPIPE process-wide. A native child fixture inspected its signal disposition before invoking a shell or Swift runtime. It observed the default on macOS and inherited ignore on Amazon Linux 2. Linux routes that depend on signal termination must restore the default themselves or handle the write error.

The server still buffers the full request, response and diagnostics. Process launch and filesystem operations still run on the event loop. Disconnecting suppresses a late response but does not cancel the child. There is no execution deadline or concurrency limit.

## Verification

The following checks passed locally on the proposed implementation. The HTTP checks run separately from XCTest.

| Check | macOS ARM64 · Swift 6.4.2 | Amazon Linux 2 ARM64 · Swift 6.0.3 |
| --- | --- | --- |
| Package build and XCTest | 57/57 passed | 57/57 passed |
| Temporary-site HTTP suite | Passed | Passed |
| Existing showcase routes | 27/27 returned 200 | Not run |

Run from the repository root with Bash, curl, Clang and Swift installed.

```sh
swift build
swift test
./tools/test-server.sh
```

The [HTTP suite](../../../tools/test-server.sh) builds a temporary site and checks file boundaries, marker access, nested routing, inherited resources, JSON defaults and cookie persistence. It round-trips a form with 256 KiB of padding and checks both ends of the rendered message. A second child writes 256 KiB to stderr before consuming the large request. A final static request checks that the server remains responsive.

Two portability changes support these checks. The server now calls `SwiftletsServer.main()` explicitly because Swift 6.0 rejected `@main` in a multi-file executable containing `main.swift`. The [site builder](../../../build-site) uses prefix increments because a postfix increment from zero returned failure under Linux Bash with `set -e`, stopping the build after one route.

The revised suite also checks 200 requests in batches of eight and a large POST to a child that ignores stdin. A separate child writes a diagnostic and exits with status 3. The suite checks HTTP 500 and both log entries. Resource tests distinguish a missing directory from a rejected local override.

## Release and rollback

**Public deployment remains on hold.** The next RFC must cover a concurrent child process limit, input and output size limits, deadlines and cleanup on timeout or disconnect. The reviewer observed 60 simultaneous children under 60 slow requests. The current writer can also occupy a worker while a child is slow to read.

Before any future release, run both suites on each target, then run `./build-server` to install the updated platform binary. Verify the installed binary with `./run-site` on loopback. The launcher prefers `bin/<platform>/<arch>/swiftlets-server` over a fresh debug build, so `swift build` alone can leave the old file handler in use. The HTTP suite exercises the debug binary separately.

If this patch must be reverted, keep the previous server off public interfaces. Reverting restores both reported failures.
