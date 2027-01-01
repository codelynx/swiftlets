# Swiftlets Tools

This directory contains utility scripts for Swiftlets development and distribution.

## Active Tools

### `test-cli.sh`

Run `./tools/test-cli.sh` to assemble a debug installation in a temporary folder
and try the first-site workflow with Git, curl and Swift. To test without a
checkout, copy the script and the complete [installation](../docs/guides/reference/cli.md)
to a separate environment, then run `bash test-cli.sh "/path/to/Swiftlets Tools"`.
The script relocates the tools, places a failing server on PATH, builds and serves
both starter workflows on loopback, and checks nested routing, cleanup and shutdown.

### `test-server.sh`

Run the HTTP regression suite locally after building the debug server.

```sh
swift build
./tools/test-server.sh
```

The script uses Bash, curl, Clang and the Swift toolchain. It compiles a temporary site,
starts a server on loopback and removes the site on exit. It checks static and
dynamic file boundaries, nested routes, JSON, resource inheritance, cookies,
a 256 KiB form and a child that fills stderr before reading stdin. It also
checks failed-child diagnostics, concurrent early exits and child SIGPIPE behavior.
Run it separately from `swift test` on both macOS and Linux before release.

### `test-server-limits.sh`

After `swift build`, run `./tools/test-server-limits.sh` on macOS and Linux.
The script starts isolated loopback servers and checks a 60-request burst,
body accounting and the 15-second upload timer, output bounds, deadlines,
process groups and recovery when a detached child holds a pipe open.
It uses Bash, curl and Clang. See the [limits RFC](../docs/design/proposals/route-limits-and-cleanup.md)
for settings and rollout checks. Run `./build-server` before using `./run-site`
because the launcher prefers the installed platform binary.

### `check-ubuntu-prerequisites.sh`
Checks if Ubuntu ARM64 system has all required prerequisites for Swift development.
- Verifies OS version and architecture
- Checks for Swift installation
- Lists required libraries and build tools
- Provides installation commands if prerequisites are missing

**Usage:**
```bash
./tools/check-ubuntu-prerequisites.sh
```

### `package/`
Contains scripts for creating platform-specific distribution packages:
- `ubuntu/build-deb.sh` - Creates .deb package for Ubuntu/Debian systems
- `macos/` - (Reserved for macOS installer scripts)
- `docker/` - (Reserved for Docker image creation)

## Main Scripts (Project Root)

The primary build and run scripts are now in the project root:

### `build-server`
Builds the Swiftlets server binary and installs to `bin/{os}/{arch}/`

### `build-site <site-root>`
Builds a Swiftlets site by compiling Swift sources to executables

### `run-site <site-root>`
Launches the Swiftlets server with the specified site

See `/docs/scripts-workflow.md` for detailed usage.
