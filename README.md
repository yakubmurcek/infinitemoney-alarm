# Sleep Like CEO

A SwiftUI iOS app for borrowing a CEO's morning. Pick a person from the curated list; the app schedules a real wake alarm at their reported time using Apple's AlarmKit, nudges you to wind down 30 minutes before their bedtime, tracks your wake streak, and lets you share a card when you rise.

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

## Tests

```bash
xcodebuild test -project SleepLikeCEO.xcodeproj \
  -scheme SleepLikeCEO \
  -destination "platform=iOS Simulator,name=iPhone 16 Pro,OS=26.0"
```

Snapshot baselines live in `Tests/__Snapshots__/`. To re-record, delete the matching PNG and run the suite once.

## Project layout

- `project.yml` — XcodeGen spec (single source of truth; the `.xcodeproj` is generated and gitignored)
- `App/` — Swift sources, `people.json`, `Info.plist`, asset catalog
- `App/AlarmService.swift` — AlarmKit wrapper (auth cache, deterministic per-person IDs)
- `App/NudgeService.swift` — wind-down notifications via `UserNotifications`
- `App/WakeJournal.swift` — on-device wake outcomes, streaks, and prompt window
- `App/NightTheme.swift` — gradient + starfield + glass surface, color palette
- `App/people.json` — curated routine data (edit to add more people)
- `Tests/` — unit and snapshot tests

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

Times are 24-hour `HH:MM`. The wake time becomes the alarm. Use `"--:--"` for `sleepTime` to disable the bedtime nudge for that entry.

An optional `"dynamicOffsetMinutes": N` field makes the entry fire `N` minutes from now — useful for end-to-end testing. Entries with this field are bundled in `DEBUG` builds only and stripped from release.

## Permissions

- **Alarms** — AlarmKit prompts on first schedule. Declared via `NSAlarmKitUsageDescription`.
- **Notifications** — UserNotifications prompts when bedtime nudges are first scheduled.

Both ring through silent mode and Focus, like the system Clock app. Wake/sleep times come from public interviews — they're estimates, not lab data.
