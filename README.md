# Sleep Like CEO

A SwiftUI iOS app that lets you wake up like Bob Iger, Satya Nadella, or whoever else is on the list. Pick a person; the app schedules a real alarm for their reported wake time using Apple's AlarmKit.

## Requirements

- macOS with **Xcode 26+** (ships the iOS 26 SDK that AlarmKit lives in)
- iOS 26+ device or simulator
- [xcodegen](https://github.com/yonaskolb/XcodeGen) installed (`brew install xcodegen`)

## Build & run

```bash
xcodegen generate
open SleepLikeCEO.xcodeproj
```

Then in Xcode: pick a simulator running iOS 26+, hit ⌘R.

Debug builds are a separate app: **CEO Dev** (`com.infinitemoney.sleeplikeceo.dev`,
icon with a green DEV band). It installs next to the App Store version instead of
replacing it, with its own alarms, permission and settings. Release builds are the
App Store app. TestFlight shares the App Store ID, so a TestFlight install replaces
the store version until you reinstall it.

> **Verify alarms on a device, not an iOS 27 simulator.** On the iOS 27
> simulator `AlarmManager.shared.requestAuthorization()` resolves to `.denied`
> with no dialog ever appearing, so nothing that needs the alarm daemon works —
> onboarding permission, scheduling, delivery. That is a simulator limitation,
> not the app: the same build on a cabled iPhone running iOS 27 gets the prompt
> on the first call. The iOS 26 simulator does present the prompt normally.
> (Verified in the starter kit on 2026-09-17, Xcode 27.0.)

## Project layout

- `project.yml` — XcodeGen spec (single source of truth; the `.xcodeproj` is generated)
- `App/` — Swift sources, `people.json`, `Info.plist`, `PrivacyInfo.xcprivacy`, asset catalog
- `App/AlarmService.swift` — the AlarmKit wrapper (scheduling, removal, authorization)
- `App/NightTheme.swift` — gradient + starfield + glass card
- `App/people.json` — curated routine data (edit to add more people)
- `Tests/` — unit tests (AlarmService, Person, NightTheme) + snapshot tests (screens, alarm states)
- `UITests/AppStoreScreenshots.swift` — drives the app for App Store screenshots (scheme `AppStoreScreenshots`)
- `scripts/app-store-screenshots.sh` — captures the 6.5" screenshots into `build/screenshots/`
- `scripts/build-legal-page.sh` — renders `PRIVACY_POLICY.md` for https://sleeplikeceo.vercel.app (privacy + support URL)
- `scripts/import-avatars.sh` — imports portrait PNGs (see Portraits below)
- `docs/analytics.md` — where every App Store number is and how agents read it (no analytics in the app itself)
- `docs/execute-this.md` — the launch runbook (start here); copy in `docs/marketing-assets.md` and `docs/creator-outreach.md`, research in `docs/*-2026-06.md`
- `docs/archive/` — snapshots that no longer describe the app

## Tests

```bash
xcodegen generate
xcodebuild test -project SleepLikeCEO.xcodeproj -scheme SleepLikeCEO \
  -destination 'platform=iOS Simulator,name=<any iOS 26+ simulator>'
```

Snapshot baselines live in `Tests/__Snapshots__/`. To re-record, add
`record: .all` to the `assertSnapshot` calls, run the suite once, then remove it
and run again to confirm green. Do not delete the PNGs first — XcodeGen declares
everything under `Tests/` as bundle resources, so a missing file fails the build
before any test runs.

## Adding more people

Append entries to `App/people.json`:

```json
{
  "id": "unique_id",
  "name": "Person Name",
  "role": "Title, Company",
  "wakeTime": "HH:MM",
  "sleepTime": "HH:MM",
  "notes": "Short routine description.",
  "source": "Where this came from."
}
```

Times are 24-hour `HH:MM`. The wake time becomes the alarm.

### Portraits

Optional, and none ship today. Use an original illustration style on a
transparent background, never anything that reads as Apple Memoji or Animoji
(App Review guideline 5.2.5). Put one square PNG per person in a folder, named after its `id`
(`bob_iger.png`), then run `scripts/import-avatars.sh <folder>`. It downscales
each one into `App/Assets.xcassets/Avatars/`. Anyone without a portrait keeps
a serif monogram. Snapshot tests use a stub portrait, so importing new ones never
needs a re-record.

## Notes

- Alarm permission is requested during onboarding and again on first schedule. The Info.plist already includes `NSAlarmKitUsageDescription`.
- Alarms ring through silent mode and Focus, like the system Clock app.
- A scheduled alarm can be replaced (tap the wake button again) or removed from the person's detail screen.
- Alarms ring once by default. "Repeat every day" on the detail screen makes them daily; the last choice is remembered, and flipping it while an alarm is set changes that alarm right away.
- The list marks each person with an alarm (bell + ON or DAILY), and the detail screen counts down to the next ring.
- `PrivacyInfo.xcprivacy` declares the app's only required-reason API (UserDefaults, reason CA92.1) — required for App Store uploads since May 2024.
- Reported wake/sleep times come from public interviews. They are estimates, not lab data.
