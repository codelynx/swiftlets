# Changelog

All notable changes to Swiftlets will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2027-01-01

Swiftlets builds a dynamic website one Swift file at a time. This release focuses on creating a site, sharing components between pages and running it locally on macOS or Linux.

### Added
- Install the CLI, server, framework sources and starter template together with `install-cli.sh`.
- Write multiple elements in a page body, use components directly and share CSS through the `stylesheets` property.
- Limit concurrent route processes, upload memory, execution time and output size. Linux routes run at lower CPU priority to keep the server responsive.
- Run unit, HTTP, server limits and CLI tests on macOS and Ubuntu in GitHub Actions.

### Changed
- Compile each page with whole-module compilation by default. Rebuild pages affected by changes to shared sources.
- Report the same version from `swiftlets --version` and `swiftlets-server --version`.

### Fixed
- Build sites in paths containing spaces, remove tracked outputs for deleted pages and rebuild when only a generated route marker remains.
- Preserve request data across page processes, resolve resources from the nearest applicable directory and use the configured default for an empty JSON POST.
- Drain route pipes concurrently to prevent large forms from hanging. Preserve diagnostics on failure and bound the wait for inherited pipes.

### Security
- Confine file access to the site tree and reject symlinks. Replace symlinks inside existing sites before upgrading.
- Escape page titles and metadata in generated HTML.

### Try it locally

Use Swift 6 or later and Git in an empty working directory.

```sh
git clone --branch v0.3.0 --depth 1 https://github.com/codelynx/swiftlets.git
./swiftlets/install-cli.sh "$PWD/tools"
export PATH="$PWD/tools:$PATH"
swiftlets --version
swiftlets new Greetings
cd Greetings
swiftlets build
swiftlets serve --host 127.0.0.1 --port 8080
```

Open <http://127.0.0.1:8080/>. After editing a page, run `swiftlets build` again from the site directory.

- [English tutorial on DEV](https://dev.to/codelynx/swiftlets-what-if-your-website-were-built-with-swift-89j)
- [日本語チュートリアル on Qiita](https://qiita.com/codelynx/items/6c75aa2f37febaa4f53b)

**Deployment status** — For local development and evaluation. Production capacity checks and deployment and rollback validation are still pending. APIs may change before 1.0.

## [0.2.0-alpha] - 2025-06-07

### Added
- **CLI Tool** - Complete command-line interface for project management
  - `swiftlets new` command for creating projects from templates
  - `swiftlets init` command for initializing in existing directories
  - `swiftlets serve` command for running development server
  - `swiftlets build` command for building swiftlets
- **Configurable Web Root** - Server now supports environment variables
  - `SWIFTLETS_SITE` for specifying site directory
  - `SWIFTLETS_WEB_ROOT` for direct web root path
  - `SWIFTLETS_HOST` and `SWIFTLETS_PORT` for network configuration
- **Cross-Platform Support** - Full Linux ARM64 (aarch64) support
  - Universal build scripts that detect platform/architecture
  - Fixed compilation issues on Ubuntu ARM64
  - Consistent `arm64` naming across platforms

### Changed
- Server can now run from any directory (not just parent of `web/`)
- Build scripts now use platform detection for better compatibility
- Makefile uses bash shell for Ubuntu compatibility

### Fixed
- "Bad substitution" error in Makefile on Ubuntu
- Module import errors in basic-site example
- Top-level code compilation errors on Linux

## [0.1.0] - 2025-01-01

### Added
- Initial SwiftNIO-based HTTP server
- Executable-per-route architecture
- Basic webbin routing system
- SwiftletsHTML DSL with 60+ elements
- Cross-platform support (macOS/Linux)
- Basic examples and documentation

[Unreleased]: https://github.com/codelynx/swiftlets/compare/v0.3.0...HEAD
[0.3.0]: https://github.com/codelynx/swiftlets/compare/v0.2.0-alpha...v0.3.0
[0.2.0-alpha]: https://github.com/codelynx/swiftlets/tree/v0.2.0-alpha
[0.1.0]: https://github.com/codelynx/swiftlets/releases/tag/v0.1.0
