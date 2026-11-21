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

### Critic 1 (fresh subagent; saw only the app, the pass-1 screens and the research): 8 major, 17 minor

| # | Finding | Sev | Pass 2 change |
|---|---|---|---|
| 1 | Onboarding alarm rang once; a 3-day trial got one morning | major | First alarm repeats every day by default ("Repeat every day" switch on the step); later alarms default to daily |
| 2 | Default (yearly) paywall showed no benefits (3.1.2 "benefits not clear") | major | Three benefit lines on every plan |
| 3 | Monthly card hidden under the button on iPhone 13 | major | Smaller avatar and headline, horizontal trial timeline, tighter cards: both plans and the button on one screen |
| 4 | Faces sell on welcome/plan/paywall, "not affiliated" only on list/detail | major | Not-affiliated line on the welcome and the paywall |
| 5 | "See my plan" opened a price | major | "Next: 3 days free, then $29.99/year." above a "Hold to commit to 08:00" button |
| 6 | Goals answer unused; no gain row when the pick isn't earlier | major | "Your extra time" row from the goals; "Want more morning? *X* wakes at 05:30" switch when the pick gains nothing; new snooze line |
| 7 | Detail note cut mid-sentence; grammar | major | Smaller avatar, name and dial so the note shows; "Runs on the treadmill" |
| 8 | "..." menu floated over scrolled cards | major | Menu moved into the header, scrolls away |
| 9 | Price line under the button, small | minor | "3 days free, then $29.99/year. Cancel anytime." right above the button |
| 10 | "if notifications are on" hedge | minor | "We remind you" |
| 11 | "Day 3: charged" while the trial ends on day 4 | minor | Timeline by weekday: Today / reminder day / charge day, from the real dates |
| 12 | "Real wake times" vs "estimates" | minor | "as they told Vogue, CNBC and 60 Minutes" |
| 13 | Locked "Wake at" looked live | minor | Lock icon, "Unlock to wake at 05:30", "3 days free, then $29.99/year" under it |
| 14 | X delayed 2.5 s even when opened on purpose | minor | Immediate outside onboarding |
| 15 | Restore message resized the footer | minor | Toast at the top, gone after 4 s |
| 16 | Names not italic and times not rounded inside titles; quiz times | minor | `Styled` sentences: time in SF Rounded, name italic; quiz time options rounded; welcome ring caption in italic |
| 17 | Progress bar full on the plan while loading | minor | Bar stops short of full on the plan |
| 18 | No proof on the paywall | minor | Loader checks "the source: <interview>"; the plan shows the source (paywall kept short for #3) |
| 19 | No commitment step | minor | Hold to commit |
| 20 | No "you're in" moment | minor | "TRIAL STARTED" / "PRO UNLOCKED", "Free until Monday. We remind you Saturday." |
| 21 | No bedtime help | minor | "In bed by midnight", optional silent "Bedtime nudge at 23:30" |
| 22 | Match card only "ON" | minor | "Rings in 7h 2m · Every day" on the match card |
| 23 | "Manage subscrip-tion" | minor | "Subscription" |
| 24 | Ticker names clipped at the edges | minor | Longer edge fade |
| 25 | SAVE 74% for 74.98% | minor | Rounded: SAVE 75% |

Not done as asked: #1 "Weekdays" chip (the alarm model is daily or once; weekdays would touch every alarm screen, left for later).

## Pass 2 (2026-11-21 01:40 to 05:50)

Verified: UI flows A and B green on an iPhone 13 simulator (iOS 26.4), 36 screens in `docs/img/v11/pass2/`.
The phone run broke twice: the Mac went to sleep at 03:35 (keep-awake now held, runs wrapped in
`caffeinate`) and the iPhone's Wi-Fi debug link drops while it is locked. Safety: the dev app was found
uninstalled, so no test alarm could exist; device screenshot runs now use `-StubAlarms` (alarms in memory
only, audit shows `REAL: 0`), pass 1 already proved a real set and removal on the phone.

Own check of the screens before the critic: both plans and the button now fit on the paywall; the locked
detail shows the whole note; the alarm-on detail still cuts the note's last line under the alarm panel.
Unit tests on the simulator: 57 pass; the 20 snapshot tests mismatch because their baselines are iOS 27 and
the only simulator is 26.4; StoreTests need the phone (8/8 there in pass 1).

### Critic 2 (fresh subagent, pass-2 screens): 7 major, 13 minor

| # | Finding | Sev | Pass 3 change |
|---|---|---|---|
| 1 | Benefits read as a fixed list (3.1.2(a) ongoing value) | major | "Switch to anyone, any day, as often as you like" / "Their bedtime, with a nightly nudge" / "New people added as we research them" |
| 2 | Hold button looked disabled | major | Full cream at rest, hand icon, "Press and hold" line, darker gold sweep while held |
| 3 | 24-hour times confuse US users | major | Sentences, rows, buttons and toggles follow the phone's 12/24-hour setting ("8:00 AM", "Midnight"); the big clock numerals keep their look |
| 4 | Alarm-on detail: three controls, note covered | major | The big button hides while the alarm is on; the panel is the control; Repeat hidden while locked |
| 5 | Paywall shows no product moment | major | Alarm mock-up at the top: portrait, name, 08:00, alarm icon |
| 6 | No value screen | major | New "+2 hours every morning, 730 hours a year, about 18 work weeks" step after the pick, skipped when the pick gains nothing |
| 7 | Home has no alarm switch | major | "Alarm on / off" switch under the match card (locked: opens the paywall); a skip-one-day switch is not possible with AlarmKit's daily schedule |
| 8 | Target list gives no "earlier than you" signal | minor | "+2h" under each earlier time |
| 9 | Plan: name twice, obstacle below the fold | minor | Person card dropped (avatar and role above the title), obstacle line right under the table |
| 10 | Bare loader | minor | Portrait inside the progress ring |
| 11 | Restore toast covered the headline | minor | Message replaces the price line above the button for 4 s |
| 12 | Restore twice | minor | Footer only |
| 13 | Stand-in plan detail read like a monthly bill | minor | Same copy as the real StoreKit card: "3 days free, then $29.99/year ($2.49/mo)" |
| 14 | "CEOs and founders" includes an editor | minor | "10 leaders" |
| 15 | Disabled Continue invisible, square checks | minor | Disabled at 50%, round checks everywhere |
| 16 | Pink/gold times and the unlabeled bar on list cards | minor | Not changed: the per-person accent and hour bar are the store-frame look the brief says to keep |
| 17 | List title italic | minor | Not changed: same reason (sunrise store look, PR #32/#33) |
| 18 | Serif body text on the detail | minor | SF Pro body |
| 19 | "Not now" lets a payer skip the alarm | minor | "Set it later", plus a "Set your 8:00 AM alarm" banner on the list until one is set |
| 20 | Live Repeat toggle on a locked alarm | minor | Hidden while locked |

## Pass 3 (2026-11-21 06:30 to 07:15)

Verified: UI flows A and B green on the iPhone 13 simulator, 37 screens in `docs/img/v11/pass3/` (new gain
screen in flow B). Own check: target chips first read "+0h 30m" and squeezed names to two lines; moved under
the time as "+30m". "In bed by 12:00 AM" now "Midnight". Mock-up caption shortened to "Every day".

### Critic 3 (fresh subagent, pass-3 screens): 3 major, 12 minor, so a 4th pass runs

| # | Finding | Sev | Pass 4 change |
|---|---|---|---|
| 1 | "In bed by 10:00 Pm" (`.capitalized`) | major | Only the first letter is capitalised |
| 2 | Plan text ran under the commit footer | major | Footer gets the paywall's fade |
| 3 | Person picker had no faces; pink deltas read as warnings | major | Portrait on each row, deltas in peach |
| 4 | No proof on the paywall | minor | The alarm card names the source ("Every day · Stanford GSB interview") |
| 5 | Gain screen looked empty | minor | Portrait above the number |
| 6 | Benefits didn't say an alarm rings every morning | minor | First line: "A real alarm at their minute every morning, even on silent" |
| 7 | Restore message hid the price line | minor | Shown as an extra line; the price line stays |
| 8 | "Your extra time" shown with no gain | minor | Hidden when the pick isn't earlier |
| 9 | Small times mixed 24h and 12h | minor | Quiz options and "Bed …" on the detail follow the phone setting |
| 10 | Bedtime nudge sold but off | minor | Turns on after the alarm is set (off again if notifications aren't allowed) |
| 11 | "as they told Vogue…" overclaims | minor | "from their interviews with Vogue, CNBC, 60 Minutes and more" |
| 12 | "Let *X*'s morning ring." awkward | minor | "Wake like *X* tomorrow." |
| 13 | Monthly card's lower edge under the price line | minor | Tighter alarm card and gaps |
| 14 | Denied notifications: reminder silently missing | minor | "Reminders are off. Cancel in Settings before Tuesday to pay nothing." |
| 15 | "Every day" and the Repeat row say the same thing | minor | Not changed: folding the switch into the card reworks the snapshot-tested alarm panel; left for later |

## Pass 4 (2026-11-21 09:00 to 10:30)

Verified: UI flows A and B green on the iPhone 13 simulator, 37 screens in `docs/img/v11/pass4/`. Own check of
the screens: the fade from critic 3 #2 still let the price line sit on top of the plan text, so the footer now
has its own band and the list ends above it (re-run green, screen `b10-plan`). All 3 majors from critic 3 are
fixed. No 4th critic was run: the phone link was down and the morning came first; the next pass starts with one.
