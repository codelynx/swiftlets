#!/bin/bash
# Assemble one relocatable Swiftlets installation from a SwiftPM build.
set -euo pipefail
if [[ $# != 1 || -z "$1" ]]; then
    echo "Usage: $0 <new-install-directory>" >&2
    exit 1
fi
destination=$1
if [[ $destination != /* ]]; then destination=$PWD/$destination; fi
cd "$(dirname "$0")"
configuration=${SWIFTLETS_BUILD_CONFIGURATION:-release}
swift build -c "$configuration"
products=$(swift build -c "$configuration" --show-bin-path)
mkdir -p "$(dirname "$destination")"
mkdir "$destination"
mkdir -p "$destination/Sources" "$destination/templates/blank/src"
cp "$products/swiftlets" "$products/swiftlets-server" build-site "$destination/"
cp -R Sources/Swiftlets "$destination/Sources/"
cp templates/blank/{.gitignore,README.md} "$destination/templates/blank/"
cp templates/blank/src/index.swift "$destination/templates/blank/src/"
printf 'Installed Swiftlets in %s\nAdd this directory to PATH.\n' "$destination"
