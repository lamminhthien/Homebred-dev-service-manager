#!/bin/sh
set -eu

cd "$(dirname "$0")/.."
swift build -c release
bin_dir="$(swift build -c release --show-bin-path)"
app="dist/Homebrew Service Manager.app"
mkdir -p "$app/Contents/MacOS"
cp "$bin_dir/HomebrewServiceManager" "$app/Contents/MacOS/HomebrewServiceManager"
cp Resources/Info.plist "$app/Contents/Info.plist"
echo "Built $app"
