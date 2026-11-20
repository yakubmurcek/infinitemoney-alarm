#!/usr/bin/env bash
# Unattended, silent device run of the 1.1 flows (UITests/DeviceHarness.swift)
# plus the real-StoreKit unit tests (Tests/StoreTests.swift) on the iPhone.
# Screenshots land in build/harness/<label>/. A cancel-everything pass always
# runs at the end, even when a test fails, so no alarm is left to ring.
#
#   DEVICE=<udid> scripts/device-harness.sh pass1
set -uo pipefail
cd "$(dirname "$0")/.."
label="${1:-run}"
: "${DEVICE:?set DEVICE=<udid>}"
out="$PWD/build/harness/$label"
rm -rf "$out" build/harness-$label.xcresult build/harness-$label-zz.xcresult build/storetests-$label.xcresult
mkdir -p "$out"
xcodegen generate >/dev/null

lock=$(xcrun devicectl device info lockState --device "$DEVICE" 2>&1 | grep -i passcodeRequired || true)
echo "lock: $lock"

common=(-project SleepLikeCEO.xcodeproj -configuration Debug -destination "id=$DEVICE"
  -allowProvisioningUpdates DEVELOPMENT_TEAM=NRWTN5E936)

# Fresh install, so the alarm permission prompt shows like it does for a new user.
xcrun devicectl device uninstall app --device "$DEVICE" com.infinitemoney.sleeplikeceo.dev >/dev/null 2>&1 || true

xcodebuild test "${common[@]}" -scheme DeviceHarness \
  -only-testing:SleepLikeCEOUITests/DeviceHarness/testA_FreshInstallBuyAndFirstAlarm \
  -only-testing:SleepLikeCEOUITests/DeviceHarness/testB_ClosePaywallThenBrowse \
  -resultBundlePath "build/harness-$label.xcresult" -quiet 2>&1 | grep -E "error:|Executed|failed" | head -20
ui=$?

xcodebuild test "${common[@]}" -scheme SleepLikeCEO -only-testing:SleepLikeCEOTests/StoreTests \
  -resultBundlePath "build/storetests-$label.xcresult" -quiet 2>&1 | grep -E "error:|Executed" | head -10

# Always last.
xcodebuild test "${common[@]}" -scheme DeviceHarness \
  -only-testing:SleepLikeCEOUITests/DeviceHarness/testZZCancelEverything \
  -resultBundlePath "build/harness-$label-zz.xcresult" -quiet 2>&1 | grep -E "error:|Executed" | head -5

for r in "build/harness-$label.xcresult" "build/harness-$label-zz.xcresult"; do
  xcrun xcresulttool export attachments --path "$r" --output-path "$out/raw" >/dev/null 2>&1 || true
  python3 - "$out" <<'PY'
import json, pathlib, shutil, sys
out = pathlib.Path(sys.argv[1]); raw = out / "raw"
if (raw / "manifest.json").exists():
    for test in json.loads((raw / "manifest.json").read_text()):
        for a in test["attachments"]:
            name = a["suggestedHumanReadableName"].rsplit("_0_", 1)[0]
            src = raw / a["exportedFileName"]
            shutil.copy(src, out / (name + src.suffix))
    shutil.rmtree(raw)
PY
done
cat "$out"/*.txt 2>/dev/null
ls "$out" | head -60
