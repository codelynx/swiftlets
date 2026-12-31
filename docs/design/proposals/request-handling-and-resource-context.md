# RFC — Preserve HTTP request values and route resources in Swiftlets

**Status** — Approved with changes · 31 December 2026

**Review baseline** — `develop` at `b14fd4b`.

## Why this matters

A visitor submitted the workshop contact form and received HTTP 200, but the page displayed the empty form again. Selecting the dark theme worked for one request, then the next page reset it to light. A JSON endpoint also received no decoded value. The server lowercases header names while the property wrappers looked up exact mixed-case dictionary keys.

A separate failure affected resources. The server sent an ordered list of resource directories through stdin. The request decoder discarded it, and the context used the full URL as its route path. Even when preserved, relative resource paths could resolve incorrectly after the route process changed its working directory.

The [audit](../../project-audit-2026-12-31.md) records the original observations. The patch retains the executable-per-route model and the existing JSON transport.

## Proposed behavior

| Input or operation | Result |
| --- | --- |
| `Request.header("Cookie")` | Matches field names case-insensitively. Preserves the original headers dictionary. Cookie names remain case-sensitive. |
| POST with `Application/JSON; charset=utf-8` | `@JSONBody` accepts the exact media type regardless of case or parameters. It rejects `application/jsonp`. |
| POST with `application/x-www-form-urlencoded` | `@FormValue` decodes names and values once. A raw plus becomes a space and `%2B` becomes a literal plus. |
| `name=Ben+Lee&empty=&x=1&x=2` | The name is “Ben Lee”, empty is an empty string, and x is “2”. A bare key also yields an empty string. Only a missing field uses its configured default. |
| `Cookie: id=a==; theme=dark; empty=` | Cookie values retain embedded equals signs and empty strings. |
| Request with server context | Use its route path and search resources in the supplied order, from the nearest directory to the site root. |
| Legacy request without context | Derive the route from the URL’s decoded path, excluding the query. Server-supplied route paths are already decoded and must not be decoded again. Keep the original URL available to `@Query`. No resource directories are inferred. |

Both body wrappers remain POST-only. A missing or mismatched media type selects the configured default. An empty HTTP JSON POST now returns the configured `@JSONBody` default. It previously returned nil. The server represents zero bytes as a null body in the request envelope. A present but malformed JSON payload still yields nil, even with a default configured.

## Implementation and trade-offs

1. [Request](../../../Sources/Swiftlets/Core/Request.swift) gains an optional, Codable `context` property and a public `header(_:)` lookup. Both initializers preserve context. A shared internal helper validates the media type and decodes the Base64 body. [Property wrappers](../../../Sources/Swiftlets/Core/PropertyWrappers.swift) use these helpers. An exact dictionary lookup runs first, then a case-insensitive scan. Lowercasing only the wrapper keys would still leave mixed-case requests from direct callers inconsistent.
2. [DefaultSwiftletContext](../../../Sources/Swiftlets/Core/DefaultSwiftletContext.swift) consumes the decoded metadata. The [server](../../../Sources/SwiftletsServer/main.swift) resolves the site root before changing the child’s working directory. Storage continues to use that working directory. The patch does not change storage operations.
3. [Resources](../../../Sources/Swiftlets/Core/Context.swift) joins names to each directory, resolves symlinks and compares path components before reading. A candidate outside the directory stops lookup and throws `ResourceError.notFound`. A genuinely missing file still falls back to the next directory. The resource helper assumes valid base directories. At review time the server derived them from the unvalidated request path. Site-root validation and large request handling are required before public deployment.

## Review decisions

- Keep the defaulted context argument without a separate initializer overload. Ordinary calls still compile. Code storing the old initializer as a function may need adaptation.
- Keep the last value for duplicate form fields. Multi-value fields are separate work.
- Stop on a rejected resource override to avoid hiding a broken local configuration.
- Require Linux tests before merge and an automated HTTP integration test before the next release.

## Evidence and reproduction

All 56 XCTest cases passed on both macOS ARM64 with Swift 6.4.2 and Amazon Linux 2 ARM64 with Swift 6.0.3. The nine request tests cover the original failures, resource boundaries and empty versus malformed JSON. See [RequestHandlingTests](../../../Tests/SwiftletsTests/RequestHandlingTests.swift).

With rebuilt executables, loopback HTTP checks confirmed the project query, contact confirmation, cookie round trip, JSON decoding, inherited root resource and query-free route path. The JSON and resource checks used a temporary fixture. The commands below reproduce the portfolio checks from the repository root.

```sh
swift test --filter RequestHandlingTests
swift build
./build-site sites/ben-portfolio --force
.build/debug/swiftlets-server sites/ben-portfolio --host 127.0.0.1 --port 8080
```

In another terminal, expect the confirmation to include “Thanks, Ben Lee!” and “C++ rocks”, then expect the second theme request to show “Current theme: dark”.

```sh
base=http://127.0.0.1:8080
curl -fsS -d 'name=Ben+Lee&email=ben%40example.com&message=C%2B%2B+rocks' "$base/contact"
jar=$(mktemp)
curl -fsS -c "$jar" "$base/contact?set-theme=dark"
curl -fsS -b "$jar" "$base/contact"
rm -f "$jar"
```

## Rollout

Rebuild the server and force-rebuild each site's routes. The site builder embeds framework sources in each executable and its incremental checks can miss library changes. Redeploy the previous server and route binaries together if a regression appears. CLI alignment, repeated HTTP header support, process scheduling and deployment changes remain separate work.
