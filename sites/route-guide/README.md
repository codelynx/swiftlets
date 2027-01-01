# Swiftlets route guide

Enter a conventional URL path to see which Swift page to create. Try `/guide` and `/guide/` to see how the trailing slash changes the choices. The nested guide explains how this site works.

From this directory with Swiftlets installed, run `swiftlets build` followed by `swiftlets serve`. From a checkout with a debug build, use these commands here instead.

```sh
../../.build/debug/swiftlets build
../../.build/debug/swiftlets serve
```

Open <http://127.0.0.1:8080/>. Rebuild after Swift edits and refresh. CSS changes need only a refresh.

The lookup suggests source names for simple paths up to 200 characters. It ignores queries and fragments and accepts letters, numbers, underscores and hyphens in segments. It never checks the filesystem or creates a page. Static assets and percent-encoded paths are outside its scope.

## Notes from building the first two pages

1. **Build and serve differ.** I tried `swiftlets build sites/route-guide` from the checkout. It reported a missing src directory. Build interprets the argument as a route, while serve accepts a site directory. A hint to change directory would have saved a trip to --help.
2. **The stylesheet belongs in the shared page head.** Originally Masthead placed a link in the body. Both pages now inherit stylesheets and viewport metadata from GuidePage, so navigation and styling can change independently.
3. **The reserved names are easy to miss.** I had to read build-site to find the Components.swift exception in addition to shared/. The guide suggests an index page for /Components.
4. **A file and folder can conflict.** The URL alone cannot tell whether more pages are coming. The guide explains why choosing the index layout early avoids a binary path collision.
5. **The editing loop takes two terminals.** I used a separate build command for Swift changes. Static CSS edits were much quicker to check.

Direct Masthead() and Examples() calls worked on the first compile, including the nested page. Native if let and for worked without special helpers. The CLI guide now documents the reserved names. The build diagnostic is still worth improving.
