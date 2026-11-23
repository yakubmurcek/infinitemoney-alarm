#!/usr/bin/env bash
# Captures App Store screenshots at the 6.5" size App Store Connect asks for
# (1284x2778) into build/screenshots/. On a device: the dev app with Pro on,
# portraits and the "Test Wakeup" entry hidden (UITests/AppStoreScreenshots.swift).
#
#   scripts/app-store-screenshots.sh                 # 6.5" simulator (iPhone 14 Plus, iOS 26.3 runtime)
#   DEVICE=<udid> scripts/app-store-screenshots.sh   # cabled iPhone, no simulator needed
#
# On a device it installs under the dev bundle ID (Release content, so no
# test entry), which leaves the App Store app and its alarms alone. It keeps
# the dev name and DEV icon too (neither shows in the shots): with Release's
# they made a second "Sleep Like CEO" icon next to the store app. That dev
# app is uninstalled first so the alarm prompt shows, the app hides its status
# bar, and the shots come out of the result bundle. A 6.1" iPhone shoots 1170x2532, the same aspect as
# 1284x2778, so they are scaled up to the 6.5" size.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$PWD/build/screenshots"
rm -rf "$out"; mkdir -p "$out"
xcodegen generate >/dev/null

if [ -n "${DEVICE:-}" ]; then
  result="$PWD/build/screenshots.xcresult"
  rm -rf "$result" "$out/raw"
  xcrun devicectl device uninstall app --device "$DEVICE" com.infinitemoney.sleeplikeceo.dev >/dev/null 2>&1 || true
  # Debug (the dev app): the test forces Pro and hides portraits and the test
  # entry with launch arguments that exist only in debug builds.
  xcodebuild test -project SleepLikeCEO.xcodeproj -scheme AppStoreScreenshots -configuration Debug \
    -destination "id=$DEVICE" -allowProvisioningUpdates DEVELOPMENT_TEAM=NRWTN5E936 \
    -resultBundlePath "$result" -quiet
  xcrun xcresulttool export attachments --path "$result" --output-path "$out/raw" >/dev/null
  # The manifest maps each exported file to the name `snap()` gave it.
  python3 - "$out" <<'PY'
import json, pathlib, subprocess, sys
out = pathlib.Path(sys.argv[1])
for test in json.loads((out / "raw" / "manifest.json").read_text()):
    for a in test["attachments"]:
        name = a["suggestedHumanReadableName"].split("_")[0]
        dest = out / f"{name}.png"
        subprocess.run(["sips", "-z", "2778", "1284", str(out / "raw" / a["exportedFileName"]), "--out", str(dest)],
                       check=True, capture_output=True)
PY
  rm -rf "$out/raw"
  ls "$out"
  exit 0
fi

name="Screenshots 6.5"
udid="$(xcrun simctl list devices | grep "$name (" | grep -oE '[0-9A-F-]{36}' | head -1 || true)"
[ -n "$udid" ] || udid="$(xcrun simctl create "$name" com.apple.CoreSimulator.SimDeviceType.iPhone-14-Plus com.apple.CoreSimulator.SimRuntime.iOS-26-3)"
xcrun simctl shutdown "$udid" 2>/dev/null || true
xcrun simctl erase "$udid"
xcrun simctl boot "$udid"
xcrun simctl status_bar "$udid" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
SCREENSHOT_DIR="$out" TEST_RUNNER_SCREENSHOT_DIR="$out" xcodebuild test -project SleepLikeCEO.xcodeproj \
  -scheme AppStoreScreenshots -configuration Release -destination "id=$udid" -quiet
ls "$out"
