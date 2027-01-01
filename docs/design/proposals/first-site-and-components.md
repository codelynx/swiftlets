# Proposal — From an empty folder to a working Swiftlets site

**CLI changes approved with marker recovery. Component design approved for separate implementation.** See the [mission](../../mission.md).

## 1. Make the first five minutes work

Install Swift 6 or later, then add one relocatable Swiftlets folder to PATH. It contains `swiftlets`, `swiftlets-server`, `build-site`, `Sources/Swiftlets/` and `templates/blank/`. The following sequence should work from an empty folder outside the repository.

```sh
swiftlets new MyWebsite
cd MyWebsite
swiftlets build
swiftlets serve
```

The [project audit](../../project-audit-2026-12-31.md) found three failures. The CLI misses the blank template, builds pages with incompatible compiler options and directory conventions, and misses the server beside the CLI executable.

Resolve the bundled blank template relative to the tool installation. Give `new` and `init` the same minimal `@main` page conforming to `SwiftletMain`. Reuse the site's existing `build-site` rules for route discovery, shared components, compiler options, incremental builds and marker generation. Preserve nested paths under `bin/` and `web/`. Have `serve` find the matching sibling server and bind to loopback by default. Keep rebuilding explicit.

### CLI requirements and acceptance tests

Run on macOS and Linux. Copy the install folder elsewhere and make the source checkout unavailable. Place a failing `swiftlets-server` first on PATH. Use spaces in the install, site and page paths.

1. Run the sequence above and fetch the generated home page. Repeat with `swiftlets init` in a separate empty directory. Use only syntax that works today. Remove the obsolete template Makefile and Package.swift.
2. Build two nested pages with the same filename. Check each URL returns its own content, including a URL with an encoded space. Edit a shared component and verify the affected page changes after rebuilding. Source and marker requests must return 404.
3. Delete page sources and rebuild. Check the routes now return 404 and the corresponding binaries and markers are gone. Clean nested output and verify unrelated assets, executables and hand-written markers survive.
4. Terminate `serve` and check that the listener goes away. Detect any use of the fake server. Clean up on test failure too.
5. Preflight all starter destinations before writing. Test that `init` refuses an existing `src/index.swift` and leaves the directory untouched without `--force`. Verify forced initialization preserves unrelated files.
6. Rebuild from source and a copied web tree without binaries or build records. Accept a lone marker containing one 32-digit hexadecimal checksum. Refuse to replace a hand-written marker with other content.

## 2. Compose pages directly

Keep `@main`, the page struct and `body`. Allow sibling elements at the top level and let an `HTMLComponent` whose body produces an HTML element appear directly in a builder. The intended page body is shown below.

```swift
var body: some HTMLElement {
    SiteHeader()
    Main {
        H1("About us")
        P("Meet the team.")
    }
    SiteFooter()
}
```

Evaluate `@HTMLBuilder` on the `HTMLComponent.body` requirement and a builder conversion for simple components. Preserve ordinary HTML elements, explicit `.body` uses and existing response types. A single `ResponseBuilder` expression must retain its response type with or without an explicit `return`. An `if` without `else` inside a container should render its contents when true and nothing when false. Review these cases before changing framework code.

**Acceptance tests.** Compile and render the example with body-only header and footer components. Check sibling order, nested components, explicit `.body` calls, text escaping and the absence of extra wrapper tags. Test both branches of `if` with and without `else`, empty and populated loops, and `ResponseBuilder` with and without `return`. Compare output for all 31 portfolio and showcase pages before and after the change, ignoring only the order of `<meta>` tags.

## Follow-up

Build one small real website and record the friction before expanding shared layouts, styling or the API. Keep the current site directory structure and executable-per-page model.
