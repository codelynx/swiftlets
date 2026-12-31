# Swiftlets project audit · 31 December 2026

**Decision — stabilize the request and build paths before adding features.** The executable-per-route model works for local demos. HTTP success alone gives a misleading picture of interactive pages. A new user also encounters different build and routing conventions depending on which entry point they choose.

Audited `develop` at `b14fd4b` on Apple Silicon, macOS 27.3.1, Swift 6.4.2. The 16 commits since local `main` primarily cover documentation and the workshop example. The package sources and tests match main. All site builds used temporary copies and HTTP checks used the freshly built debug server bound to loopback. No external deployment was attempted.

## Verified baseline

- Debug and release package builds passed. All 47 XCTest cases passed across five suites covering elements, forms markup, helpers, layout, lists and tables. The only test target depends on the library. It does not run the CLI, server or site scripts.
- All 27 showcase routes compiled from source with a forced build. Each returned HTTP 200 and a nonempty body. Of 24 distinct local paths extracted from rendered href and src attributes, 23 returned 200 and /LICENSE returned 404. The check excluded external destinations, query variants and fragments. It did not assess visual layout.
- The portfolio compiled all four routes. Home, about, contact and the project query returned 200. The project title included the requested ID. The blank template also compiled with the site script and returned its welcome page. An unknown route returned 404.
- The portfolio README's combined command fails in a fresh checkout because the launcher checks for a web directory before running the builder. This sequence creates it and uses the current package binary directly. The launcher otherwise prefers a previously installed platform binary, which on this machine predates the audit.

```sh
swift build
./build-site sites/ben-portfolio
.build/debug/swiftlets-server sites/ben-portfolio --host 127.0.0.1 --port 8080
```

## Findings and acceptance criteria

### 1. Repair request decoding and context first

**Follow-up on 31 December 2026** — The table and diagnosis below record the original failures. The request-handling fix passed all 56 tests on macOS and Amazon Linux 2 ARM64, including nine new [regression tests](../Tests/SwiftletsTests/RequestHandlingTests.swift). Loopback HTTP checks with rebuilt routes and relative site paths confirmed the project query, cookie round trip, form submission, JSON decoding, root resource lookup and query-free route path. Rebuild existing route binaries with `./build-site <site-root> --force` to include the updated library.

| Local check | Observed result | Required regression assertion |
| --- | --- | --- |
| GET /project?id=weatherapp | Project title includes weatherapp | Keep this passing |
| GET /contact?set-theme=dark followed by GET /contact with the returned theme cookie | First response sets dark. Second renders light and sets light | Second response retains dark |
| POST /contact with URL-encoded name, email and message | Form redisplayed with HTTP 200 | Thank-you heading includes the submitted name |
| Temporary route with a decodable JSON name | HTTP POST returned the fallback. Direct stdin with a mixed-case content type decoded Ben | Both paths decode the same value |
| Temporary route with a root resource and query string | File lookup failed and the route included the query | Resolve the root resource and expose the path separately from the query |

The server lowercases request header keys in [main.swift](../Sources/SwiftletsServer/main.swift). [PropertyWrappers.swift](../Sources/Swiftlets/Core/PropertyWrappers.swift) uses exact mixed-case dictionary keys for Content-Type and Cookie. Centralize case-insensitive lookup and cover both server and direct requests. Include spaces encoded as plus signs, empty values and literal encoded plus signs in form tests.

The server emits context in its request JSON. [Request.swift](../Sources/Swiftlets/Core/Request.swift) has no stored context field and its legacy initializer discards the argument. [DefaultSwiftletContext.swift](../Sources/Swiftlets/Core/DefaultSwiftletContext.swift) starts with empty resource paths and uses the full URL. Preserve optional context through decoding and test route-specific and inherited resources. Storage separately relies on the child working directory.

### 2. Restore a single working project creation flow

All three CLI failures below reproduced in a temporary directory with the debug CLI.

| Command | Result | Implementation to align |
| --- | --- | --- |
| `swiftlets new Demo --skip-git` | Blank template missing | New searches SDK and installation paths. The repository tracks templates/blank |
| `swiftlets init` then `swiftlets build --verbose` | Init succeeded. Compilation rejected @main | Build invokes swiftc without -parse-as-library or framework sources |
| `swiftlets serve` | Server not found after package build | Serve searches legacy core paths and /usr/local/bin, missing the sibling server |

[CLI commands](../Sources/SwiftletsCLI/Commands/) flatten nested filenames into web/bin. The server expects bin outside web, preserving subdirectories. Share route discovery, component resolution, compiler options and marker generation with [build-site](../build-site). Test new and init independently in empty directories, then build and serve two nested routes with the same basename. Verify the built CLI from outside the repository.

### 3. Make local builds repeatable

- A second portfolio build skipped four unchanged pages but reported four built. Track skipped pages separately. The jobs option is parsed while the compilation loop runs sequentially.
- Incremental checks compare route and component timestamps. Framework edits, missing route markers and removed dependencies can leave stale outputs. Force a rebuild after framework changes until dependency tracking is fixed. Test deletion, rename and clean behavior for nested routes.
- The builder rewrites source text, including request bindings, and assembles a shell command with eval. Pass compiler arguments as an array and test a site path containing spaces.
- Move the web directory check after the requested build in [run-site](../run-site). Test the documented command using only tracked files.

### 4. Bound server work before wider use

Review follow-up — The reviewer reproduced reads outside the web root and a timeout on a 60 KB form submission. Both block public deployment.

- The NIO handler buffers request bodies, writes stdin before launching the child and waits for exit before draining stdout and stderr. Large messages can stall either side of the pipes. Move blocking work off the event loop, drain pipes concurrently, enforce size and time limits, and verify child cleanup and nonzero exit handling.
- Establish explicit filesystem boundaries for static content, route markers, executables and storage. Keep metadata out of static responses and avoid logging complete requests in debug mode.
- ResponseBuilder combines multiple cookies with newlines in one dictionary value. Preserve repeated headers end to end. Assert two independent Set-Cookie fields in an HTTP test.
- File and directory-index routing are implemented. Pattern routes remain a TODO. Defer new routing features until the basic flow is covered.

### 5. Rebuild deployment confidence separately

The only tracked [workflow](../.github/workflows/deploy-ec2.yml) targets EC2 on main pushes or manual dispatch. It selects Swift 5.9.2 against a Swift tools 6.0 manifest and passes unsupported platform and architecture options. The local builder rejected the platform option. The workflow packages a platform server directory without first building the server.

Both [Docker recipes](../deploy/docker/) require Package.resolved, which is ignored and absent from Git. The default image uses Swift 5.9. The static recipe has a separate compile loop that can continue after failures and does not generate route markers. Docker was unavailable on this host. The follow-up Linux package tests used Apple containers. Docker packaging, AWS deployment and public demo health remain unverified.

Add a deployment-free pull request job on macOS and Linux. Require package tests, a clean site build, an HTTP smoke test and an artifact check before enabling a deployment path. Choose a dependency resolution policy that works from a clean checkout.

### 6. Reconcile documentation and releases

- Both root READMEs have the same six missing relative targets in a scan of inline Markdown links outside fenced blocks. These are LICENSE, CONTRIBUTING.md and four docs paths for project structure, roadmap, SDK distribution and Ubuntu scripting. The docs index had no missing targets in that scan. Confirm licensing intent before adding license text.
- TODO still lists Container, Grid and Card as missing although their types exist. Check completeness against intended behavior before closing those tasks. Consolidate the overlapping historical status files into one maintained baseline.
- The CLI reports 0.1.0, the server 1.0.0 and the latest Git tag is v0.2.0-alpha. Document whether products version independently before tagging another release.
