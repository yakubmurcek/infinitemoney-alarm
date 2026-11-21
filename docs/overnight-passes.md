# Overnight 1.1 run: preflight and passes

Run started 2026-11-20 23:50 CET from `docs/overnight-1.1-brief.md`. Task #1730.

## Preflight: what can break mid-run, and the plan for each

| Risk | Seen | Plan |
|---|---|---|
| iPhone on Wi-Fi, not USB | `devicectl` transport `localNetwork`, no iPhone on USB | argent needs usbmuxd (USB only). Device runs use `xcodebuild test` over Wi-Fi instead (proven 23:55: UI test ran, screenshots came back as attachments). argent is for the morning, when he cables it. |
| Phone auto-locks with passcode | unlocked at 23:53 (`passcodeRequired: false`) | Front-load device runs; check `lockState` before each run; if locked, file it and keep building. |
| An alarm rings in his bedroom | CEO Dev had 0 alarms (audit 23:55) | Test alarms only for people whose wake is hours away, scheduled one-shot and cancelled within seconds; the harness asserts 0 alarms at the end. Never touch "Test Wakeup" (fires in 2 min, debug only). No countdown alarms. |
| Sign-in sheets on the phone | 00:05: an Apple Account dialog appeared during a test run; he cancelled it | Debug builds never call `AppTransaction.shared` or `AppStore.sync()`. Purchases in device tests use `SKTestSession.buyProduct` (no sheet). `Product.purchase()` opened a confirmation sheet and timed out after 120 s, so it is not called on device. |
| Local StoreKit in UI tests | the scheme's `.storekit` file is ignored by `xcodebuild test` UI tests (products fail to load) | StoreKit logic is tested with `SKTestSession` unit tests on the iPhone (8 tests green 00:17). The paywall UI runs on a debug store stand-in with the same products and prices. The real sandbox purchase is his morning check on TestFlight. |
| PostHog key missing | brief says so | `secrets get POSTHOG_API_KEY` at build time; empty = no-op SDK never started. Ask filed with steps. |
| Free 1.0 users hit the new hard paywall | 1.0 is live and free | Grandfather any first download of build 3 or older, read from the production `AppTransaction`. |
| Live listing changes by accident | promo text edits the live page; 1.0 appInfo is live | Only touch the 1.1 version and the appInfo in `PREPARE_FOR_SUBMISSION`. No promo text, no submit, no privacy labels. |
| Faces in store frames | #28 portraits are on the list | Capture store shots with portraits hidden; Content Rights untouched. |
| Session dies mid-night | | Push after every milestone, `tasks note 1730`; upload a TestFlight build right after pass 1. |
| Research helpers clash in his Chrome | 3 helpers | Each in its own tab, read-only, no sign-ups. |

## Pass 1 (2026-11-21 00:55 to 01:15)

Built: merged stack + quiz onboarding (welcome, 4 questions, plan loader, plan), hard paywall with trial timeline,
first-alarm step with trial reminder, browse-only list after closing the paywall, account menu, PostHog events,
rating prompt after the 2nd on-time morning, ASO texts in the 1.1 version.

Verified on the iPhone 13 over Wi-Fi (`scripts/device-harness.sh pass1`), silent:

| Check | Result |
|---|---|
| A: fresh install, quiz, paywall, monthly/annual switch, restore with nothing, buy trial, first alarm set (08:00), alarm removed | pass; audit ALARMS 1 then 0 |
| B: quiz, close the paywall (X after 2.5 s), locked list, locked detail, paywall from "Wake at", account menu | pass; ALARMS 0 throughout |
| StoreKit 2 on device (`SKTestSession`): products, annual trial, monthly, restore, trial used up, expiry locks again, verify | 8/8 alone; products failed to load when run right after the UI tests (known device quirk, rerun green) |
| Final cancel-everything | ALARMS 0, NOTIFICATIONS 0 |

Own notes before the critic: the "..." menu button floats over the cards when the list scrolls; "Manage
subscription" wraps with a hyphen in the menu; the paywall header (X, avatar) collides when scrolled.

Screens: `docs/img/v11/pass1/`.
