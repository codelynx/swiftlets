# Resuming Swiftlets

1 January 2027 · [v0.3.0](https://github.com/codelynx/swiftlets/releases/tag/v0.3.0) · Local development and evaluation

**Start with the [two-page walkthrough](guides/getting-started/README.md).** A Swift developer should be able to create an About page by adding one file and linking to it. Use that experience to judge proposed changes. [Public deployment is on hold](#deployment-hold).

## First session back

1. Check the current branch, local drafts and [open pull requests](https://github.com/codelynx/swiftlets/pulls). Preserve unrelated work. Refresh the remote references before assuming the branches match.
2. Read the [mission](mission.md), [CLI guide](guides/reference/cli.md) and [active backlog](../TODO.md). The root status reports and the [December audit](project-audit-2026-12-31.md) describe earlier revisions.
3. From the checkout on macOS or Linux with Swift 6 or later and Git, try the bundled [Route Guide](../sites/route-guide/README.md).

```sh
git status -sb
git fetch origin
git log -1 --oneline origin/main
git log -1 --oneline origin/develop
swift build
swift test
(cd sites/route-guide && ../../.build/debug/swiftlets build && ../../.build/debug/swiftlets serve)
```

Open [the local guide](http://127.0.0.1:8080/) and compare the suggestions for `/guide` and `/guide/`. If needed, append `--port 8081` to the serve command inside the parentheses. Stop with Ctrl+C. For an installed CLI outside the checkout, follow the walkthrough instead.

Before a PR, run the [remaining suites](../tools/README.md) from the checkout after the build. They need Bash, curl and Clang. Check [CI](https://github.com/codelynx/swiftlets/actions/workflows/ci.yml) on macOS and Ubuntu. Use scoped commits and a reviewed PR into main. Branch protection was left off by choice.

```sh
./tools/test-server.sh
./tools/test-server-limits.sh
./tools/test-cli.sh
```

## Decisions worth preserving

- **A file is a page.** Keep `@main`, a struct and `body`. Use HTML names for meaning, SwiftUI-style stacks for layout and CSS for styling. The browser receives ordinary HTML.
- **Build before serving.** [build-site](../build-site) compiles a page with the framework and the ancestor `shared/` files in scope. Use ordinary components such as `SiteLayout`. Shared code runs inside each page. Rebuild after Swift edits, then refresh. CSS needs only a refresh.
- **Keep programs private.** For `/hello`, the source is `src/hello.swift`, the marker is `web/hello.webbin` and the executable is `bin/hello`. Static files take precedence. The [server](../Sources/SwiftletsServer/main.swift) checks marker presence, not its digest. It rejects symlinks. Do not put programs in `web/`.
- **One process per dynamic request.** The server sends JSON on stdin and receives JSON on stdout. State held in the page disappears on exit. This suits modest page-based sites. Long-lived connections are outside the current design.
- **Own the document in one place.** Standard pages use title, metadata and stylesheets. A ResponseBuilder page supplies its complete response. Returning a validation error with the standard head is still awkward.

## Release and evidence

The [changelog](../CHANGELOG.md) records the CLI, direct components, shared CSS, head escaping, route isolation and bounded process I/O. [PR 1](https://github.com/codelynx/swiftlets/pull/1) integrated the release work. [PR 2](https://github.com/codelynx/swiftlets/pull/2) added the MIT license file and refreshed the Japanese README after the tag. Keep the original tag intact.

The [English DEV tutorial](https://dev.to/codelynx/swiftlets-what-if-your-website-were-built-with-swift-89j) and [Japanese Qiita tutorial](https://qiita.com/codelynx/items/6c75aa2f37febaa4f53b) intentionally use [f07f675](https://github.com/codelynx/swiftlets/tree/f07f6757e332c962914f5a1f4ff8c77b7023f85d). The walkthrough uses v0.3.0. The article links and older Qiita notices are published. The [documentation audit](documentation-audit-2027-01-01.md) is a snapshot. Track follow-up work in TODO.

## Deployment hold

**Do not start EC2, re-enable or dispatch the deployment workflow, add AWS secrets or publish the site as part of resuming development.** Public rollout needs a separate decision. Historical guides are evidence only.

- The previous isolated EC2 run reached 29 simultaneous rendered forms out of 32. Early departures made the result inconclusive. Cleanup last recorded the host stopped on a deny-all group. This is historical evidence, not a live AWS check. Do not restore the old public rules.
- The [server defaults](../Sources/SwiftletsServer/ServerLimits.swift) include 32 children, a 1 MiB body limit and a 30 s route deadline. The two-CPU service candidate sets `SWIFTLETS_MAX_CHILDREN=16`. The Linux launcher lowers child priority by 10 nice levels, capped at 19. Retain the 15 s upload timeout.
- The slowed local rehearsal at 16 passed smoke, small forms, full overlap, 960 large forms, overload and 12 memory waves. The 503 timing criterion measures from request end. **The 16-child EC2 validation has not run.** Local success does not certify the host.
- Before another boot, recover and verify the reviewed procedure, bundle digest and stop script. Obtain fresh owner approval for cost, isolation, a fixed time window and a named backup operator with stop access. Stop at the first failed stage, including a large form exceeding 20 s. Preserve the evidence and verify shutdown, deny-all isolation and resource cleanup.
- Before rollout, also test `/showcase/layout-components` on the host. Confirm Docker or systemd, repair one ARM64 deployment path with Package.resolved, run `./build-server` on target and verify the real service logs `Route limits: 16 children`. Validate rollback and require green CI before considering automation.

The next product decision is what to simplify after a developer adds an article and changes navigation using only the docs. Record observations in the [personal-site journal](journals/personal-site.md) before selecting a v0.4.0 feature.
