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
- `docs/analytics.md`: App Store numbers plus the in-app PostHog events (from 1.1) and how agents read them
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

Every real person has one, in `App/Assets.xcassets/Avatars/`. The style was
picked on 2026-09-22: a glossy 3D cartoon avatar in the spirit of Apple's
Memoji (smooth rounded render, slightly oversized head, soft skin with no
texture), head and shoulders, on a transparent background.

On 2026-11-04 Jakub tried five levels of detail on Bezos and picked level 3:
cartoon enough that it reads as a drawing of the person, not a lookalike.
That keeps the likeness risk with App Review (5.2.1) low.

Never put the words Memoji, Animoji or Genmoji in the app, the listing or the
screenshots: they are Apple trademarks (guideline 5.2.5). The look itself is
fine, and the private generation prompt may use the word. Precedent and risk:
`docs/portraits-research-2026-11.md`.

To add or redo one:

1. Generate it with Figma's `generate_image` (model `gpt-image-2.5-flare`) or
   ChatGPT. The prompt in use (level 3), with the name, face, hair and
   clothes swapped:

   > A stylized 3D cartoon avatar of Jeff Bezos, in the spirit of an Apple
   > Memoji. Smooth rounded toy-like 3D render, slightly oversized head,
   > smooth glossy skin with no wrinkles, no creases, no skin detail. Cartoon
   > face halfway between a toy figure and a caricature: his broad face with a
   > wide rounded jaw, glossy dark brown eyes with a white highlight and a thin
   > soft upper eyelid, his thick dark arched eyebrows, a small rounded nose,
   > his signature wide toothless grin drawn as a clean curve that lifts his
   > round cheeks. No cheekbone or mouth lines. Fully bald head. Navy blazer
   > over a light blue open-collar shirt, drawn as clean smooth shapes with
   > lapels and collar only, no buttons or stitching. Head and shoulders,
   > facing the viewer, centered, the head filling about half the frame with
   > empty space around it so it still reads when cropped to a small circle.
   > Soft studio lighting with a faint cool violet rim light. Isolated subject
   > on a fully transparent background: no scenery, no solid backdrop, no
   > shadow. No text, no logos, no border. Square, 1024x1024.

   **Kept for later: level 2.** Jakub liked it best ("super good") but it looks
   too much like the real person, so it is not used. If likeness ever stops
   being a worry (or for people who agreed to be in the app), this is the one:

   > Jeff Bezos, founder of Amazon, as a clean, simplified 3D cartoon avatar
   > in the spirit of an Apple Memoji. Smooth rounded 3D render, slightly
   > oversized head, soft glossy skin with no wrinkles, pores or texture.
   > Simplified friendly face: clear eyes with simple irises and one
   > highlight, simple eyebrows, a small rounded nose, a gentle closed-mouth
   > smile; only light facial structure, no detailed cheekbones or creases.
   > Keep his likeness through a few key features: fully bald head, his wide
   > smile and strong rounded jaw, navy blazer over a light blue open-collar
   > shirt, clothes drawn as clean simple shapes with minimal folds and no
   > texture. Head and shoulders, facing the viewer, centered, the head
   > filling about half the frame with empty space around it so it still
   > reads when cropped to a small circle. Soft studio lighting with a faint
   > cool violet rim light. Isolated subject on a fully transparent
   > background: no scenery, no solid backdrop, no shadow. No text, no logos,
   > no border. Square, 1024x1024.

   The image model refuses some names (Bob Iger on 2026-11-04). Then drop the
   name and describe the person instead ("a friendly American businessman in
   his early seventies" plus the hair and clothes).

   The levels, for reference: 1 is the first full-detail set (too lifelike),
   4 and 5 were too simple to tell who it is.

2. Figma returns a white background. Cut it out with
   `swift scripts/cutout.swift in.png <id>.png` (macOS Vision).
3. Put the PNGs in one folder, named after each `id` (`bob_iger.png`), and run
   `scripts/import-avatars.sh <folder>`. It downscales them to 384 px.

Anyone without a portrait gets a serif monogram. Snapshot tests use a stub
portrait, so new portraits never need a re-record.

**Before submitting the first build with portraits** (1.0 told App Review
there were none):

- App Store Connect, App Information, Content Rights: switch to "contains
  third-party content".
- Review notes, point 6: say the app shows original cartoon portraits of the
  public figures, drawn for the app, with no photos, logos or trademarks, and
  that the list and every person's screen say nobody shown is affiliated with
  or endorses the app.
- Keep the faces out of the App Store screenshots.

## Notes

- Alarm permission is requested during onboarding and again on first schedule. The Info.plist already includes `NSAlarmKitUsageDescription`.
- Alarms ring through silent mode and Focus, like the system Clock app.
- A scheduled alarm can be replaced (tap the wake button again) or removed from the person's detail screen.
- Alarms ring once by default. "Repeat every day" on the detail screen makes them daily; the last choice is remembered, and flipping it while an alarm is set changes that alarm right away.
- The list marks each person with an alarm (bell + ON or DAILY), and the detail screen counts down to the next ring.
- `PrivacyInfo.xcprivacy` declares the app's only required-reason API (UserDefaults, reason CA92.1) — required for App Store uploads since May 2024.
- Reported wake/sleep times come from public interviews. They are estimates, not lab data.

## How we ship

Every change is a short branch and one pull request into `main` (squash merge, branch deleted). The ruleset on `main` requires the checks to pass on an up-to-date branch: the one `check`, `PR title` (`type(scope): summary`), `PR size` (400 changed lines, lockfiles and generated files left out; the `big-ok` label for an exception) and `gitleaks`. Merging to `main` changes nothing for users: a release goes to TestFlight, then a phased App Store release the owner submits.

Roll back: pause the phased release in App Store Connect and turn the feature off by its remote flag, then a PR reverting the squash commit and a new build.
