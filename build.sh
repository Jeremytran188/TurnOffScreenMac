#!/bin/bash
set -euo pipefail

echo "Checking macOS build tools for Turn Off Screen..."

if [[ "$(uname -s)" != Darwin ]]; then
    echo "Run this build script on a Mac." >&2
    exit 1
fi

if ! xcrun --find swiftc >/dev/null 2>&1; then
    echo "Install Apple's Command Line Tools with xcode-select --install, then rerun this script." >&2
    exit 1
fi

project_dir="$(cd "$(dirname "$0")" && pwd)"
build_dir="$project_dir/build"
bundle="$build_dir/Turn Off Screen.app"

mkdir -p "$bundle/Contents/MacOS"
cp "$project_dir/Info.plist" "$bundle/Contents/Info.plist"

echo "Compiling Turn Off Screen..."
sdk="$(xcrun --sdk macosx --show-sdk-path)"
xcrun --sdk macosx swiftc -parse-as-library -swift-version 5 -O -target arm64-apple-macosx13.0 \
    -sdk "$sdk" \
    -framework AppKit -framework CoreGraphics \
    "$project_dir/Sources/DisplayControl.swift" "$project_dir/Sources/main.swift" \
    -o "$bundle/Contents/MacOS/TurnOffScreen"

echo "Signing and verifying the app..."
codesign --force --sign - "$bundle"
codesign --verify --strict "$bundle"

echo "Built $bundle"
