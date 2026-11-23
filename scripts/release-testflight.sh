#!/usr/bin/env bash
# Archives the Release build and uploads it to App Store Connect (TestFlight).
# Never submits for review. Bump CFBundleVersion in project.yml first.
#
#   scripts/release-testflight.sh
#
# The PostHog key comes from the vault; without one the build sends nothing.
set -euo pipefail
cd "$(dirname "$0")/.."
KEY_ID=2CC4BKD329
ISSUER=24d95b78-d7f6-4806-b90b-6b7d1202a848
KEY_PATH="$HOME/.appstoreconnect/private_keys/AuthKey_$KEY_ID.p8"
PROFILE_NAME="Sleep Like CEO App Store"
out="$PWD/build/release"
rm -rf "$out"; mkdir -p "$out"
xcodegen generate >/dev/null

POSTHOG_API_KEY="$(secrets get POSTHOG_API_KEY 2>/dev/null || true)"
[ -n "$POSTHOG_API_KEY" ] && echo "PostHog: key found" || echo "PostHog: no key, analytics off in this build"

xcodebuild archive -project SleepLikeCEO.xcodeproj -scheme SleepLikeCEO -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$out/SleepLikeCEO.xcarchive" \
  -allowProvisioningUpdates -authenticationKeyPath "$KEY_PATH" -authenticationKeyID "$KEY_ID" \
  -authenticationKeyIssuerID "$ISSUER" POSTHOG_API_KEY="$POSTHOG_API_KEY" DEVELOPMENT_TEAM=NRWTN5E936 -quiet
# Archive signs with the automatic (development) setup, so package resource
# bundles sign too; the export below re-signs with the App Store profile.

cat > "$out/export.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>app-store-connect</string>
  <key>signingStyle</key><string>manual</string>
  <key>teamID</key><string>NRWTN5E936</string>
  <key>signingCertificate</key><string>Apple Distribution</string>
  <key>provisioningProfiles</key><dict><key>com.infinitemoney.sleeplikeceo</key><string>$PROFILE_NAME</string></dict>
  <key>uploadSymbols</key><true/>
</dict></plist>
PLIST
xcodebuild -exportArchive -archivePath "$out/SleepLikeCEO.xcarchive" -exportPath "$out" \
  -exportOptionsPlist "$out/export.plist" -quiet
ipa=$(ls "$out"/*.ipa)
# The StoreKit test file must never ship.
if unzip -l "$ipa" | grep -q "\.storekit"; then echo "ERROR: .storekit in the ipa"; exit 1; fi
unzip -p "$ipa" "Payload/*.app/Info.plist" | plutil -extract CFBundleVersion raw - | sed 's/^/build /'
xcrun altool --upload-app -f "$ipa" -t ios --apiKey "$KEY_ID" --apiIssuer "$ISSUER"
