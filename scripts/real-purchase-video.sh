#!/usr/bin/env bash
# Records the simulator while UITests/RealPurchase.swift buys through Apple's
# real purchase sheet (local StoreKit file). Video + screenshots land in
# build/real-purchase/.
#   SIM=<udid> scripts/real-purchase-video.sh
set -uo pipefail
cd "$(dirname "$0")/.."
: "${SIM:?set SIM=<simulator udid>}"
out="$PWD/build/real-purchase"; rm -rf "$out" build/real-purchase.xcresult; mkdir -p "$out"
xcrun simctl boot "$SIM" 2>/dev/null; xcrun simctl bootstatus "$SIM" -b >/dev/null
xcrun simctl uninstall "$SIM" com.infinitemoney.sleeplikeceo 2>/dev/null
xcodebuild build-for-testing -project SleepLikeCEO.xcodeproj -scheme DeviceHarness -destination "id=$SIM" \
  -derivedDataPath build/dd-sim BUNDLE_ID_SUFFIX= -quiet 2>&1 | grep -E "error:" | head -5
xcrun simctl io "$SIM" recordVideo --codec=h264 --force "$out/real-purchase.mp4" & rec=$!
sleep 2
xcodebuild test-without-building -project SleepLikeCEO.xcodeproj -scheme DeviceHarness -destination "id=$SIM" \
  -derivedDataPath build/dd-sim -only-testing:SleepLikeCEOUITests/RealPurchase \
  -resultBundlePath build/real-purchase.xcresult 2>&1 | grep -E "error:|Executed|passed|failed" | head -10
kill -INT $rec; wait $rec 2>/dev/null
xcrun xcresulttool export attachments --path build/real-purchase.xcresult --output-path "$out/raw" >/dev/null 2>&1
python3 - "$out" <<'PY'
import json, pathlib, shutil, sys
out = pathlib.Path(sys.argv[1]); raw = out / "raw"
if (raw / "manifest.json").exists():
    for test in json.loads((raw / "manifest.json").read_text()):
        for a in test["attachments"]:
            src = raw / a["exportedFileName"]
            shutil.copy(src, out / (a["suggestedHumanReadableName"].rsplit("_0_", 1)[0] + src.suffix))
    shutil.rmtree(raw)
PY
ls "$out"
