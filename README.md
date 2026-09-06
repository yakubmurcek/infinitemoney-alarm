# SwiftUI AlarmKit Starter Kit

Ship an iOS 26 alarm app this weekend.

A complete, production-tested SwiftUI app built on Apple's **AlarmKit** — the
iOS 26 framework that lets your app schedule alarms that ring through silent
mode and Focus, exactly like the system Clock app. The framework is new, the
documentation is thin, and the authorization flow has several ways to get it
subtly wrong. This kit is the working integration plus a premium UI layer, so
you can start on the part of your app that's actually yours.

**~2,300 lines of app source · ~840 lines of tests · builds clean from a fresh
clone.**

---

## Requirements

| | |
|---|---|
| Xcode | 26+ (ships the iOS 26 SDK where AlarmKit lives) |
| iOS | 26+ device or simulator — AlarmKit's minimum, no way around it |
| Swift | 5.10 |
| XcodeGen | `brew install xcodegen` |

Verified building on Xcode 26.3 (17C529).

## Quickstart

```bash
brew install xcodegen     # if you don't have it
xcodegen generate
open SleepLikeCEO.xcodeproj
```

Pick an iOS 26+ simulator, hit ⌘R. The onboarding flow requests alarm
permission; the **Test Wakeup** sample entry schedules a real alarm two minutes
out so you can verify end-to-end delivery without waiting until morning.

## What's in the box

| File | Lines | What it gives you |
|---|---|---|
| `App/AlarmService.swift` | 282 | **The valuable part.** An `actor`-isolated AlarmKit wrapper: authorization caching, in-flight request de-duplication, deterministic alarm IDs, atomic replace, revoked-permission recovery. |
| `App/NightTheme.swift` | 530 | Nebula/aurora gradients, animated starfield, glassmorphism cards, accent bands driven by wake time. |
| `App/OnboardingView.swift` | 493 | Three-page onboarding with the AlarmKit permission request handled correctly. |
| `App/PersonDetailView.swift` | 632 | Detail screen with an animated 24-hour sleep-clock face. |
| `App/PeopleListView.swift` | 248 | List screen with inline search. |
| `App/Person.swift` + `people.json` | 86 | JSON-driven content model with a documented HH:MM parser and fallbacks. |
| `Tests/` | 839 | Unit tests for the scheduling policy (via a testing seam, no device needed) plus snapshot tests for the static UI. |
| `project.yml` | — | XcodeGen spec. The `.xcodeproj` is generated, so no merge conflicts. |

## The six AlarmKit gotchas this kit already solves

Every one of these is a bug you would otherwise ship. They are all documented
inline in `App/AlarmService.swift`.

1. **`notDetermined` is not `denied`.** A transient daemon error and a real
   permission refusal look similar but need opposite guidance — "open Settings"
   versus "try again". The kit models authorization as a tri-state
   (`AuthorizationOutcome`) so a flaky daemon never tells your user their
   permission is off when it isn't.

2. **Random alarm UUIDs stack duplicates.** `AlarmManager.schedule(id:)`
   replaces the alarm at that id. Generate a fresh UUID each time and every
   reschedule leaves the old alarm live — your user gets woken twice, then three
   times. The kit derives a deterministic, RFC-4122-shaped UUID from the item's
   stable id via SHA-256, so rescheduling always targets the same slot.

3. **Cancel-then-schedule can leave zero alarms.** The replace is two daemon
   calls. If the caller's task is cancelled between them, the old alarm is gone
   and the new one never lands — a silently missed alarm, the worst possible
   failure for an alarm app. The kit runs the pair as one uncancelled
   unstructured task with an automatic retry.

4. **A cached "authorized" goes stale.** Users revoke permission in Settings
   while your app is backgrounded. A cached `true` then turns a
   permission failure into an unreadable raw daemon error. The kit invalidates
   the cache on any scheduling failure and re-verifies before deciding what to
   tell the user.

5. **Concurrent authorization requests hit the daemon repeatedly.** Two views
   asking at once means two prompts in flight. The kit shares a single in-flight
   `Task` between all concurrent callers.

6. **`AlarmKit.Alarm` has no public initializer**, so scheduling policy is
   untestable without a device — unless you put a seam in front of it. The kit
   ships `AlarmOperations` (injectable closures) and an `AlarmSnapshot` value
   type, which is why the scheduling logic has real unit tests that run on a
   plain simulator.

Plus the one-liner people lose an hour to: AlarmKit requires
**`NSAlarmKitUsageDescription`** in `Info.plist`. Already there.

## Making it yours

1. **Rename.** `project.yml` holds the target name, bundle id, and display name.
   Change them there and re-run `xcodegen generate` — never edit the
   `.xcodeproj` directly.
2. **Replace the content.** `App/people.json` drives the entire list. The
   bundled entries are generic samples; swap in your own. Schema:

   ```json
   {
     "id": "unique_id",
     "name": "Display Name",
     "role": "Subtitle line",
     "wakeTime": "HH:MM",
     "sleepTime": "HH:MM",
     "notes": "Longer description shown on the detail screen.",
     "source": "Optional attribution line.",
     "dynamicOffsetMinutes": 2
   }
   ```

   Times are 24-hour `HH:MM`; an unparseable value falls back to 07:00.
   `dynamicOffsetMinutes` is optional and makes the wake time *now + N minutes*,
   recomputed on each screen open — that's the testing entry. **Delete
   `sample_dynamic` before you ship.**
3. **Retheme.** `App/NightTheme.swift` holds the palette and the accent bands
   that map a wake time to a colour. That one file is most of the visual
   identity.
4. **Re-record snapshots.** After a visual change, delete the affected files in
   `Tests/__Snapshots__/` and run the suite once, then commit the new images.

## Tests

```bash
xcodegen generate
xcodebuild test -project SleepLikeCEO.xcodeproj -scheme SleepLikeCEO \
  -destination 'platform=iOS Simulator,name=<any iOS 26+ simulator>'
```

Snapshot baselines live in `Tests/__Snapshots__/`. Animated views (aurora, mesh
gradients, parallax) are deliberately excluded from snapshots — they render a
different frame every run.

## Notes and limits

- Alarm permission is requested during onboarding and again on the first
  schedule attempt. Both paths are handled.
- Alarms ring through silent mode and Focus, like the system Clock app.
- A scheduled alarm can be replaced (tap the wake button again) or removed from
  the detail screen. Removal is idempotent and verified by re-reading state.
- `App/PrivacyInfo.xcprivacy` declares the one required-reason API in use
  (UserDefaults, reason CA92.1) — mandatory for App Store uploads since May 2024.
- AlarmKit behaviour and entitlements are Apple's. This kit cannot guarantee App
  Store approval.
- The bundled profile data is generic sample content. It contains no real
  person's name or likeness. What you ship is your responsibility.

## License

Commercial license — see [LICENSE](LICENSE). Short version: build and ship as
many compiled apps as your tier allows, never redistribute the source.

30-day refund, no questions asked. If it doesn't build clean from a fresh clone
on the stated toolchain, I'll fix it or refund you.
