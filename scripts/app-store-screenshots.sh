#!/usr/bin/env bash
# Captures App Store screenshots at the 6.5" size App Store Connect asks for
# (iPhone 14 Plus, 1284x2778) into build/screenshots/. Release configuration, so
# the debug-only "Test Wakeup" entry stays out of the list.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$PWD/build/screenshots"
rm -rf "$out"; mkdir -p "$out"
name="Screenshots 6.5"
udid="$(xcrun simctl list devices | grep "$name (" | grep -oE '[0-9A-F-]{36}' | head -1 || true)"
[ -n "$udid" ] || udid="$(xcrun simctl create "$name" com.apple.CoreSimulator.SimDeviceType.iPhone-14-Plus com.apple.CoreSimulator.SimRuntime.iOS-26-3)"
xcrun simctl shutdown "$udid" 2>/dev/null || true
xcrun simctl erase "$udid"
xcrun simctl boot "$udid"
xcrun simctl status_bar "$udid" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
xcodegen generate >/dev/null
SCREENSHOT_DIR="$out" TEST_RUNNER_SCREENSHOT_DIR="$out" xcodebuild test -project SleepLikeCEO.xcodeproj \
  -scheme AppStoreScreenshots -configuration Release -destination "id=$udid" -quiet
ls "$out"
