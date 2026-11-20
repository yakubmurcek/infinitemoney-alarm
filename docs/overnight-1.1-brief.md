# Overnight brief: Sleep Like CEO 1.1 launch-ready

Written 2026-11-20 for an unattended overnight `/goal` run. Jakub is asleep, the cabled iPhone is **in his bedroom**.
Never wait on him: anything that needs his hands or say gets prepared, filed with
`tasks ask "…" -o "pick :: why" -k <kind> --task ID`, and then counts as done.

## 0. First

- `request_keep_awake`; `git pull --rebase --autostash`.
- `tasks add "Sleep Like CEO 1.1 launch-ready: onboarding, hard paywall, analytics" --doing`; fold #1152 (search
  retarget + rating prompt), #1486 and #1188 (new store frames, icon, re-rendered captions) into it.
- Read: `docs/execute-this.md`, `docs/analytics.md`, `docs/competitive-analysis-2026-06.md`,
  `docs/market-research-2026-06.md`, `docs/growth/findings.md`, `docs/store-listing-fix-2026-11.md`,
  `~/Projects/ai-brain/knowledge/reference/ios-app-market.md` (Toll case: 15 onboarding screens, 7 of 57 installs
  saw the price), `ai-brain/knowledge/reference/app-store-connect.md` (3.1.2 rejection, subscription traps),
  `ai-brain/knowledge/reference/argent.md`, and this project's memory files.
- Write a preflight (what can break mid-run, how you avoid it) before building.

## 1. Night rules (hard)

- **Silence.** No sound from the phone all night. Never let an alarm fire: schedule one, check it via AlarmKit
  state, cancel it within seconds. No countdown alarms, no test pushes. "Alarm fires" goes on his morning checklist.
- Device only via argent; never install a simulator runtime. Use the `.dev` build for runs.
- Default text size only. Serif only for titles, SF Rounded times, names italic. No em-dash, no AI tone in copy.
  Keep the "not affiliated with" line. Keep the sunrise store look (PR #32/#33).
- Max 3 helpers (growth agent, effort high), none start their own.
- No account creation, no purchases, no App Review submit, no published App Privacy labels, no change to the live
  listing. Prepare each and file it.

## 2. Base branch

12 PRs are open and stacked. Make `feat/v1.1-launch-ready` by merging, in order, #20 #21 #23 #24 #28 #29 #30 #32
#33. Resolve conflicts keeping the newest intent; build. All work goes on top. One PR into `dev` at the end; his merge.

## 3. Research (the most important part, take hours, don't rush)

Goal: copy what demonstrably works in this market, nothing random.

- **30+ apps**, teardown each: alarm / wake-up (Alarmy, Rise, Sleep Cycle, ShutEye, Loóna, BetterSleep, Pillow,
  SleepTown, Wakeout, top grossing alarm apps US + CZ + DE), morning routine / habit (Fabulous, Routinery, Me+,
  Structured, Finch, Habitica, Atoms, (Not Boring) Habits, Opal), "routine of successful people" / billionaire /
  quote apps, and the top 10 grossing in Health & Fitness and Lifestyle that use a quiz onboarding.
- Per app: onboarding screen by screen (count, every question, social proof, when the price shows), paywall (hard /
  soft / trial, plans, prices, copy, layout), the first screen and first 3 buttons after onboarding, revenue and
  download estimates (Sensor Tower / AppMagic free pages), ratings count, top themes in 1-star and 5-star reviews.
- Sources for flows: ScreensDesign, Mobbin, Page Flows free views, YouTube walkthroughs, App Store screenshots. A paid
  plan that would add real data: file it with the price, don't buy.
- **Videos: 15+** YouTube and TikTok on making subscription apps succeed (onboarding, paywalls, pricing, ASO, quiz
  funnels; indie devs with real revenue numbers, RevenueCat / Superwall / Adapty talks). Watch them with the
  `youtube` skill (transcript + visuals), TikTok via Chrome. Note each claim with the number and URL.
- **Reports:** RevenueCat State of Subscription Apps (latest), Adapty and Superwall paywall benchmarks: hard vs soft
  paywall, trial length, weekly vs annual, Health & Fitness conversion.
- Output: `docs/research-onboarding-paywall-2026-11.md`: per-app table, screen-by-screen for the top 5, patterns
  with how many apps do each, what users ask for, coverage table (source, queries, found, blocked), and **decisions**
  (onboarding flow, questions, paywall copy, plans, prices, first-screen actions), each tied to evidence. Lessons go
  into ai-brain `ios-app-market.md` too.

## 4. Build from the decisions

- **Onboarding:** personalised (wake goal, current wake time, why), ends at the paywall; most users see the price
  within ~6 screens. Alarm permission at the moment it makes sense.
- **Hard paywall**, native StoreKit 2, no paywall SDK. Fallback if research doesn't settle it: annual with 3-day free
  trial + weekly, no free tier. Guideline 3.1.2: title, length, price per plan, Restore, Terms (Apple standard EULA)
  and Privacy links. Local `.storekit` file.
- **App Store Connect** (`node ~/.claude/scripts/asc.mjs`): subscription group + products, localization,
  availability, prices, review screenshot. Check in his Chrome whether Paid Apps Agreement, tax and banking are
  active; if not, file it.
- **Analytics:** PostHog (posthog-ios via SwiftPM, EU host). He creates the account in the morning, so the key is
  missing tonight: read `secrets get POSTHOG_API_KEY`, no key = no-op, and file the ask with exact steps. Events:
  app open, each onboarding step, paywall shown, plan picked, purchase started / done / failed / restored, trial
  started, alarm set, alarm fired / dismissed, person picked, day-2 / day-7 return. Make `docs/analytics.md`,
  `PrivacyInfo.xcprivacy`, `PRIVACY_POLICY.md` (+ redeploy the legal page) and a draft of the App Privacy labels
  agree. Drop "Data Not Collected" from the docs and the unsubmitted 1.1 metadata only.
- **ASO (#1152):** new subtitle, keywords, description for 1.1 (no people's names in name, subtitle, keywords);
  rating prompt after a real win (e.g. 3rd alarm dismissed on time).
- **Polish** every screen to the redesign. Re-render the store frames from the new build.

## 5. Verify

On the iPhone via argent, silently: fresh install, onboarding, paywall, purchase + restore against the local
`.storekit`, alarm scheduled then cancelled. Screenshot every screen and look at each. A fresh subagent reviews the
paywall, purchase, analytics and privacy code; fix what it finds. Tests green. Real ASC products get checked on the
TestFlight build; if the agreement isn't active, that's a filed ask.

## 5b. Three full passes (his ask: pass 1 always feels done and isn't)

Do sections 3 to 5 three times. After each pass a **fresh critic subagent** (not you, no access to your reasoning,
given only the research doc, the screenshots and the app) goes through the app as a stranger who just installed it
and compares every screen with the top 5 competitors' screens. It lists everything that is unclear, ugly,
inconsistent, slower to the paywall than competitors, weaker in copy, or missing what users ask for in reviews,
plus research gaps. The next pass fixes all of it and re-verifies on the iPhone. Log each pass in
`docs/overnight-passes.md`: the critic's list, what changed, before/after screenshots. Pass 3 is done only when its
critic finds nothing major; if it still does, run a 4th.

## 6. Ship to him, not the public

Version 1.1, new build number, archive, upload, internal TestFlight. Fill the 1.1 App Store version (metadata,
screenshots, review notes, subscriptions attached) but don't submit.

## 7. Morning report

SendUserFile + PushNotification, Czech, his format: first line ✅/⚠️/❓, 3-5 short lines, what to try on the phone
(including one real alarm firing), and the one next thing only he can do. It says plainly: create PostHog + paste
the key, publish the App Privacy labels, then submit 1.1.
