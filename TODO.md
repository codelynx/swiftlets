# Swiftlets backlog

Updated 1 January 2027 · [Handover](docs/PROJECT-HANDOVER.md) · [Released work](CHANGELOG.md) · [Original 2025 list](https://github.com/codelynx/swiftlets/blob/783ff553fcadd1e36a48cf0870e8d54680e4b96c/TODO.md)

## Start here

- [ ] Correct the [routing reference](docs/guides/reference/routing.md), [architecture explanation](docs/design/architecture/routing-system.md) and rendered examples together. Show `bin/hello` outside `web/`, marker presence without a runtime hash check, and `products/index.swift` alongside `products/list.swift`. Verify static precedence, slash variants, missing outputs and rejected paths.
- [ ] Ask the site author to add a second article and edit the menu using the documentation alone. Record the first three obstacles in the [journal](docs/journals/personal-site.md). Use these observations to select the next change.

## v0.4.0 candidates

These are questions to evaluate before committing to scope.

- [ ] Can a form return 422 while retaining its normal title, stylesheets and layout? Compare with complete ResponseBuilder pages and preserve existing output.
- [ ] Reproduce filename and component collisions with `media.swift` and `Card`. Distinguish compiler filename conflicts from Swift type redeclarations. Improve diagnostics for a page and directory sharing an output path.
- [ ] Evaluate typed route access and consistent form field initialization against existing code. Keep compatibility tests for direct components, explicit .body and conditional responses.
- [ ] Improve build feedback for skipped pages, compiler timeouts and Swift toolchain changes. Measure before adding automatic rebuilds or compilation caches.

## Documentation and maintenance

- [ ] Follow the [audit](docs/documentation-audit-2027-01-01.md). Correct stale hot reload and component guidance, document process limits, and warn readers who land directly on older deployment recipes.
- [ ] Verify the HTML element reference and workshop samples against the current CLI. Regenerate both slide decks from their Markdown sources.
- [ ] Reconcile the historical status reports before archiving. Preserve unique content and repair inbound links before retiring any duplicate.
- [ ] Reproduce old reports of empty responses, file descriptor leaks and showcase routing failures on the current server before treating them as open bugs. Track graceful shutdown separately.
- [ ] Revisit static caching, multipart uploads, form protection, sessions and persistent data only against concrete site requirements. Live connections remain outside the [mission](docs/mission.md).

## Separate decisions

- [ ] Keep public deployment paused. See the [validation and rollout gates](docs/PROJECT-HANDOVER.md#deployment-hold).
- [ ] Optional outreach includes GitHub topics, Swift Package Index eligibility and a Swift Forums introduction. Obtain owner approval before publishing or submitting anything.
