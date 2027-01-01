# Swiftlets documentation

**[Build your first Swiftlets site](guides/getting-started/README.md)** · [日本語で始める](../README-JA.md) · [Project mission](mission.md)

Put `about.swift` in `src/` and visit `/about`. Swiftlets compiles each page into a program and runs it when a request arrives. The first-site guide takes you from an empty directory to two linked pages on macOS or Linux.

## Build a website

| I want to… | Start here |
| --- | --- |
| Install the tools or look up a command | [CLI installation](guides/reference/cli.md#install) · [Command reference](guides/reference/cli.md#commands) |
| Make a page respond to a visitor | [Read a name from the URL](../README.md#add-a-page-that-responds-to-a-request) |
| Reuse a menu, footer or CSS | [Shared layout](guides/reference/cli.md#share-a-page-layout) · [Shared stylesheets](guides/reference/cli.md#share-stylesheets) |
| Choose a filename for a URL | [How a file becomes a page](../README.md#how-a-file-becomes-a-page) · [Run the Route Guide](../sites/route-guide/README.md) |

## Learn from examples

- [English tutorial on DEV](https://dev.to/codelynx/swiftlets-what-if-your-website-were-built-with-swift-89j) · [日本語チュートリアル（Qiita）](https://qiita.com/codelynx/items/6c75aa2f37febaa4f53b). Build a greeting form and follow a request through the server. The tutorials pin an earlier revision.
- [Personal site journal](journals/personal-site.md). See how a five-page site handles shared navigation and form validation.

## Look up a topic

For v0.3.0, use the [CLI guide](guides/reference/cli.md) for commands and file locations. Some older references below use checkout scripts or earlier APIs. In particular, page programs belong in `bin/`, outside the public `web/` directory.

| Topic | Reading |
| --- | --- |
| Pages and assets | [Site files](guides/reference/cli.md#site-files) · [Static files](guides/reference/static-files.md) |
| Page content | [HTML elements](guides/reference/html-elements.md) · [Resources and storage](guides/advanced/resources-storage.md) |
| Build problems | [Troubleshooting](guides/troubleshooting/build-errors.md) · [Complex Swift expressions](design/tech-notes/swift-compiler-complexity.md) |
| Framework internals | [Design notes](design/README.md) · [Proposals](design/proposals/README.md) · [Project audit](project-audit-2026-12-31.md) |

## Returning to the project

Read the [handover](PROJECT-HANDOVER.md) for the build and test commands, architecture decisions and deployment hold. The [backlog](../TODO.md) lists open work and the [documentation audit](documentation-audit-2027-01-01.md) records the original findings.

## Older material

[Workshops](workshops/README.md), [Alice’s walkthrough](guides/getting-started/alice-story.md) and [archived experiments](archive/README.md) preserve earlier approaches. Check commands against the [CLI guide](guides/reference/cli.md) before using them.

Public deployment is on hold. The [deployment notes](guides/deployment/README.md) describe earlier setups and still need verification.
