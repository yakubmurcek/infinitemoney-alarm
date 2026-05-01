# Sleep Like CEO

A SwiftUI iOS app that lets you wake up like Tim Cook, Bob Iger, or whoever else is on the list. Pick a person; the app schedules a real alarm for their reported wake time using Apple's AlarmKit.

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

## Project layout

- `project.yml` — XcodeGen spec (single source of truth; the `.xcodeproj` is generated)
- `App/` — Swift sources, `people.json`, `Info.plist`, asset catalog
- `App/AlarmService.swift` — the AlarmKit wrapper
- `App/NightTheme.swift` — gradient + starfield + glass card
- `App/people.json` — curated routine data (edit to add more people)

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

## Notes

- AlarmKit auto-prompts for permission on first schedule. The Info.plist already includes `NSAlarmKitUsageDescription`.
- Alarms ring through silent mode and Focus, like the system Clock app.
- Reported wake/sleep times come from public interviews. They are estimates, not lab data.
