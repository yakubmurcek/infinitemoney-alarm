# Onboarding and paywall research for Sleep Like CEO 1.1 (2026-11)

Researched 2026-11-20 to 2026-11-21 for the overnight 1.1 run (`docs/overnight-1.1-brief.md`). Three growth
helpers worked in parallel; their full notes are the appendices below, unchanged:

- **Appendix A**, alarm, wake-up and sleep apps: 20 apps, 5 screen-by-screen walkthroughs (Wayk, Erly, Alarmy,
  Miracle Morning, RISE), 150 recent reviews per app.
- **Appendix B**, habit, routine, motivation and quiz-onboarding top grossers: 37 apps, 5 walkthroughs (Wayk,
  RiseGuide, Life Reset, DAWG, Me+), plus Fabulous and Erly.
- **Appendix C**, 36 watched videos (24 YouTube, 12 TikTok, transcript plus frames) and the subscription benchmark
  reports (RevenueCat SOSA 2026, Adapty State of In-App Subscriptions 2026, Adapty State of Paywalls 2026), the
  Guideline 3.1.2 checklist and the rating-prompt rules.

**Coverage at a glance:** 52 distinct apps (A and B overlap on Wayk, Erly, Alarmy, RISE, Miracle Morning), 36
videos, 3 benchmark reports, Apple's guideline and StoreKit docs. Each appendix ends with its own coverage table
(source, queries, found, blocked). Summary:

| Source | Used for | Found | Blocked / limits |
|---|---|---|---|
| iTunes lookup + search API | ratings, prices, listing | all 52 apps | none |
| iTunes RSS reviews (pages 1-3) | 1-star / 5-star themes | ~150 per app | windows differ per app (8 to 200+ days) |
| Apple RSS top grossing (US, CZ, DE) | which apps earn | H&F, Lifestyle, alarm apps | none |
| ScreensDesign free pages | screen-by-screen flows | 45+ apps | frames past 8 blurred; wording is SD's description, real text needs Full Pro ($229/yr, not bought) |
| Adapty Paywall Library | real paywall copy | 9 alarm/sleep paywalls + others | dated captures |
| Mobbin, Page Flows | flows | partial | most screens behind login |
| YouTube (watch.sh: transcript + frames) | claims with numbers | 24 videos | some auto-captions only |
| TikTok (watch.sh / Chrome) | creator claims | 12 videos | short, often promotional |
| RevenueCat, Adapty reports | benchmarks | SOSA 2026, Adapty 2026 x2 | Superwall publishes no benchmark report |
| App Sprint, AppTweak free | revenue estimates | most apps | App Sprint showed Erly ~10x below the founder's own numbers: order of magnitude only |

## What the market does (counts from the appendices)

| Pattern | Count | Where |
|---|---|---|
| Onboarding ends on a price or trial before the home screen | 16/16 alarm apps with flow data | A, Patterns |
| Personal quiz before the price | 10/16 alarm apps; most of 32 quiz apps | A, B |
| "Building your plan" loader | 8/16 alarm, 25/37 habit/quiz | A, B |
| Personal result ("plan ready") right before the price | 5/16 alarm | A |
| Social proof before the paywall | 11/16 alarm, 26/33 habit/quiz | A, B |
| Hard paywall among 2024-26 alarm and discipline apps | Wayk, Erly, SuperAlarm, 1% Alarm; 7/10 discipline apps | A, B |
| Annual plan preselected | 11/16 alarm, 19/26 habit/quiz | A, B |
| Trial length | 3 days in the 2025-26 alarm apps; 7 days in 12/16 older sleep apps | A |
| Annual price on the closest competitors | $29.99 (Wayk, Erly) | A, B |
| "No payment due now" line | 5/9 captured alarm paywalls | A |
| Trial timeline with a reminder day | 7/16 alarm | A |
| "Free" on the paywall | 9/9 captured, in the button on 6 | A |
| Second offer on close | 4/16 alarm, 8 habit/quiz | A, B |
| Price first shows within 6 screens | 1/16 alarm (median 18 screens); quiz median ~31 | A, B |
| AlarmKit prompt right after the wake time is picked | 3 of 4 AlarmKit apps | A |

What users hate most: having to pay for an alarm, worst when the price shows only after a long quiz (20 of Erly's
69 negatives say so); being charged after a trial or after deleting the app (RISE 39%, Fabulous 43% of
negatives); ads inside alarms; a paywall added to something that used to be free (Hatch, BetterSleep). What they
love: "it actually got me out of bed", routine and identity change, a lifetime option.

What the benchmarks say (Appendix C): hard paywalls convert ~5x freemium at the median (10.7% vs 2.1% download to
paid by day 35) with the same year-1 retention; onboarding paywalls take 82-89% of trial starts on day 0; 5-9 day
trials convert to paid at 37.4% against 25.5% for 4 days or less; annual earns ~2x monthly per install; weekly
plans keep ~1% after a year in Lifestyle; a trial timeline lifts trial starts 20-40%; personalised paywalls
+13-36% ARPU; refunds median 2.5-3.4%, Apple acts near 10%.

## Decisions for 1.1, each with its evidence

| # | Decision | Evidence | Rejected and why |
|---|---|---|---|
| D1 | **Hard paywall at the end of onboarding: no free alarms.** | Hard 10.7% vs freemium 2.1% D35 conversion (C, R1); every 2024-26 alarm app that earns is hard (A); 16/16 alarm apps put a price before home (A). | Freemium: 5x lower conversion at our traffic. |
| D2 | **A close button appears after 2.5 s and leads to a browse-only list; every "Wake at" opens the paywall again.** Still hard in RevenueCat's sense (no free core use). | No-X paywalls raised refunds more than trials (C, V1); Apple scrutiny of no-exit paywalls (C, V13); browsing shows what you pay for (3.1.2). | No X at all: Adapty sees +48% trials but the refund and review risk falls on a 0-rating app. |
| D3 | **Plans: Yearly $29.99 with a 3-day free trial (preselected) and Monthly $9.99, no trial.** Yearly shown as "$2.49/month", "SAVE 74%". | $29.99/yr with a 3-day trial is exactly Wayk and Erly, the alarm apps earning $50-150K/month (A, B); annual preselected 11/16 (A); annual ~2x monthly RPI (C, R15); monthly without trial (C, V2, P9). | 7-day trial: better trial-to-paid in reports (C, R5) but the closest competitors all run 3; brief fallback is 3. Weekly: ~1% year-1 retention in Lifestyle (C, R17). Revisit with PostHog data. |
| D4 | **Paywall copy: personal headline ("Wake at 05:30 like Satya Nadella."), "No payment due now", a 3-step trial timeline (Today, Day 2 reminder, Day 3 charge), "Start my free trial" style button, the exact price line next to it.** | Personalised +13-36% ARPU (C, P9, V16); "No payment due now" 5/9 (A); timeline 7/16 and +20-40% trial starts (A, C V5); "free" in 9/9 (A). | Trial toggle: Apple scrutiny (C, V13). Exit discount: needs volume, Apple stricter in 2026 (C). |
| D5 | **Send the reminder for real**: local notification on day 2 at 10:00, asked after purchase with a toggle on. | Charged-after-trial is the #2 hate theme (A, B); Blinkist and Duolingo do it (C). | Promising a reminder without sending one. |
| D6 | **Quiz: welcome, 4 questions (goals, wake now, whose morning, what stops you), a 3-line "building your plan" loader, a personal plan, then the paywall. Price on screen 7.** | Quiz 10/16, loader 8/16, plan-ready 5/16 (A); winners' order "why, personal question, their problem, result, paywall" (C, V7, V26, V27); 6-10 screens to paywall (C, V12). | 30+ screen quizzes (market median): Erly's top complaint is exactly that (A). |
| D7 | **Say it costs money early**: the welcome screen states "3 days free, then $29.99/year" under the button, and the listing says it. | 20/69 Erly negatives: price only after setup (A); Wayk, which states it in its listing, has 1/18 such complaints (A). | Hiding the price until the paywall. |
| D8 | **The "whose morning" question is the person pick**: every roster entry with wake time and role; their match drives the plan, the paywall headline, the first alarm and a "Your match" card on the list. | RiseGuide's figure-picker is the nearest screen (B); nobody builds the flow around a named person (A, B): our wedge. | Generic goal-time picker. |
| D9 | **Alarm permission after paying, at "Set my 05:30 alarm"**, then the alarm is set for tomorrow. | AlarmKit prompt right after the time pick (3/4, A); first value = the first alarm (C). Before payment it would set free alarms, against D1. | Prompt on the first screen (Toll case: early asks lose people). |
| D10 | **Social proof: only what is true**: the people's sources (Vogue, CNBC, 60 Minutes, NYT). No ratings badge or user counts. | 11/16 show proof (A), but we have 0 ratings; fake proof is a 2.3.1 risk. | "Loved by 10,000 early risers". |
| D11 | **Rating prompt after the 2nd on-time morning** (app opened within an hour after an alarm rang), plus "Rate" in the menu. Never in onboarding. | Apple caps 3/year, advises after a positive action (C, RR1-RR3); ~75% never open twice so not the 4th (C, V11); Wayk's pre-paywall prompt inflates ratings without fewer complaints (A). | Brief's "3rd alarm dismissed": AlarmKit doesn't report dismissals to the app; the 3rd morning loses most users. |
| D12 | **Free 1.0 users keep everything** (first download build 3 or older, from the production AppTransaction). | Taking away a free feature is the #4 hate theme (A: Hatch); 3.1.2(a) (C). | Paywalling 1.0 users. |
| D13 | **Restore, Manage subscription, Terms, Privacy in a menu on the list; Terms (Apple EULA), Privacy and Restore on the paywall; description ends with the subscription block.** | 3.1.2 checklist (C, section 3): most common 2026 rejection is missing EULA link in the description. | |
| D14 | **Funnel analytics instead of A/B tests**: PostHog events per screen, plan, purchase, alarm, return. | ~200 subs per variant needed for a readable test (C, P15); we have ~1 download/month. | Paywall SDK experiments. |
| D15 | **Category stays Lifestyle for now**; Health & Fitness flagged for Jakub (beats Lifestyle on every benchmark row, C 19). | | Changing category overnight: his call. |

Open questions this research can't settle: real drop-off per screen for us (PostHog will show it), whether 3 or
7 days converts better for a person-led alarm, and whether a lifetime plan (5/20 alarm apps, praised in reviews)
adds money at our size.


---

# Appendix A: Alarm / wake-up / sleep app teardown for 1.1 (20 apps)


Read 2026-11-20 to 2026-11-21 by the growth helper (alarm/sleep slice). Builds on
[`docs/competitive-analysis-2026-06.md`](../../competitive-analysis-2026-06.md) (June/Aug data), does not redo it.
Goal: what the apps closest to "pick a routine, set an alarm, hard/trial paywall" demonstrably do, so 1.1 copies
evidence, not taste.

### How to read this file

- **Ratings** = iTunes lookup API, US storefront unless marked, pulled 2026-11-20
  (`https://itunes.apple.com/lookup?id=<id>&country=us`, also `cz`, `de`).
- **Flows** = ScreensDesign (SD) free app pages (`https://screensdesign.com/apps/<slug>/`). Each page lists every
  captured frame with a timestamp and a one-line description (alt text) plus chapter names, free. Frames 1-8 show
  unblurred; later frame images are blurred ("Unlock Pro"), so everything past frame 8 comes from SD's own
  descriptions, not from my reading of the image. Frame captures are from SD's recording of a fresh install (date
  not shown per app; Wayk frames show April 2026, Alarmy May 2026).
- **Paywall copy** = unblurred paywall screenshots in the Adapty Paywall Library (`https://adapty.io/paywall-library/<slug>/`),
  capture date given per app. Where no screenshot exists, SD descriptions or user reviews (marked).
- **Counting rule for "price first shows" (use the same rule when merging):** SD frame number of the first frame
  that shows a price or a trial offer, SD numbering (splash = frame 1). In brackets: **app screens before it** =
  frames before the paywall minus splash frames minus iOS system modals (permission, ATT, sign-in sheet, rating
  sheet). SD sometimes records one screen twice (picker open/closed), so these are frames, not unique screens.
- **Prices**: two sources, kept apart. "Paywall" = what the captured paywall showed. "IAP list" = the App Store web
  page's In-App Purchases list (`https://apps.apple.com/us/app/id<id>`), which shows up to 10 products including old
  and A/B-test tiers, so it is not the price a new user sees today.
- **Reviews** = the 150 most recent US written reviews per app (RSS pages 1-3,
  `https://itunes.apple.com/us/rss/customerreviews/page=N/id=<id>/sortby=mostrecent/json`), date range per app below.
  Written reviews skew far more negative than star averages (Hatch: 113 of 150 are 1-2 star against a 4.53 average).
  Theme counts are **keyword hits** unless marked **hand-coded** (I read every review in that bucket).
- **Revenue/download estimates**: ScreensDesign (method unstated), App Sprint free checker
  (`https://appsprint.app/apps/<id>`), Adapty library (same numbers as App Sprint for every app checked: Wayk
  $100K/200K, SuperAlarm $70K/60K, so not an independent source). Sensor Tower stopped free estimates ~2026-10-20.
  Small-app estimates run ~40% low (findings.md #24) and can be wildly off: **App Sprint shows Erly at <$5K/month and
  6K downloads; Erly's founder showed ~$50K in 28 days and ~50K downloads in 30 days on camera in July 2026**
  ([Starter Story, 2026-07-05](https://www.youtube.com/watch?v=uvIcGuN2iO8)). Treat every estimate as order of
  magnitude.

### Top-grossing alarm apps in US, CZ, DE

Apple's top-grossing RSS (`https://itunes.apple.com/<cc>/rss/topgrossingapplications/limit=200/genre=<g>/json`,
caps at 100 entries) for Utilities (6002), Health & Fitness (6013), Lifestyle (6012), read 2026-11-20:

| Storefront | Alarm apps in top-100 grossing | Sleep apps in top-100 grossing H&F |
|---|---|---|
| US | **Alarmy #29 Lifestyle** (no alarm app in Utilities top 100) | Hatch Sleep #7, BetterSleep #40, Sleep Cycle #53, RISE #54, ShutEye #77, SleepSense #92, SleepWatch #99 |
| CZ | **Alarmy #17 Lifestyle** | Sleep Cycle #62, Pillow #82 (plus Livity, Sleevi, Sleep Monitor) |
| DE | **Alarmy #30 Lifestyle** ("Alarmy – Wecker und Schlaf") | Napper (baby) #6, Sleep Cycle #28 |

**Alarmy is the only alarm app in a top-100 grossing chart in all three storefronts.** Below it, the next alarm
apps by store search rank and estimates are Wayk, Erly, SuperAlarm (US), and the ad-funded utilities Alarm Clock for
Me, Alarm Clock HD (US/CZ/DE all show the same set; DE adds Wayk "Wecker mit Mission" #8 for "wecker"). Searches:
`alarm clock`, `wake up alarm` (US), `budík`, `alarm clock` (CZ), `wecker`, `alarm clock` (DE) via
`https://itunes.apple.com/search?term=...&country=<cc>&entity=software`.

### Per-app table

Same columns for every app. "n/c" = not captured by any free source I could reach (see coverage table).

| App | App ID | Ratings count + avg (US today; CZ / DE count) | Onboarding: screen count, questions in order, social proof, price-first frame | Paywall type | Plans + prices (USD) + trial | Paywall copy + layout | First screen after onboarding + first 3 buttons | Revenue / download est. (source) | Top 1-star themes (150 recent) | Top 5-star themes | Sources |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **Wayk** (Dialed Labs) | 6758021281 | 21,447 · 4.72 (CZ 49 / DE 1,575) | 102 SD frames total; paywall at frame 49-51 [42 app screens before]. Questions: morning person? · age · gender · morning habits · snooze habit · how many alarms · wake to one alarm? · morning habits · how you feel about alarms · how you feel after waking · minutes until fully awake · time you get out of bed · ideal wake time · pick mission · set alarm 5:20 · days · sound · alarm during mission? · where heard · referral code. Value screens between (energy graph, before/after, "biology, not laziness", time gained, Tim Ferriss quote, 5.0x gauge). Social proof: star rating + "Build my plan" at frame 5, review sheet frame 33 | **Hard** (listing: "an active Wayk Pro subscription is required to set alarms") + 3-day trial | Paywall: **3 days free, then $29.99/yr shown as "$2.50/month"**, "View All Plans" (yearly vs monthly). IAP list: $6.99/wk, $9.99/mo, yearly $19.99 / $29.99 / $39.99 / $59.99 (price test) | Headline "Get up earlier with an alarm you can't skip or delete"; pills "4.8 from 20K ratings", "Join 500K early risers", "2,333 other people have subscribed today"; card "3 days for Free"; "No Payment Due Now"; CTA **"Start your FREE trial"**. Sequence of 4 paywall frames (trial intro, reminder bell "Continue For Free", plan picker with timeline, Apple sheet) | Home: empty alarm state + volume warning card, referral sheet "Go to Referrals" ($10 per referral). Buttons: Go to Referrals · Add Alarm · Settings tab | SD $150K/mo, 150K installs; App Sprint/Adapty $100K, 200K (Sep 2026) | Charged after trial / couldn't cancel 6, pay to use 6 (hand-coded of 18 negatives); can't delete / won't stop ringing 2; unreliable alarm 2. 18 of 150 negative, but the 150 cover only 27 days (~20 negatives/month, about 2x Erly's rate) because a pre-paywall rating prompt floods the feed with 5-stars | Actually wakes me / no snooze (36 keyword hits), missions fun (11) | [SD](https://screensdesign.com/apps/wayk-alarm-clock-to-wake-up/), [Adapty](https://adapty.io/paywall-library/wayk/), [App Store](https://apps.apple.com/us/app/id6758021281), [App Sprint](https://appsprint.app/apps/6758021281) |
| **Erly** (Glacier Labs) | 6751428380 | 16,214 · 4.78 (77 / 359) | Not on SD or Adapty. From reviews: long quiz ("whole questionnaire", "5 mins of setup", "15 minutes", "20mins"), alarm/mission setup, then "save your progress" Apple/Google sign-in, then trial paywall with no close button ("where's the X button"). Price-first frame n/c; after the whole quiz per 20 hand-coded reviews | **Hard** ("An Erly subscription is required to unlock full access") + 3-day trial | Founder: free trial then **$29.99/yr or $9.99/mo** (2026-07). Reviews also cite $39.99/yr (2026-06). IAP list "Unlimited" $6.99 / $9.99 / $19.99 / $29.99 / $39.99 | n/c (paywall built on Superwall, per founder). Reviews quote "We want you to try Erly FOR FREE" | n/c | Founder on camera: ~$50K revenue last 28 days, ~50K first-time downloads last 30 days, 200K downloads in 2026 (2026-07-05). App Sprint now: <$5K, 6K/mo | **Pay to use: 41 keyword hits of 69 negatives; hand-coded: 20 of 69 say the price came only after the quiz/setup** ("tell us that from the start"); many are students/teens. Push-up detection 3 | Wakes me / can't turn it off (8), life changing (5) | [App Store](https://apps.apple.com/us/app/id6751428380), [founder video](https://www.youtube.com/watch?v=uvIcGuN2iO8), [App Sprint](https://appsprint.app/apps/6751428380) |
| **SuperAlarm** (Jiseop Han) | 6480463426 | 5,521 · 4.53 (10 / 90) | Not on SD. Reviews: questions and "challenges" (missions) first, then paywall ("right when I filled out all the questions"). 3-step paywall (progress bar 1/3 visible) | **Hard** per reviews ("won't work unless you pay", "doesn't let me get past the paywall") + 7-day trial; close X visible on step 1 | Paywall step 1: **"Just $39.99 per year ($3.33/mo)"**. IAP list: weekly $4.49/$4.99, monthly $9.99, yearly $29.99 / $39.99 / $49.99, lifetime $34.99 / $69.99 | "We want you to try SuperAlarm for free"; phone mockup of a scan mission ("Found the toothbrush"); "No Payment Due Now"; CTA **"Try Now"**; Restore Purchase (Adapty capture 2026-10-14) | n/c | App Sprint/Adapty $70K/mo, 60K downloads (Sep 2026) | Pay to use 41 keyword hits of 84; in the 22 newest negatives I read: ~12 pay-required, 4 "tell me it costs money first"; alarm failed 5; lifetime buyer locked out 1 | Wakes me up (13) | [Adapty](https://adapty.io/paywall-library/superalarm/), [App Store](https://apps.apple.com/us/app/id6480463426) |
| **Alarmy** (Delight Room) | 1163786766 | 252,359 · 4.76 (1,614 / 15,245) | 138 SD frames; paywall at frame 18 [13 app screens]. No quiz: 3 value screens (trophy + download stats, "other apps vs Alarmy" alarm lists, medical-journal endorsements, "Get started") · set first alarm time 4:00 (1/4) · notification warm-up · AlarmKit + notification system prompts · wallpaper · sound + volume · mission (Math) · "All set! 100%" · ATT warm-up + prompt · paywall | **Freemium** (core alarm free) with trial paywall closing onboarding, closable X | Paywall (2026 captures): **Yearly $69.99 shown as $5.83/mo, "35% OFF" vs $107.88, 7-day free trial (selected)**; Monthly $8.99 "No free trial included"; Lifetime $167.99. Older capture: Monthly $7.49 vs Annual $59.99 ($5.00/mo, 33% off). IAP list also $4.99 Basic/Light | "PRO", laurel "#1 App Store", "#1 Ranked alarm app in 97 countries", headline **"It is not charged right now, Free Trial for 7 days"**, 3 stacked plan rows, "Experience the Life 50 Million Users Are Enjoying for Yourself", CTA **"Start Free Trial"**, footer "7 days free, then $69.99 /year" | Post-purchase "Alarmy Pro" welcome, Sign in with Apple (cloud sync), then alarm list: weekday/weekend alarm cards with toggles, "next ring in", bottom nav. Buttons: alarm toggle · + (new alarm) · Mission/Sleep/Morning tabs | SD $660K/mo, 550K installs; App Sprint $600K, 500K; Adapty $500K | 13 negatives of 150 in an 8-day window (~49/month): bugs 4, billing 3, ads 2 | **Wakes me up / heavy sleeper (36)**, missions fun (7) | [SD](https://screensdesign.com/apps/alarmy-loud-alarm-clocksleep/), [Adapty](https://adapty.io/paywall-library/alarmy/), [App Store](https://apps.apple.com/us/app/id1163786766), [App Sprint](https://appsprint.app/apps/1163786766) |
| **RISE** (Rise Science) | 1453884781 | 74,846 · 4.73 (130 / 2,247) | 170 SD frames; paywall at frame 49-50 [43 app screens]. 5 value screens · social proof carousel · how did you hear · gender · age · student? · goal (e.g. reduce anxiety) · lifestyle challenges · go-to sleep practices · energy boosts · motion warm-up + prompt · Apple Health warm-up + prompt · ATT · notification warm-up + prompt · "building your plan" · **sleep need result (8h 30m)** · sleep debt · energy schedule ("SEE THE FUTURE") · value carousel · testimonials "Try Rise" · paywall | **Hard** ("A Paid Subscription (or free trial) is required") + 7-day trial; **30-day money-back guarantee** modal before plans | Paywall: 7-day free trial vs 1-month plan, notification toggle, "Redeem 7 Days Free". IAP list: yearly $69.99 / $59.99 / $35.99, $9.99, "AI Expert Access" $29.99. Reviews cite $69.99/yr, $29.99/mo, $75 | (SD description) social-proof badges, trial options, CTA **"Redeem 7 Days Free"**; trial-reminder toggle on the paywall; Adapty n/c | After paywall onboarding continues: email sign-up · trial billing timeline · ideal bedtime window · calendar permission · "which alarm do you use now?" · earliest weekday wake time · smart-alarm set (8:16a). Buttons: Continue · Remind Me · Find Wake Window | SD $460K/mo, 150K installs | **Charged after cancelling / trial converted (30 keyword hits of 70)**, price (18), pay to use (10) | Easy/design (10), energy/sleep-debt insights (9) | [SD](https://screensdesign.com/apps/rise-sleep-tracker/), [App Store](https://apps.apple.com/us/app/id1453884781) |
| **Sleep Cycle** | 320606217 | 32,490 · 4.68 (556 / 6,044) | 91 SD frames; paywall at frame 13 [10 app screens]. Intro demo (smart alarm, tracking) · welcome with badges · health-data consent · how did you hear · sign up (Apple/email) · sleep goals · notification warm-up + prompt · paywall | **Freemium** + 7-day trial paywall in onboarding (closable X on some variants) | Paywall: **7 days free, then $57.99/yr** (a later variant $39.99/yr). IAP list: $57.99, $39.99, $34.99, $29.99, $19.99, $11.99, $9.99, $2.99 | Headline **"How your free trial works"** (variant "How your subscription works"); timeline: Install the app ✓ · Today: get instant access · **Day 5: trial reminder** · Day 7: trial ends, "if you cancel before, you can still use the limited version"; CTA **"Start free trial - 7 days"** / "Try 7 days free" / "Continue"; Restore, Redeem code (7 Adapty captures, 2025-12 to 2026-07) | Home: wake-up time picker with wake-up window + Start button, bottom nav. Buttons: time wheel · Start · Sleep aids tab | SD $650K/mo, 50K installs; Adapty $500K | Billing (16), pay to use (15), update worse (13) | Tracking insights (27), habit (10) | [SD](https://screensdesign.com/apps/sleep-cycle-tracker-sounds/), [Adapty](https://adapty.io/paywall-library/sleep-cycle/), [App Store](https://apps.apple.com/us/app/id320606217) |
| **ShutEye** (Enerjoy) | 1490078804 | 350,486 · 4.76 (351 / 15,852) | 145 SD frames; paywall at frame 29 [24 app screens]. Notification prompt first · "#1 Sleep App" · 4.8 rating emblem + user stats · hours of sleep · satisfaction · CBT-I science · duration · snoring/apnea symptoms · night waking · wake tired · sleep chart + stats · position · habits · good vs bad habits · impact · prior diagnoses · risk analysis · plan loading with social proof (14%, 69%) · sleep events · patent features · white noise pick · stories · testimonial · paywall | **Soft** + 7-day trial; second "special offer" paywall with countdown on dismiss | Paywall: **7-Day Free Trial, then $59.99/yr (only $4.99/month)**; 1 month $9.99. Special offers: $29.99/yr (50% off, countdown), 6-month $19.99 | Headline **"Just ShutEye, and sleep well"**; feature carousel (apnea warning, white noise, "You Snored!"); toggle "Free Trial is enabled"; timeline Today 7 days FREE $0.00 · **Day 5 Reminder $0.00** · Day 7 $59.99/yr (struck $99.99); "No Payment Due Now!"; CTA **"Start My FREE Trial"** / "Continue" (Adapty 2026-01 to 2026-07) | "Great Start", privacy, mic, Apple Health, setup guide, ATT, then sleep aids. Buttons: Continue · Grant access · Not now | SD $250K/mo, 80K installs; Adapty $100K | **Charged / trial / cancel (46 keyword)**, price (23), bugs (20) | Sounds (8), tracking (5) | [SD](https://screensdesign.com/apps/shuteye-sleep-tracker-sound/), [Adapty](https://adapty.io/paywall-library/shuteye/), [App Store](https://apps.apple.com/us/app/id1490078804) |
| **BetterSleep** | 314498713 | 390,914 · 4.74 (699 / 8,070) | 177 SD frames; paywall at frame 20 [16 app screens]. Notification + ATT prompts first · welcome · ratings + media logos + testimonial · "You today vs You in a week" · satisfaction · reinforcement chart · goals · hours · which describes you · age · schedule · duration goal slider · science fact · sounds demo · coach · recorder · plan loading with stats · paywall | **Freemium** + 7-day trial; "Last chance 30% off" offer | Paywall: 7-day free trial, Family / Duo / Individual, **$69.99/yr** (Apple sheet). Offer: "Try 7 days free then ~~$69.99~~ $52.99/year" | "Last chance / 30% OFF / Lifetime access to our sleep tracker…", CTA "Continue"; main paywall plan picker (Adapty 2025-07 to 2026-06) | Email capture, chatbot intro ("Yes, please"), attribution survey (TikTok), home: greeting, quick actions, content cards, mini player | SD $590K/mo, 80K installs; Adapty $500K | **Pay to use / locked content (42 keyword of 100)**, update worse (33), price (21) | Sounds/relax (9) | [SD](https://screensdesign.com/apps/bettersleep-relax-and-sleep/), [Adapty](https://adapty.io/paywall-library/bettersleep/), [App Store](https://apps.apple.com/us/app/id314498713) |
| **Loóna** | 1465238901 | 26,844 · 4.56 (124 / 925) | 93 SD frames; paywall at frame 19 [17 app screens]. Value screens · welcome · **name** · pronouns · age · bedtime target · notification prompt · goals · problem framing ("wandering mind") · content prefs · scenarios · **favourite colours** · narrative style · where heard · plan building 80% with testimonial · "personalization complete" greeting by name · paywall | **Freemium** + 7-day trial toggle; welcome offer | Paywall: 1 month "$5.00/week" vs **one-time welcome offer 12 months $1.92/week "SAVE 140 $" ($99.99/yr)**; "Not sure? Enable free trial" toggle. IAP list $39.99/yr, $12.99/mo, $59.99, $99.99 | 5-star testimonial at top ("first one to genuinely help me sleep"), toggle, plan rows, "Secured by the App Store. Cancel anytime", CTA **"Continue"**, Skip (Adapty 2026-01) | Email modal with trial reminder, home "daily sleep picks" + "Play & Color" | SD $56K/mo, <5K installs | Price (18), billing (14), update worse (13) | Relax/sleep (41), design (14) | [SD](https://screensdesign.com/apps/loona-sleep-reduce-anxiety/), [Adapty](https://adapty.io/paywall-library/loona-sleep-stories/), [App Store](https://apps.apple.com/us/app/id1465238901) |
| **Pillow** (Neybox) | 878691772 | 95,853 · 4.37 (1,637 / 8,859) | 131 SD frames; paywall at frame 24 [18 app screens]. Welcome · privacy "I accept" · birth year · sex · weight · height · bedtime · notification warm-up + prompt · wearables · motion warm-up + prompt · Health warm-up + prompt · mic warm-up + prompt · iCloud · medical disclaimer · "Let's begin" · paywall | **Freemium** + 7-day trial | Paywall: **7 days free, then $39.99/yr "Only $3.33 per month"**. IAP list: $39.99/yr, $19.99/mo, $59.99/quarter | "Pillow Premium / Your free 7-day trial"; timeline Today · **In 5 days: trial reminder** · In 7 days; "No payment today"; CTA **"Start Free Trial →"** (Adapty 2025-05) | Dashboard: circular sleep progress, 2 feature cards, "what's new" modals | SD $100K/mo, 15K; Adapty $100K | Billing (31), pay to use (22) | Tracking (25) | [SD](https://screensdesign.com/apps/pillow-sleep-tracker/), [Adapty](https://adapty.io/paywall-library/pillow/), [App Store](https://apps.apple.com/us/app/id878691772) |
| **SleepTown** (Seekrtech, Forest makers) | 1210251567 | 1,468 · 4.65 (49 / 328) | n/c (not on SD/Adapty). Last update 2023-11-23 | **Paid app $1.99**, no IAP | $1.99 once | none | n/c | App Sprint <$5K (rank unavailable) | App must stay open / too strict (5), alarm didn't ring (2) | **Fun, building a town (44)**, habit/bedtime consistency (18), cute design (16) | [App Store](https://apps.apple.com/us/app/id1210251567) |
| **Wakeout!** (workout, not alarm) | 1242116567 | 8,547 · 4.52 (44 / 478) | 85 SD frames; paywall at frame 27 [21 app screens]. ATT · 10 "sedentary crisis" scare/science slides (NYT, MedicalNewsToday) · Apple Health · Watts metric · schedule + notifications · Sign in with Apple · health issues quiz · customer stories · paywall | **Hard** ("requires... an active subscription") + 7-day trial | Paywall: free week + yearly "60% off". IAP list: $59.99/yr, $69.99, $47.99, $12.99/mo, $4.99 | Benefits grid, trial timeline, FAQ, yearly vs monthly, CTA "Get Started" (SD description) | Home: daily activity tracker + exercise carousels | SD <$5K; Adapty <$1K | Billing (17), account/2FA login (12) | Fun (23) | [SD](https://screensdesign.com/apps/wakeout-break-the-sit-habit/), [App Store](https://apps.apple.com/us/app/id1242116567) |
| **Hatch Sleep** (hardware companion) | 1158048301 | 62,186 · 4.53 (1 / 15) | n/c | Freemium + Hatch+ subscription; device owners | IAP list: $4.99-$9.99/mo, $49.99-$59.99/yr | n/c | n/c | App Sprint **$2M/mo**, 80K (#7 top grossing H&F US) | App glitchy / can't connect (29), update moved features behind paywall, incl. "prevents me from even just setting an alarm without" paying (13+) | n/a (7 five-star) | [App Store](https://apps.apple.com/us/app/id1158048301), [App Sprint](https://appsprint.app/apps/1158048301) |
| **Alarm Clock for Me** (Mosaic) | 749124884 | 123,664 · 4.59 (486 / 11,634) | n/c | **Ad-funded freemium** + subscription | IAP list: weekly $0.99 / $1.99 / $2.99 (with free trial), yearly $19.99 | n/c | n/c | App Sprint $5K, 20K | **Ads, incl. "loud ad in the middle of the night" (46)**, billing (22), "$2.99 a week for an alarm" | n/a (15 five-star) | [App Store](https://apps.apple.com/us/app/id749124884) |
| **Alarm Clock HD** (Impala) | 476555713 | 104,567 · 4.53 (280 / 3,760) | n/c | Ad-funded + subscription | IAP list: weekly $1.99, monthly $1.49-$2.59, yearly $9.99-$29.99, one-time $5.49 / $14.99 | Adapty capture 2023 only | n/c | App Sprint <$5K; Adapty $5K | **Unskippable ads before setting an alarm (61)**, update worse (29) | n/a | [App Store](https://apps.apple.com/us/app/id476555713), [Adapty](https://adapty.io/paywall-library/alarm-clock-hd/) |
| **Miracle Morning Routine** (Hal Elrod) | 1581511740 | 5,208 · **4.89** (8 / 127) | 126 SD frames; free-week video paywall at frame 9 [7 app screens]. Book cover + media logos · "3 million" users + habit arc · testimonials + 4.9 rating "Get Started" · rate your morning routine (slider) · familiarity with Miracle Morning · life areas to improve · desired feelings · paywall (video) | **Soft** (freemium; locked content, more paywalls on Affirmations / Visualization) + free week | Paywall: "Redeem my FREE week". IAP list: yearly $59.99 / $69.99 / $99.99, monthly $12.99 / $16.99, Black Friday $35.99 | Full-screen founder video + CTA **"Redeem my FREE week"** (SD description) | After account + S.A.V.E.R.S. carousel + reminder time + notifications + calendar + **hold-to-unlock Hal Elrod affirmation**: dashboard "Day 0" hero, streak 0, list of 6 routine steps. Buttons: Start Day 0 · first routine step · Library tab | SD $10.1K/mo, <5K | Billing (9), price (6); only 18 negatives | **Routine/habit (37), life changing (17)**, the book/Hal | [SD](https://screensdesign.com/apps/miracle-morning-routine/), [App Store](https://apps.apple.com/us/app/id1581511740) |
| **Flow - Wake Up** (dock + app) | 6761572707 | 401 · 4.07 (0 / 1) | 121 SD frames; paywall at frame 33 [26 app screens]. Own a dock? · gender · birthday · main struggle · bedtime · app-block minutes · Screen Time warm-up + prompt · notifications warm-up + prompt · **alarm (AlarmKit) warm-up + prompt** · calendar sync · **App Store rating sheet** · "preparing sleep mode" · Apple/Google sign-in · plan code · referral code · paywall | Trial paywall (hard/soft n/c); sells a $40 NFC dock too | Paywall: **3-day free trial, $39.99/yr** vs monthly. IAP list $9.99-$99.99 | Product mockup "Next" · **trial-reminder screen where the user picks when to be reminded (2 days selected)** "start free week" · plan comparison | Home: no upcoming alarms, sleep-tracking button, "create alarm" | SD no estimate | Billing (19), price (17), bugs (15), unreliable alarm (10) | n/a | [SD](https://screensdesign.com/apps/flow-wake-up/), [App Store](https://apps.apple.com/us/app/id6761572707) |
| **Clucky - Loud Alarm Clock** (solo dev, Aug 2026) | 6792550911 | 4 · 4.0 | 89 SD frames; paywall teaser at frame 31 [27 app screens]. Mascot "Tap to wake" · "Build my routine" · alarm habits · how many alarms · backup alarms vs missions · what keeps you in bed · usual wake time · goal wake time · **"+240 minutes" time saved** · set alarm 5:00 · days · **AlarmKit warm-up + prompt** · mission · sound · volume test · hold egg "I promise" · "hatching your plan" · morning plan · reviews · name + Sign in with Apple · notifications · paywall | Trial paywall, 1-week | Paywall: lifetime selected first ("Get Lifetime Access"), then yearly with free week. IAP list: lifetime $9.99, yearly $19.99, weekly $3.99, monthly $2.99 | "No payment due" trust line, product mockup; backup-alarm notification warm-up mid-paywall | "Your first alarm is set for 5:00 AM" + See My Alarm | none | none (no reviews) | n/a | [SD](https://screensdesign.com/apps/clucky-loud-alarm-clock/), [App Store](https://apps.apple.com/us/app/id6792550911) |
| **SleepWatch** (Bodymatter) | 1138066420 | 328,421 · 4.65 (1,825 / 5,741) | 151 SD frames; paywall at frame 21 [17 app screens]. "300,000+ 5-star reviews" · goal · Apple Watch? · testimonial · account · height · sex · weight · birthday · notification warm-up x3 + prompt · consent · Health guide + prompt · disclaimer · paywall (9 paywall variants in a row) | Freemium + 7-day trial | Paywall: 7-day free trial, then **$39.99/yr**. IAP list: $39.99 / $29.99 / $24.99 / $19.99 yearly tests, $3.99-$5.99/mo | "Find Your Best Sleep With PREMIUM", sleep-graph video, feature list, "7 Day Free Trial, Then $39.99/year. Cancel anytime", CTA **"Continue With Free Trial"**, Skip (Adapty 2024-2026) | Starts a sleep-tracking session | SD $150K/mo, 25K; Adapty $100K | Bugs/crashes (28 keyword of 105 negatives), ads (19), billing (15), update worse (15) | Tracking (4); only 13 five-star | [SD](https://screensdesign.com/apps/sleepwatch-top-sleep-tracker/), [Adapty](https://adapty.io/paywall-library/sleepwatch-top-sleep-tracker/) |
| **1% Alarm** (solo dev, 2026) | 6760252122 | 722 · 4.67 (29 / 543) | n/c. Reviews: whole process, then subscription | **Hard** ("1% ALARM REQUIRES A PREMIUM SUBSCRIPTION. START YOUR FREE TRIAL") + 3-day trial (reviews) | IAP list: Pro $49.99/yr, monthly $14.99, annual discount $31.99 | n/c | n/c | App Sprint <$5K | Pay to use 4 of 7, "got done with the whole process and it costed money" | n/a | [App Store](https://apps.apple.com/us/app/id6760252122) |

Also checked, not tabled: Loud Alarm Clock (1146308678, 39,058 · 4.84, one-time "Super Sleeper" $7.99, last update
2025-02); Sleepwave (1565509007, 6,744 · 4.66, free until January 2027 per its listing, then paid); Awake
(6747604910, 1,481 · 4.69, Pro $6.49-$29.99, lifetime $59.99/$79.99); Smart Alarm Clock by Appenvision
(1605131517, 8,914 · 4.02, paywall at SD frame 3, weekly $7.99/$9.99); Apple Clock (1584215688, **20,353 · 2.50**,
updated 2026-10-19 v4.12, so the "unpatched since 2025-12" line in the June doc is no longer true).

### Five walkthroughs, onboarding through paywall

Picked as closest to "pick a routine, set an alarm, hard/trial paywall": Wayk and Erly (routine-framed alarm, hard
paywall, 2026, $50-150K/month), Alarmy (category leader, alarm set inside onboarding, trial paywall), Miracle
Morning (the only "follow a named person's routine" app found, 4.89★), RISE (longest personalised quiz to a hard
paywall, $460K/month on SD). Frame numbers are SD's; text in quotes is on-screen copy where SD or Adapty shows it.

#### 1. Wayk (SD capture April 2026, 102 frames; paywall copy Adapty 2026-09-29)

| # | Screen | Notes |
|---|---|---|
| 1-2 | Splash (white wordmark, then dark starry orb) | |
| 3 | "Become a morning person", sun graphic | Promise first |
| 4 | **ATT system prompt** | Very early: paid UA attribution |
| 5 | Star rating + social proof, CTA **"Build my plan"** | Social proof before any question |
| 6-10 | Morning person? ("Not yet") · age range · gender · what happens in your mornings ("Sleep through alarms") · alarm habit ("Just 5 more minutes") | One question per screen, Continue |
| 11 | Value: energy graph, "groggy zone" | Value screen after every 2-4 questions |
| 12-14 | How many alarms (2-3) · would one alarm wake you (Sometimes) · morning habits | |
| 15 | Value: typical morning vs Wayk morning | |
| 16-18 | How you feel about alarms ("Anxious about sleep") · how you feel after waking · minutes until fully awake | |
| 19 | Value: sleep inertia, "biology, not laziness" | Removes shame |
| 20-22 | When do you get out of bed (8:00) · ideal wake time (5:30) · goal screen with "calculated time benefits" | Personal gain, in time |
| 23 | Tim Ferriss quote | Named-person authority |
| 24-25 | Pick your mission (Make your bed) · why making your bed helps | |
| 26-29 | **Set alarm for 5:20 AM** · days · sound · play alarm during mission? | First alarm built before paying |
| 30-31 | Where did you hear about us · referral code | Attribution |
| 32 | Value: "5.0x" speed gauge | |
| 33-34 | **App Store rating sheet** over a testimonial list | Rating asked before the paywall |
| 35-36 | Notification warm-up (bell, Enable) + system prompt | |
| 37-38 | **Signature pad, "I Commit"** to wake at 5:20 · "commitment locked" card | Commitment device |
| 39-43 | Pick a "wake receipt" style (5 designs) | Shareable artefact |
| 44-46 | 100% checklist · **tomorrow's morning plan timeline** with countdown | "Plan ready" |
| 47 | Sign in with Apple / Google, skip link | |
| 48 | **AlarmKit system prompt** (schedule alarms and timers) | Asked last, right before paywall |
| 49-50 | Mic + camera prompts, paywall already visible behind | |
| 51-53 | Paywall step 1 "Try For $0.00" + product mockup · step 2 mockup with 8-day streak · step 3 bell + "Continue For Free" (reminder) | 3-step trial paywall |
| 54 | Plan picker: yearly vs monthly, benefit timeline, yearly selected | |
| 55 | Apple sheet: yearly, 3-day free trial | |
| 57 | Home: no active alarms, volume check, referral sheet "Go to Referrals" | Referral right after paying |

September version (Adapty): single screen, headline "Get up earlier with an alarm you can't skip or delete",
"4.8 from 20K ratings", "Join 500K early risers", "2,333 other people have subscribed today", "3 days for Free /
then $2.50 / month ($29.99 billed yearly after trial)", "No Payment Due Now", CTA "Start your FREE trial", link
"View All Plans". The listing states up front that a subscription is required to set alarms.

#### 2. Erly (NOT screen-by-screen: no capture exists in any free library; reconstructed from 69 negative reviews and the founder interview)

1. Quiz: reviews describe "a whole questionnaire", "all these questions", "5 mins of setup", "15 minutes setting
   the app up and doing the survey", "20mins" (hand-read, 2026-04 to 2026-11).
2. Alarm + mission set up during onboarding ("you need to set up your alarm or whatever but at the very end you have
   to pay"). Missions include push-ups (camera counts reps), make bed, Bible verse read aloud.
3. "Save your progress": Sign in with Google/Apple (one review: stuck on a loading screen here).
4. Trial paywall, no close button ("where's the X button in the subscription page?!"), offer "We want you to try
   Erly FOR FREE", 3-day trial, then $29.99/yr or $9.99/mo (founder, 2026-07); $39.99/yr cited 2026-06; one review
   "$3".
5. Built on Superwall (paywalls) + Mixpanel + Firebase; growth from paid TikTok/Instagram creators who already film
   "day in the life" videos, first influencer video 7 days after launch, $1K revenue 3 weeks later, $30K month 3,
   $50K month 4 ([founder interview](https://www.youtube.com/watch?v=uvIcGuN2iO8), Starter Story 2026-07-05; Starter
   Story sells an ideas database, the numbers are the founder's own screen share).

#### 3. Alarmy (SD capture May 2026, 138 frames; paywall Adapty 2026-04 and 2026-07)

| # | Screen |
|---|---|
| 1 | Splash |
| 2 | Social proof: trophy, download stats, Next |
| 3 | Comparison: other apps' alarm list vs Alarmy's |
| 4 | Medical journal endorsements + productivity, **"Get started"** |
| 5 | **Set your first alarm time** (4:00 AM), progress 1/4 |
| 6 | Warm-up for alarm + notification permission |
| 7-8 | **AlarmKit prompt**, then notification prompt (right after the time was picked) |
| 9-10 | Choose alarm wallpaper (Trending, Into Space), preview with big time |
| 11-12 | Choose sound (trending list), volume 95% + gentle wake-up toggle |
| 13-14 | Choose wake-up mission (Math, Typing, Shake...) |
| 15 | Mascot, **"All set! 100%"** |
| 16-17 | ATT warm-up (3 benefits) + ATT prompt |
| 18-19 | Paywall: "#1 Ranked alarm app in 97 countries", "It is not charged right now, Free Trial for 7 days", Yearly $69.99 ($5.83/mo, 35% off, 7-day trial) / Monthly $8.99 (no trial) / Lifetime $167.99, "Experience the Life 50 Million Users Are Enjoying", **Start Free Trial**, X top right |
| 20-21 | Apple sheet (yearly, 7-day trial), success |
| 22-23 | "Alarmy Pro" welcome with feature cards |
| 24-25 | Sign in with Apple (cloud sync) |
| 26 | Home: alarm cards with weekday/weekend toggles, next-ring status, bottom nav |

Later: first alarm rings with "Snooze" and "Start Mission"; after the mission a "Good job!" and a morning dashboard
with weather, a daily tarot card and a David Goggins quote; the rating prompt ("How is the app so far? Great / Not
sure", then the App Store sheet) comes **after the first dismissed alarm** (frames 54-55).

#### 4. Miracle Morning Routine (Hal Elrod; SD capture, 126 frames)

| # | Screen |
|---|---|
| 1 | Splash (yellow, sun) |
| 2 | **The book cover** + media logos |
| 3 | Habit-icon arc, "3 million" users, personal-development headline |
| 4 | Testimonials + **4.9 rating**, "Get Started", Login |
| 5 | Rate your current morning routine (slider, 3) |
| 6 | How familiar are you with the Miracle Morning? |
| 7 | Which life areas do you want to improve (grid: emotional wellbeing, financial security...) |
| 8 | How do you want to feel (in control of my life, more confident) |
| 9 | **Paywall: full-screen video, "Redeem my FREE week"** (price-first at frame 9, 7 app screens in) |
| 10-12 | Account: name, email or social, password |
| 13-18 | The method, one step per screen (S.A.V.E.R.S.: Silence, Affirmations, Visualization, Exercise, Reading, Scribing) |
| 19-21 | Morning reminder time (7:00) + why notifications help + system prompt |
| 22 | Calendar access |
| 23-24 | **Hal Elrod affirmation with hold-to-unlock** button (commitment) |
| 25 | Dashboard: streak 0, hero card "Start Day 0", list of the 6 routine steps |

Freemium after that: locked tracks, "Unlock All" paywalls inside Affirmations (54) and Visualization (61), rating
sheet after the first affirmation is saved (43-45). 116 of 150 recent reviews are 5-star; top themes routine/habit
(37 hits) and "life changing" (17); people come from the book.

#### 5. RISE (SD capture, 170 frames)

| # | Screen |
|---|---|
| 1-7 | Splash, 4 value screens (science, benefits), "Craft My Profile", dashboard mockup |
| 8 | How did you hear about us |
| 9-11 | Gender, age, student? (each with a note on why it matters for sleep) |
| 12 | Goal (reduce anxiety...) |
| 13 | Value: "expert on you" data visuals |
| 14-16 | Lifestyle challenges · go-to sleep practices (alcohol...) · energy boosts (caffeine...) |
| 17-18 | Value: prompts at the right moments; "Discover My Patterns" |
| 19-28 | Motion data warm-up + prompt, Apple Health warm-up + prompt, ATT, notification warm-up + prompt |
| 29-37 | **Result: "your sleep need is 8h 30m"** (adjustable), sleep debt explained, 0 h debt |
| 38-45 | **Energy schedule reveal** ("SEE THE FUTURE", "Optimize Your Day", "START TODAY") |
| 46-48 | Value carousel, testimonials with 5 stars, "Try Rise" |
| 49 | **30-day money-back guarantee** modal over the plans |
| 50-51 | Paywall: social-proof badges, 7-day free trial or 1-month plan, trial-reminder toggle, "Redeem 7 Days Free" |
| 52-53 | Apple sheet (1-week trial, annual), success |
| 54-55 | Email sign-up, trial billing timeline |
| 56-64 | Bedtime window, calendar, wake window, "which alarm do you use now?", earliest weekday wake time, smart alarm set |

RISE shows the price only after 43 app screens, but hands over a concrete result first (sleep need, debt, energy
curve). Its reviews are dominated by billing anger (30 keyword hits of 70 negatives: "cancelled and still charged",
"$29.99/mo and a $75 subscription"), not by the length of the quiz.

### Patterns (with counts)

Base: the **16 apps with flow evidence** (14 SD captures + Erly from reviews/founder + SuperAlarm from its Adapty
paywall and reviews). IAP-list patterns use all 20 tabled apps. Each line lists the apps.

**Onboarding shape**

- **Paywall closes the onboarding: 16/16.** Every app with flow evidence shows a price or trial offer before the
  home screen (Smart Alarm Clock at frame 3 is the extreme; RISE and Wayk at frames 49).
- **Personalisation quiz (3+ questions about goals/problems): 10/16** (Wayk 15+, ShutEye 11, Loóna 8, Clucky 8,
  RISE 7, BetterSleep 6, Flow 6, Miracle Morning 4, Erly, SuperAlarm). Profile-only questions (birth year, sex,
  weight): 2/16 (Pillow, SleepWatch). Setup only, no quiz: 4/16 (Alarmy, Sleep Cycle, Wakeout, Smart Alarm Clock).
- **Price first shows within 6 app screens: 1/16** (Smart Alarm Clock, a $5K/month app). Distribution of app screens
  before the price: Miracle Morning 7, Sleep Cycle 10, Alarmy 13, BetterSleep 16, Loóna 17, SleepWatch 17, Pillow 18,
  Wakeout 21, ShutEye 24, Flow 26, Clucky 27, Wayk 42, RISE 43; Erly and SuperAlarm "after the whole quiz" (reviews).
  **Median 18.** The top earners are spread across the range (Alarmy 13, Sleep Cycle 10, BetterSleep 16, RISE 43),
  so screen count alone does not separate winners from losers in this set.
- **Value/"why this works" screens before the paywall: 8/16** (Wayk, RISE, ShutEye, BetterSleep, Loóna, Wakeout,
  Clucky interleave them between questions; Alarmy opens with 3). Science/authority framing: 6/16 (Alarmy medical journals, RISE science,
  ShutEye CBT-I + patent, Wakeout NYT/MedicalNewsToday, Wayk sleep inertia, BetterSleep research fact).
- **"Building your plan" loading screen: 8/16** (Wayk, Alarmy, RISE, ShutEye, BetterSleep, Loóna, Clucky, Flow).
  **A personal result shown before the price ("plan ready")**: 5/16 (Wayk tomorrow timeline + time gained, RISE
  sleep need + energy curve, ShutEye risk report, Loóna greeting by name, Clucky "+240 minutes" + morning plan).
- **First alarm configured inside onboarding, before the paywall: 4/16** (Wayk, Alarmy, Clucky, Erly). All four are
  alarm apps; Flow and Smart Alarm Clock don't, SuperAlarm unknown. RISE sets the alarm after paying.
- **Commitment device: 3/16** (Wayk signature "I Commit", Clucky "hold the egg until it hatches / I promise",
  Miracle Morning hold-to-unlock affirmation).
- **Named-person quote or founder in the flow: 3/16** (Wayk: Tim Ferriss in onboarding, Steve Jobs after the alarm;
  Alarmy: David Goggins on the morning screen; Miracle Morning: Hal Elrod's book and video). Nobody builds the
  product around a named person's schedule (still true; see June doc).

**Social proof**

- **Social proof in onboarding before the paywall: 11/16** (Wayk, Alarmy, RISE, Sleep Cycle, ShutEye, BetterSleep,
  Loóna, Wakeout, Clucky, Miracle Morning, SleepWatch; none in Pillow and Flow; Erly, SuperAlarm, Smart Alarm Clock
  unknown). Types:
  rating badge "4.8" / "4.9" (Wayk, ShutEye, BetterSleep, Miracle Morning, SleepWatch "300,000+ 5-star reviews"),
  user count (Alarmy "50 million", ShutEye, Miracle Morning "3 million", BetterSleep "65 million"), testimonials
  (RISE, Loóna, BetterSleep, Clucky, Wakeout, ShutEye, SleepWatch), media/press logos (BetterSleep, Miracle Morning,
  Wakeout), "#1 in 97 countries" (Alarmy). **On the paywall itself: 3/9 Adapty captures** (Wayk ratings + user count + "2,333 subscribed today",
  Alarmy "#1 in 97 countries" + "50 million users", Loóna testimonial); SD also describes social-proof badges on the
  RISE paywall and one Pillow variant.
- **App Store rating sheet before the paywall: 2/16** (Wayk frame 33, Flow frame 24). Alarmy and Miracle Morning ask
  after a first win (first dismissed alarm, first saved affirmation).

**Permissions**

- **Notification permission before the paywall: 13/16** (Miracle Morning asks after; Erly, SuperAlarm unknown); with a custom warm-up screen first: 9 (Alarmy, RISE, Sleep
  Cycle, Pillow, SleepWatch, Wayk, Flow, Smart Alarm Clock, Loóna in the bedtime context).
- **AlarmKit ("schedule alarms and timers") prompt, 4 SD apps that use it:** right after the user picks a wake time
  in 3 (Alarmy frame 7, Clucky 15, Flow 17); at the very end before the paywall in 1 (Wayk 48).
- **ATT prompt in onboarding: 7/16** (Wayk frame 4, BetterSleep 3, Wakeout 2, Smart Alarm Clock 1, RISE 25,
  Alarmy 17, ShutEye after the paywall). Signals paid-UA attribution.
- **Account / sign-in before the paywall: 7/16** (Wayk, Sleep Cycle, SleepWatch, Wakeout, Clucky, Flow, Erly);
  after it: 5 (Alarmy, RISE email, BetterSleep email, Loóna email with trial reminder, Miracle Morning).
- **"How did you hear about us": 5/16** (Wayk, RISE, Sleep Cycle, Loóna before the paywall; BetterSleep after). Referral code or
  program: 3 (Wayk $10/referral, Flow code, Loóna two gift cards).

**Paywall**

- **Hard paywall (core feature needs a subscription or trial): 5/16** (Wayk, Erly, SuperAlarm, RISE, Wakeout); 6/20
  with 1% Alarm. Freemium/soft with an onboarding paywall: 11/16. The mission-alarm entrants of 2024-26 (SuperAlarm 2024-04,
  Erly 2025-09, Wayk 2026-02, 1% Alarm 2026-03; the first three earn $70-150K/month by estimate) are all hard.
- **Trial length:** 7-day 12/16 (Alarmy, RISE, Sleep Cycle, ShutEye, Loóna, BetterSleep, Pillow, SleepWatch,
  Wakeout, Clucky, Miracle Morning, SuperAlarm); **3-day 3/16** (Wayk, Erly, Flow; plus 1% Alarm). The 3-day apps
  are all alarm apps released 2025-26 (Erly 2025-09, Wayk 2026-02, 1% Alarm 2026-03, Flow 2026-05); the sleep apps
  from 2009-2020 keep 7.
- **Annual plan selected or the only plan on the first paywall: 11/16 verified** (Wayk, Alarmy, SuperAlarm, Sleep
  Cycle, ShutEye, Loóna, Pillow, SleepWatch, BetterSleep and RISE via the Apple sheet, Wakeout); Clucky selects
  lifetime first; Erly, Flow, Miracle Morning, Smart Alarm Clock not verifiable. **Annual shown as a smaller unit:
  6/9 Adapty captures** (per month: Wayk "$2.50/month", Alarmy "$5.83/month", ShutEye "$4.99/month", Pillow "$3.33
  per month", SuperAlarm "$3.33/mo"; per week: Loóna "$1.92/week").
- **Weekly plan:** in 5/20 IAP lists (Wayk $6.99, SuperAlarm $4.49-$4.99, Clucky $3.99, Alarm Clock for Me
  $0.99-$2.99, Alarm Clock HD $1.99); **default on 0/9 captured paywalls**.
- **Lifetime option:** 5/20 (Alarmy $167.99 on the paywall, SuperAlarm $34.99/$69.99, Clucky $9.99, Awake
  $59.99/$79.99, Loud Alarm Clock $7.99 one-time). One SuperAlarm reviewer: "Having a lifetime license option is why
  I payed."
- **Annual price points seen on paywalls:** $29.99 (Wayk, Erly), $39.99 (SuperAlarm, Pillow, SleepWatch, Flow, Sleep
  Cycle variant), $57.99-$59.99 (Sleep Cycle, ShutEye), $69.99 (Alarmy, BetterSleep, RISE), $99.99 (Loóna). Every
  app with an IAP list runs several yearly tiers at once (Wayk 4, Erly 5, SleepWatch 4, Sleep Cycle 8).
- **"No payment due now" / "not charged right now" line: 5/9 Adapty captures** (Wayk, SuperAlarm, ShutEye, Pillow
  "No payment today", Alarmy headline), plus Clucky per SD.
- **Trial timeline with a reminder day ("Today · Day 5 reminder · Day 7"): 7/16** (Sleep Cycle, Pillow, ShutEye,
  Loóna, Wakeout, RISE after purchase, Flow lets the user pick the reminder day). **Trial toggle**: 3 (ShutEye
  "Free Trial is enabled", Loóna "Not sure? Enable free trial", RISE reminder toggle).
- **Multi-step "try it free" paywall (screen 1 "We want you to try X for free" / "Try for $0.00", screen 2 "we'll
  remind you before the trial ends", screen 3 plans): 5/16, all alarm apps released 2024-26** (Wayk, SuperAlarm, Erly per
  one review quote only, Flow, Clucky).
- **Second offer on dismiss / discount: 4/16** (ShutEye 50% off with countdown, BetterSleep "Last chance 30% OFF",
  Loóna "one-time welcome offer SAVE 140 $", RISE 30-day money-back guarantee).
- **CTA wording on captured paywalls:** "Start Free Trial" / "Start your FREE trial" / "Start My FREE Trial" (Alarmy,
  Wayk, ShutEye, Pillow, Sleep Cycle), "Try Now" / "Try 7 days free" / "Redeem 7 Days Free" / "Redeem my FREE week"
  (SuperAlarm, Sleep Cycle, RISE, Miracle Morning), "Continue" (Loóna, BetterSleep, ShutEye variant), "Continue With
  Free Trial" (SleepWatch). **"Free" appears on 9/9 captured paywalls, in the CTA itself on 6** (Alarmy, Wayk, ShutEye, Pillow, Sleep Cycle,
  SleepWatch).

**After the paywall**

- First screen: the alarm list or an empty "add alarm" state for alarm apps (Wayk, Alarmy, Flow, Clucky "See My
  Alarm"), a time picker with Start for Sleep Cycle, a "Day 0" routine checklist for Miracle Morning. RISE and
  ShutEye keep onboarding going after the purchase (permissions, alarm setup).
- Referral ask right after purchase: Wayk ("Go to Referrals"), Loóna (gift cards).

### What users ask for / hate (from the reviews)

150 most recent US reviews per app, date ranges: Wayk 2026-10-22..11-18, Erly 2026-04-28..11-18, SuperAlarm
2026-07-20..11-18, Alarmy 2026-11-10..11-18, RISE 2026-09-30..11-18, Sleep Cycle 2026-09-10..11-18, ShutEye
2026-04-29..11-18, BetterSleep 2026-08-19..11-19, Loóna 2025-12-26..2026-11-17, Pillow 2026-05-23..11-17, SleepTown
2021-07-15..2026-07-16, Wakeout 2024-09-24..2026-11-16, Hatch 2026-09-30..11-18, Alarm Clock for Me
2024-04-08..2026-10-24, Alarm Clock HD 2026-01-23..11-13, Miracle Morning 2023-06-29..2026-09-29, Flow 75 reviews
2026-05-09..11-02, 1% Alarm 15 reviews, SleepWatch 150.

**The windows differ hugely, so never compare "X of 150" across apps.** Days covered by the 150: Alarmy 8 (~19
written reviews/day), Wayk 27 (~5.6/day), Hatch and RISE 49, BetterSleep 92, Erly 204 (~0.7/day). Negatives per
month: Alarmy ~49, Wayk ~20, Erly ~10. Compare apps only by the theme mix *within* their negatives.

**Hate (counts are negatives, 1-2 star, in that app's 150):**

1. **"I had to pay for an alarm", worst when the price appears only after the quiz.** Erly: 41 keyword hits of 69
   negatives; **hand-coded 20 of 69 say they learned the price only after the questions/setup** ("they make you go
   through 5 mins of setup to tell you it costs $30 per year", "just tell us that from the start", "No indicator
   that it's paid until after setup"). SuperAlarm: 41 of 84 keyword hits; 4 of the 22 newest negatives say "tell me
   it cost money first". 1% Alarm: "Got done with the whole process and it costed money". Many writers say they are
   students or 13. Within Wayk's negatives (same hard-paywall model, 27-day window) the late-price complaint is rare:
   1 of 18, while 6 of 18 are general "you have to pay" and 6 of 18 are billing. Wayk states the subscription in its
   listing; whether that is why its negatives skew to billing rather than late price can't be tested with this data.
   Wayk does **not** get fewer negatives per month than Erly (~20 vs ~10); its 111-of-150 five-star feed comes from
   the rating prompt it shows before the paywall.
2. **Charged after the trial / couldn't cancel / still charged after deleting.** RISE 30 keyword hits of 70,
   ShutEye 46 of 107 (broader keyword set), Pillow 31, Rise reviewers name $69.99 and "$75"; Wayk 6 of 18
   hand-coded ("deleted the app, but it's still charged my card"). Users think deleting the app cancels.
3. **Ads in an alarm.** Alarm Clock HD 61 of 113 ("unskippable ads make it almost impossible to set an alarm"),
   Alarm Clock for Me 46 of 124 ("a loud ad ran in the middle of the night"). Both are long-time 100K+ rating apps
   whose recent reviews turned on them.
4. **Taking away something that was free.** Hatch: an update "prevents me from even just setting an alarm without"
   a subscription; BetterSleep 33 "update made it worse" + 42 locked-content hits. Users punish a paywall added to a
   feature they already had harder than one that was there from day one.
5. **Alarm reliability.** Flow 10 of 54, Alarm Clock for Me 10, SuperAlarm 5, Wayk 2 ("sometimes they don't [go off]
   until you light up your screen"), 1% Alarm, SleepTown ("alarm didn't go off and my streak was broken"). One miss
   produces a 1-star.
6. **Can't delete the app / alarm keeps ringing after deletion.** Wayk 2 of 18 ("It won't stop ringing and I can't
   delete the app"), Erly 2, Flow 2, RISE 6 keyword hits. Likely AlarmKit alarms outliving the app or users not
   finding how to stop them.
7. **Mission detection broken.** Erly push-up counter ("did around 50 push-ups when I was supposed to 10"), Flow math
   instead of dock scan, SuperAlarm QR/object recognition.

**Ask for / love (5-star):**

1. **"It actually got me out of bed."** Alarmy 36 hits of 114 five-star, Wayk 36 of 111, SuperAlarm 13, Erly 8.
   Heavy sleepers and "I used to set five alarms" are the recurring identity.
2. **Routine and identity change.** Miracle Morning: routine/habit 37 of 116, "life changing" 17; people arrive
   from the book and stay for the daily checklist and reminder. SleepTown: bedtime consistency 18 of 100.
3. **Fun / game.** SleepTown (building a town, 44 of 100), Alarmy missions, Wayk dance mission, Clucky mascot.
4. **Personal alarm sound.** Erly 5-star review asking for Apple Music songs; Alarmy praised for "played my
   favorite music".
5. **Lifetime / one-time purchase** as the reason to pay (SuperAlarm reviewer above; Loud Alarm Clock, 4.84★ from
   39K ratings, sells one $7.99 unlock).

### What this means for Sleep Like CEO 1.1 (evidence only; the decisions file weighs it with the other helpers)

- **A quiz that ends in a hard paywall is the norm for alarm apps released 2024-26** (Wayk, Erly, SuperAlarm, 1% Alarm), and it earns
  ($70-150K/month estimates; Erly's founder ~$50K/month). Its cost is visible: Erly's biggest 1-star theme is "you
  only told me the price after the quiz". Defences seen on competitor paywalls: "No payment due now" (5/9 captures) and a trial-reminder
  step or timeline (7/16). Stating the subscription in the listing (Wayk) is plausible but untested by this data.
  A rating prompt before the paywall (Wayk, Flow) inflates the review feed; it does not reduce complaints.
- **Copy the order of the alarm apps that set the alarm before the paywall** (Wayk, Alarmy, Clucky, Erly): wake goal
  and current wake time early, show the gain ("+X minutes", Wayk/Clucky), pick the person/routine, set the alarm
  with the AlarmKit prompt right after the time is picked (3 of 4 AlarmKit apps), then "your plan for tomorrow",
  then the paywall.
- **Price frame**: annual default shown per month; 3-day trial matches the 2025-26 alarm apps; 7-day is what the
  older sleep apps use. $29.99/yr is where Wayk and Erly sit (both price-testing $19.99-$59.99).
- **Price within ~6 screens: 1 of 16 apps does it; median 18 app screens before the price.** This set shows what
  competitors do, not where users drop off, so it neither confirms nor refutes the brief's target (which came from
  drop-off data, the Toll case). It does show the alarm apps putting the price right after a personal result and
  the first alarm.
- **Named people already appear as flavour** (Tim Ferriss, Steve Jobs, Goggins quotes; Hal Elrod's whole app at
  4.89★ but only ~$10K/month). Nobody builds the alarm around a real person's schedule; that remains our wedge.

### Coverage

| Source | Queries / pages | Found | Blocked / limits |
|---|---|---|---|
| iTunes Search API | 12 name searches; `alarm clock`, `wake up alarm` (US), `budík`, `alarm clock` (CZ), `wecker`, `alarm clock` (DE); Flow, Clucky, Miracle Morning | All 12 required apps + 10 more; app IDs | none |
| iTunes Lookup API | 23 IDs x US/CZ/DE, then 2 more | ratings, versions, descriptions (subscription terms) | none |
| Apple top-grossing RSS | US/CZ/DE x Utilities, H&F, Lifestyle (9 feeds) | Alarmy only alarm app in all three | feed caps at 100 entries; new RSS (rss.applemarketingtools.com) has no grossing chart |
| App Store web pages | 23 app pages | IAP lists for 22 (SleepTown has none) | one 429, retried after 20 s, fine; IAP list = max 10 products incl. old tiers |
| Customer reviews RSS | 19 apps x pages 1-3 | 2,790 reviews (Flow 75, 1% Alarm 15), 19 apps theme-coded | none |
| ScreensDesign | sitemaps; 14 full app pages | full frame lists + chapters for Wayk, Alarmy, RISE, Sleep Cycle, ShutEye, Loóna, BetterSleep, Pillow, Wakeout, Flow, Clucky, Smart Alarm Clock, Miracle Morning, SleepWatch | frames 9+ blurred (paid "Pro", price not shown on page, not bought); **Erly, SuperAlarm, SleepTown, Hatch, Alarm Clock HD/for Me not in its library** |
| Adapty Paywall Library | sitemap (11,423 URLs); 12 app pages | 27 unblurred paywall screenshots: Wayk, Alarmy, SuperAlarm, Sleep Cycle, ShutEye, BetterSleep, Loóna, Pillow, SleepWatch, Alarm Clock HD, Smart Alarm Clock, Wakeout | **no page for Erly, RISE, Hatch, SleepTown, Flow, Clucky** |
| App Sprint free checker | Alarmy, Erly, SuperAlarm, Wayk, Hatch, Alarm Clock for Me, Alarm Clock HD, Loud Alarm Clock, Sleepwave, 1% Alarm, SleepTown (11) | estimates where the app ranks in a chart | unranked apps show "<$5K" (Erly <$5K vs founder ~$50K) |
| YouTube (yt-dlp search + captions) | "Erly wake up early app", "Erly app review alarm", "SuperAlarm app review", "Wayk alarm app review", "Alarmy paywall onboarding", "SleepTown app review", "Hatch sleep app subscription", "erly alarm push ups app", "erly app onboarding", "push up alarm app erly" | Erly founder interview (Starter Story); App Masters on BetterSleep onboarding and a 2-paywall test (agency, promo) | no walkthrough video of Erly or SuperAlarm onboarding; youtube watch script got no captions (fixed by pulling `en-orig` auto-captions); one 429 on captions |
| paywallscreens.com | home page | none of these apps listed | text only in images |
| Mobbin, Page Flows | not tried | | both need an account; ScreensDesign + Adapty covered the same flows |
| Chrome (Claude in Chrome) | not needed | | |

Paid options that would add real data (not bought): ScreensDesign Pro (unblurred frames 9+, price on its pricing
page, not checked); Mobbin Pro; Sensor Tower / AppMagic for estimates of unranked apps like Erly.

Raw working files (not committed): ScreensDesign HTML, Adapty screenshots, review JSON in the session scratchpad.

---

# Appendix B: Teardown: habit, morning, motivation and quiz-onboarding apps (for Sleep Like CEO 1.1)


Read 2026-11-20 and 2026-11-21 by the growth agent (helper 1 of 3). Goal: copy what demonstrably works for a
quiz onboarding that ends in a hard paywall. Nothing here is a recommendation yet; the merge agent decides.

### How to read this file

- **37 apps.** Habit and routine (9 named in the brief plus Miracle Morning), "self-improvement / discipline"
  hard-paywall apps (Life Reset, DAWG, Lock In, RiseGuide), motivation apps (Motivation, I am, Peptalk), the
  **wake-up alarm apps closest to us** (Erly, Wayk, Alarmy, Unbed, RISE), and quiz-onboarding top grossers in
  Health & Fitness and Lifestyle.
- **Charts (Apple's own RSS, US top grossing, read 2026-11-20):**
  [Health & Fitness](https://itunes.apple.com/us/rss/topgrossingapplications/limit=50/genre=6013/json) and
  [Lifestyle](https://itunes.apple.com/us/rss/topgrossingapplications/limit=50/genre=6012/json).
  - Health & Fitness top 50 with a quiz onboarding in the table: Flo #3, Calm #6, Cal AI #11, Finch #14,
    Motivation #26, I am #28, BetterMe #30 (plus Noom, Simple, Yazio, RISE, Headway).
  - The rest of the Health & Fitness top 5, checked on SD (2026-11-21) but not put in the table (not our niche):
    **MyFitnessPal #1** (name, goal, barriers, habits, body data -> account -> "Plan ready" -> trial paywall, $11M/mo
    SD), **LADDER #2** ("Find your team" quiz -> coach pick -> free trial offer, $6M/mo SD), **Strava #4** (short
    profile quiz -> paywall), Peloton #5 (account -> paywall -> quiz after). **All four end onboarding on a trial
    paywall, and SD labels all four soft.** Hatch, Google Health and Hume (hardware companions) not checked.
    [MyFitnessPal](https://screensdesign.com/apps/myfitnesspal-calorie-counter/),
    [LADDER](https://screensdesign.com/apps/ladder-strength-training-plans/),
    [Strava](https://screensdesign.com/apps/strava-run-bike-hike/),
    [Peloton](https://screensdesign.com/apps/peloton-fitness-workouts/).
  - **Lifestyle (our category) top 10 is dating apps and camera hardware**: Tinder, Hinge, Wyze, Bumble, Raya,
    Feeld, Nanit, PURE, Arlo, Tapo. None is a quiz-to-paywall app. The quiz-onboarding Lifestyle grossers sit lower:
    CHANI #14, Astra #21, Co-Star #28, **Alarmy #29 (the only alarm app)**, Woofz #36, Nebula #38. Those six are in
    the table.
- **Sources per column.**
  - Ratings: iTunes lookup, US, 2026-11-20 (`https://itunes.apple.com/lookup?id=<id>&country=us`).
  - Flow: ScreensDesign ("SD"). Each app has a free page at `screensdesign.com/apps/<slug>/` with the chapter list of
    a recorded run and a one-line description of every screen, plus a free `screensdesign.com/showcase/<slug>` page
    with onboarding step count, paywall label and two revenue figures. **The screen descriptions are SD's AI
    paraphrase of each frame, not the app's real copy.** Verbatim copy only where marked "(frame)" (YouTube frame or
    App Store screenshot that I looked at).
  - Price ladder: the "In-App Purchases" list on `apps.apple.com/us/app/id<id>` (top 10 entries only, and it mixes
    win-back and discount SKUs). **It is not the paywall.** Plans actually shown on the paywall come from SD
    screen descriptions, videos or reviews; "not observed" means I could not see them.
  - Reviews: Apple's RSS, most recent, pages 1-3 (≤150 reviews per app). Themes are regex-coded, then hand-checked
    (method and error at the end of this file). Percent = share of that app's 1-2 star reviews in the sample; the
    sample's date span differs per app (Alarmy 8 days, Habitica 21 months), so compare shares, not counts.
- **Revenue and download estimates are modelled, not facts**, and none of these tools has been tested against
  real numbers for small apps (`docs/growth/findings.md` #15). Given as a range by source:
  "SD now" (SD header, current), "SD old" (SD showcase "App info" block, an older snapshot), "AS" (App Sprint free
  page, read 2026-11-21), and founder or Appfigures numbers quoted in a video. Sensor Tower stopped free estimates
  (~2026-10-20), so it is not used.

**Paywall type, my definition (SD's own labels contradict their descriptions, e.g. Peptalk is labelled "soft" but
described as hard):**

- **Hard (trial)**: you cannot use the app without starting a free trial or paying; the trial is the only way in.
- **Hard (no trial)**: you cannot use the app without paying now.
- **Soft**: the paywall can be closed and the core app works.
- **Freemium**: no paywall in onboarding; paid features sold inside.

Hard is **confirmed** when a second source agrees with SD: 1-2 star reviews saying "can't use it without paying"
(Erly 41%, Lock In 34%, DAWG 27%, Life Reset 22%, Wayk "couldn't say no" + "no free option") or a video showing no
way past (RISE, App Breakdown #54). **SD only** = SD's description alone (BetterMe, Impulse, Peptalk, Astra,
Lasta, RiseGuide). The pattern counts keep the two apart.

### Per-app table

Columns as agreed with the other helpers. "Screens to paywall" = position of the first price screen in SD's
screen list for that app's recorded run (auto-counted, ±2; hand-checked for the walkthrough apps). "Q" = how many
of those screens are questions.

| App | App ID | Ratings (count, avg) | Onboarding: screens to paywall, questions in order, social proof, price screen # | Paywall type | Plans + prices (USD) + trial | Paywall copy + layout | First screen after onboarding + first 3 buttons | Revenue / downloads per month (source) | Top 1-star themes (% of 1-2★, span) | Top 5-star themes (count of 5★) | Sources |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **Erly: Wake Up Early** (Glacier Labs, 2025-09) | 6751428380 | 16,214, 4.78 | Not on SD. Reviews: a "whole questionnaire" (several say ~10 min) before the price, then "sign up for premium at the very end". Price screen # not observed. | **Hard (trial), confirmed**. 1★: "can't use the app at all without paying"; a 5★ asks "where's the X button in the subscription page?" | **(frame) Monthly $9.99/mo vs Yearly $29.99/yr, badge "3-Days FREE" on yearly, yearly pre-selected**; small print "3 days free, then $29.99 per year ($2.49/mo)". Ladder $6.99-$39.99 (all SKUs named "Unlimited"). | **(frame, Superwall editor) Screen 1: "We want you to try Erly for free.", phone mockup of a push-up mission, "No Payment Due Now", button "Try for $0.00". Screen 2: two plan cards, "No Payment Due Now", "Start My 3-Day Free Trial".** No close button (review). | Not observed (app demo shows New Alarm -> "Choose a Mission" -> push-ups -> "Alarm Turned Off!"). | **(frame, App Store Connect) Sales $61.2K** in one period ending ~May 2026; first-time downloads 225K (Jan-Apr 2026). Founder: $50K/mo after 4 months. AS: <$5K, 6K dl (badly wrong vs ASC). | Pay-to-use / paywall 41%, price 12%, long quiz then paywall 9% (69 of 150, 2026-04..11) | Waking up / mornings 26, design 4 | [lookup](https://itunes.apple.com/lookup?id=6751428380&country=us), [store](https://apps.apple.com/us/app/id6751428380), [reviews](https://itunes.apple.com/us/rss/customerreviews/page=1/id=6751428380/sortby=mostrecent/json), [Starter Story 1:50-2:10, 13:59](https://www.youtube.com/watch?v=uvIcGuN2iO8), [AS](https://appsprint.app/apps/6751428380) |
| **Wayk: Alarm Clock to Wake Up** (Dialed Labs, 2026-02) | 6758021281 | 21,447, 4.72 | 49 screens, ~24 Q: morning person? → age → gender → morning habits → snooze habit → number of alarms → one alarm enough? → feelings about alarm → mood on waking → minutes to feel awake → get-up time → ideal wake time → mission pick → alarm time, days, sound → heard about us → referral. Social proof at screen 5 (stars + "Build my plan"), rating prompt 33. Price first at ~50. | **Hard (trial), confirmed** (2★: "it wanted me to do a free trial and I couldn't say no"; "No free option") | Ladder $6.99/wk, $9.99/mo, $19.99-$59.99/yr. Paywall: **yearly with 3-day trial** vs monthly; reviews quote $30/yr. | "Try For $0.00" over a phone mockup with streak; reminder screen "Continue For Free"; plan picker with benefit timeline. Camera and mic permission asked on top of the paywall. | Home with empty alarm state + referral sheet "Go to Referrals"; then Add Alarm → Normal / Mission alarm. | SD now $150K / 150K inst; AS $100K / 200K dl; Appfigures peak **$194K** (Cyann video). | Unwanted charge 22%, paywall 17%, scam 17% (18 of 150, 2026-10..11) | Waking up 59, design 5 | [SD](https://screensdesign.com/apps/wayk-alarm-clock-to-wake-up/), [store](https://apps.apple.com/us/app/id6758021281), [reviews](https://itunes.apple.com/us/rss/customerreviews/page=1/id=6758021281/sortby=mostrecent/json), [Cyann](https://www.youtube.com/watch?v=9BaLLqrJ3ig), [AS](https://appsprint.app/apps/6758021281) |
| **Alarmy** (Delight Room) | 1163786766 | 252,359, 4.76 | 18 screens, 1 Q. Value props (social proof at 2, "no snoozing", medical journals) → set first alarm time → notification warm-up + alarm permission → wallpaper → sound → wake-up mission → "Building your plan" → ATT → paywall. | Soft (trial) | Ladder $4.99-$8.99/mo, $59.99-$69.99/yr. Paywall: **yearly (7-day trial, default)**, monthly, lifetime. | Social proof + red "Start Free Trial". | Sign in with Apple ("cloud sync"), then alarm list. | SD now $660K / 550K; SD old $400K / 350K; AS $600K / 500K | Bugs 38%, scam 23%, ads 15% (13 of 150, 8 days) | Waking up 80 | [SD](https://screensdesign.com/apps/alarmy-loud-alarm-clocksleep/), [showcase](https://screensdesign.com/showcase/alarmy-loud-alarm-clocksleep), [store](https://apps.apple.com/us/app/id1163786766) |
| **RISE: Sleep Tracker** | 1453884781 | 74,846, 4.73 | ~49 screens, 7 Q blocks: heard about us → gender & age → student → goals → lifestyle → sleep practices → energy boosts. Warm-ups for motion, health, ATT, notifications (25-26), "Building your plan", sleep-need result, sleep debt, energy schedule reveal, testimonials, paywall. | **Hard (trial), confirmed** (SD + App Breakdown video: no skip, closing the app returns to the paywall) | Paywall: **single offer, 7-day trial → $69.99/yr** (SD), with a 1-month option and a trial-reminder toggle. Ladder $9.99-$69.99. | "Redeem 7 Days Free"; Apple, Editors' Choice, Sleep Foundation badges; billing timeline after purchase. | Sign up (email), trial timeline, then ideal bedtime window. | SD now $460K / 150K; SD old $650K / 200K | **Unwanted charge after trial 39%**, scam 21%, quiz too long 11% (70 of 150, 7 weeks) | Easy 8, personalised 7 | [SD](https://screensdesign.com/apps/rise-sleep-tracker/), [showcase](https://screensdesign.com/showcase/rise-sleep-tracker), [App Breakdown #54](https://www.youtube.com/watch?v=hC3P_L5vbfg) |
| **Unbed** (NFC block + app, 2026-07) | 6739950076 | 851, 4.72 | Not on SD. | Freemium → subscription added after people bought the hardware (reviews). | $8.99/mo, $39.99/yr | Not observed | Not observed | AS $20K, <5K dl | Bugs 27%, alarm failed 23%; "forced account + subscription after I bought the block" (30 of 129) | Waking up 71, personalised 22 | [store](https://apps.apple.com/us/app/id6739950076), [AS](https://appsprint.app/apps/6739950076) |
| **Fabulous** | 1203637303 | 89,609, 4.42 | 43 screens, 24 Q. ATT (2) → **sign-up first** (3-6) → sleep, sleep quality, morning time, energy, fitness, worst habit, one change, past/future, support system, distractibility, why → interests → growth plan summary → 9 "habit check" questions → name, age, gender, **wake-up time** → "tap and hold" contract → letter → paywall. Press logos at 3. | Soft (trial) (SD) | Toggle "Try free for 7 days"; Apple sheet shows a **quarterly** plan; price broken into weekly. Ladder $16.99-$59.99. | Trial toggle on, routine picker behind. | Letter "from your future self", then notification ask "Yes, I want to succeed". | SD now $39K / 20K; SD old $50K / 55K | **Scam 46%, unwanted charge 43%** (106 of 150, 5 weeks) | Habits 8 | [SD](https://screensdesign.com/apps/fabulous-daily-habit-tracker/), [showcase](https://screensdesign.com/showcase/fabulous-daily-habit-tracker), [reviews](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1203637303/sortby=mostrecent/json) |
| **Me+ Lifestyle Routine** | 1596403446 | 249,005, 4.80 | 36 screens, 18 Q. Notification ask at **screen 2** → awards → feature slides → testimonial 4.9★ → sleep, time to get out of bed, energy, satisfaction → science slide → goal → before/after → distraction, procrastination, support, motivation → happiness chart → 4 yes/no "do you relate" → loaders with testimonials → summary → 3 "Sure! Let's go!" → confetti → signed contract → paywall. | Soft (trial) + exit offer | **7-day trial**, monthly / quarterly / annual, annual selected; on exit **50% off, $29.99/yr with 7-day trial**, countdown. Ladder $7.99-$69.99. | "Start 7-day Free Trial" on confetti; plan cards; retention modal "keep your free trial". | "You're all set" → habit picker → chapter-style first habit (drink water). | SD now $150K / 50K; SD old $300K / 200K; AS $100K / 30K | Paywall 20%, charge 12%, price 12% (25 of 150) | Habits 12, motivation 8 | [SD](https://screensdesign.com/apps/me-lifestyle-routine/), [showcase](https://screensdesign.com/showcase/me-lifestyle-routine), [AS](https://appsprint.app/apps/1596403446) |
| **Routinery** | 1450486923 | 18,230, 4.71 | 20 screens, short quiz → profile → **morning time setup** → "Building plan" → notifications → before/after → terms → ATT → paywall. | Soft (trial) | Annual with **7-day trial** vs monthly, timeline; ladder $0.99/wk-$49.99 family. | "Redeem 7 Days Free" + trial timeline. | Feature slides (unlimited routines, icons, widgets). | SD $25K, <5K inst; AS $30K, <5K | Bugs 22%, free features removed 13% (23 of 150) | Habits 52, mornings 26 | [SD](https://screensdesign.com/apps/routine-planner-habit-tracker/), [AS](https://appsprint.app/apps/1450486923) |
| **Structured** | 1499198946 | 169,190, 4.79 | 16 screens, no quiz: **wake-up time → bedtime** → first task, time, duration, color → plan summary → notifications → paywall. | Soft (trial) | Free vs Pro table, **3 days free then $14.99/yr** (SD), also monthly and lifetime. Ladder $2.99-$99.99. | Comparison table, testimonials, "App of the Day" badge. | Timeline of today. | SD now $300K / 350K; SD old $250K / 250K | Paywall 19%, AI 13% (31 of 150) | Personalised 28, easy 17 | [SD](https://screensdesign.com/apps/structured-daily-planner/), [showcase](https://screensdesign.com/showcase/structured-daily-planner) |
| **Finch** | 1528595748 | 777,775, 4.95 | 33 screens, 15 Q. Egg → sign-up → hatch, name pet → notifications (14) → age, gender, experience, **sleep, morning routine**, activity, stress, support, happiness, mental health, support areas, eating, activity obstacles → "Building plan" → starter plan → endorsement → paywall. | Soft (trial) | **7-day trial, 50% off, $34.99/yr** (SD). Ladder $5.99-$69.99. | Reminder message, Editors' Choice, "See my FREE offer". | "How did you hear about us", social features, contacts. | SD now $1M / 250K | Charge 22%, ads 22% (only 9 of 150) | Cute 42, habits 23 | [SD](https://screensdesign.com/apps/finch-self-care-pet/) |
| **Habitica** | 994882113 | 3,725, 4.33 | No paywall in onboarding (sign-up, avatar, goal pick). | Freemium (gems + sub) | $4.99/mo, $14.99/3 mo, $47.99/yr | Subscription page in settings | Task list | SD now $15K / 40K; SD old $30K / 50K | Bugs 29% (24 of 150, 21 months) | Habits 46, fun 21 | [SD](https://screensdesign.com/apps/habitica-gamified-taskmanager/) |
| **Atoms** (Atomic Habits) | 6474421906 | 10,819, 4.83 | ~20 screens, no quiz: principles → guided habit builder ("I will ___ so that I can become ___") → schedule → notifications → paywall. | Freemium + **28-day trial** | Monthly $4.99, annual $39.99 "Save 42%" (SD + ladder) | Free vs Pro table. | Habit card home. | SD now <$5K; SD old $25K / 20K | **Price 26%**, bugs 20% (50 of 150, 2 years) | Habits 37 | [SD](https://screensdesign.com/apps/atoms-from-atomic-habits/), [showcase](https://screensdesign.com/showcase/atoms-from-atomic-habits) |
| **(Not Boring) Habits** | 1593891243 | 6,396, 4.78 | 16 screens, narrative not quiz: hook → science → name habit → routine → notifications → paywall. | Soft (no trial) | **$14.99/yr Plus**; "Super" 50% off yearly; ladder to $59.99 lifetime. | Feature list, coin graphic, "See Plan Details" link to website. | Habit home. | SD <$5K | Paywall 17% (23 of 150, 3 years) | Habits 48, design 28 | [SD](https://screensdesign.com/apps/not-boring-habits/) |
| **Opal** | 1497465230 | 91,866, 4.72 | 28 screens, 5 Q: screen time, habit change, age, occupation → "Building plan" → **"bad news" report (years lost to phone)** → good news → rating prompt → Screen Time permission → goals → commitment → paywall. | Soft (trial) | **7-day trial on yearly**, "Try for $0.00". Ladder $4.99/wk-$99.99/yr. | Before/after chart, "1,500+ reviews", press logos. | Gem unlock, streak intro, then account. | SD now $640K / 200K; SD old $400K | Bugs 45%, price 12% (75 of 150) | Habits 4 | [SD](https://screensdesign.com/apps/opal-screen-time-control/), [showcase](https://screensdesign.com/showcase/opal-screen-time-control) |
| **Miracle Morning** (Hal Elrod) | 1581511740 | 5,208, 4.89 | **9 screens, 4 Q**: rate your mornings → know Miracle Morning? → areas to improve → desired feelings → "Redeem my FREE week". | Soft (trial) | Ladder $12.99-$16.99/mo, $59.99-$99.99/yr, Black Friday $35.99. Plan on paywall not observed. | "Redeem my FREE week". | Welcome video, then account creation. | SD now $10.1K; SD old $30K | Bugs 28%, charge 17% (18 of 150, 3 years) | **Mornings 60**, habits 36, life-changing 30 | [SD](https://screensdesign.com/apps/miracle-morning-routine/) |
| **Life Reset: 66 Day Habit** (Savvy Tech; SD lists "Ka Wai Tong", same app: IAP names still say "Rise: Life reset in 66 days", same release date 2024-04-11) | 6478942469 | 13,264, 4.71 | ~102 screens to the price. Notification ask (2) → sign-up with "1M+ installs" (3-9) → name → gender, life now, reason, character, age → main character, drive, dark habits → endgame → hours wasted → **"time ROI" calculator** → science → 4 user stories → referral → rating prompt (37) → "Get my program" → ~25 habit-setup screens incl. **wake-up time** → RPG level → hard mode, penalties → week plan → 5 yes/no vows → fingerprint "lock in" → countdown paywall. | **Hard (no trial), confirmed** (SD + 22% of 1-2★) | Countdown "limited offer" → monthly vs yearly with savings badge → exit "One Time Offer" with timer. Ladder $12.99-$59.99. | "Start My Program", "Kickstart My Journey", testimonial carousel, countdown box. | Not observed (recording ends at the offer). | SD now $250K / 65K; AS $200K / 70K | Paywall 22%, scam 19%, bugs 17% (63 of 150) | Life-changing 15, habits 14 | [SD](https://screensdesign.com/apps/rise-life-reset-in-66-days/), [showcase](https://screensdesign.com/showcase/rise-life-reset-in-66-days), [AS](https://appsprint.app/apps/6478942469) |
| **DAWG** | 6742336314 | 7,229, 4.75 | 46 screens, 11 Q: age → exercise → screen time → **"wasted time" reinforcement** → life excitement → anxiety → social → learning → reason → pride → long-term dream → potential → science → theme pick → social proof + rating (31) → notifications (34) → "Calculating ratings" → current status → **future self projection** → community ticker → paywall. | **Hard (no trial), confirmed** (SD; 2★ "no free version, no trial, $20 a month or $60 a year just to try it") | Monthly **$19.99**, yearly **$59.99 "SAVE 75%"**, yearly selected; on close "one time offer 60%" (review), ladder has "Annual - Special $34.99". | Feature list, yearly selected, Continue. | Not observed. | SD now $250K / 50K; SD old $50K / 25K; AS $200K / 40K | Paywall 27%, price 20%, scam 15% (60 of 150) | Habits 26, life-changing 12 | [SD](https://screensdesign.com/apps/dawg-discipline-motivation/), [showcase](https://screensdesign.com/showcase/dawg-discipline-motivation), [AS](https://appsprint.app/apps/6742336314) |
| **Lock In - Reset Your Life** | 6746586837 | 27,778, 4.75 | 39 screens, 13 Q: area of attention → life satisfaction → reason → setback slide → pride → motivation → addictions → time wasted → **cost of distraction** → long-term goal → ATT → routine → distraction → tracking → commitment → notifications → name → expert plan → rating + testimonials → procrastination symptoms → "Analyzing" → "negative feedback" → current vs potential → pain points → goal → commitment → paywall. | **Hard (trial), confirmed** (34% of 1-2★: "u get NOTHING for free without a trial") | Annual vs monthly, **60% off sale**, annual selected. Ladder $17.99-$34.99/yr, $59.99 lifetime. | "Start my journey today". | Product mockups, reviews carousel. | SD now $20K / 45K; AS $20K / 10K | **Paywall 34%, quiz too long 16%** (56 of 150) | Life-changing 5 | [SD](https://screensdesign.com/apps/lock-in-reset-your-life/), [AS](https://appsprint.app/apps/6746586837) |
| **RiseGuide** (experts and celebrities) | 6737224695 | 20,184, 4.60 | 35 screens, 20 Q: main focus → heard about us → testimonial → goals → thinking style → distraction, procrastination, conversation, train of thought, names → "200K" laurel → 6 agree/disagree statements → Harvard reference → tried training? → barriers → **pick inspirational figures (portrait grid)** → readiness → profile summary → goal → daily minutes → loader with testimonial → 4-week projection → "Tap to commit" fingerprint → paywall. | **Hard (trial), SD only** | **Yearly selected, "SAVE 85%", price per week**, compared with a Starbucks coffee; Apple sheet shows **3-day trial**. Ladder $9.99/wk, $29.99/mo, $69.99-$79.99/yr. | Plan comparison, "start free trial". | **Account creation after paying** (name, email, password), then "Let's get started", Jim Kwik testimonial, first 9-min lesson. | SD now $250K / 90K; SD old $200K / 50K | Charge 37%, scam 26%, AI content 26% (19 of 150) | Easy 11, personalised 8 | [SD](https://screensdesign.com/apps/riseguide-top-expert-insights/), [showcase](https://screensdesign.com/showcase/riseguide-top-expert-insights) |
| **Motivation - Daily quotes** (Monkey Taps) | 876080126 | 1,080,794, 4.82 | ~21 screens to the first trial offer, 12 Q: heard about us → age → name → gender → relationship → religion → zodiac → motivation source → consistency → unmotivated actions → push → habits → streak intro → notification schedule (18) → icon → theme → ~13 more Q → goals → topics → trial paywall. | Soft (trial) | **3-day trial → yearly**, timeline, reminder toggle on. Ladder $3.99-$47.99. Bundle offer for all Monkey Taps apps. | Timeline "when you'll be charged". | Widget prompt, "Premium trial started". | SD now $540K / 150K; SD old $250K / 100K | Charge 27%, scam 23% (30 of 150) | Motivation 31 | [SD](https://screensdesign.com/apps/motivation-daily-quotes/), [showcase](https://screensdesign.com/showcase/motivation-daily-quotes) |
| **I am - Daily Affirmations** (Monkey Taps) | 874656917 | 739,855, 4.83 | 29 screens, 12 Q: ATT (1) → welcome with social proof → heard about us → name → age → gender → zodiac → religion → relationship → familiarity → benefits → time goal → notification schedule (15) → icon → theme → bundle promo → mood → reason → areas → practices → topics → goals → paywall. | Soft (trial) | **3-day trial → yearly, shown as a monthly price**; reminder toggle. Ladder $9.99-$89.99 lifetime. | Timeline + "Remind me" bell modal after start. | Lock screen and home widget install. | SD now $730K / 150K; SD old $300K | Charge 25%, scam 14% (36 of 150) | Life-changing 11, personalised 11 | [SD](https://screensdesign.com/apps/i-am-daily-affirmations/), [showcase](https://screensdesign.com/showcase/i-am-daily-affirmations) |
| **Peptalk** | 976885594 | 44,854, 4.88 | ~19 screens: goals → blockers → interests → "Building plan" → **inspirations (pick people)** → reminder time → notifications → loader → mandatory email sign-up → paywall. | **Hard (trial), SD only** (SD description; SD label says soft) | **Yearly "Most Popular" with 3-day trial**, monthly. Ladder $7.99-$12.99/mo, $47.99-$59.99/yr, **$299.99 lifetime** ("Investment for Elites"). | Bullet list of benefits. | Audio content home. | SD now $150K / 13K; SD old $250K / 45K | Paywall 15%, charge 12%, ads 10% (59 of 150, 19 months) | Motivation 32, **worth paying 11** | [SD](https://screensdesign.com/apps/peptalk-daily-self-motivation/), [showcase](https://screensdesign.com/showcase/peptalk-daily-self-motivation) |
| **BetterMe Well-Being Coach** | 1264546236 | 714,940, 4.67 | 40 screens, 23 Q: **account first** → sex → birth date → social proof → goal → weight history → features → notifications (11) → programs → activity → focus → body type → target body → daily routine → energy → activity → **sleep** → diet → exclusions → bad habits → water → doubts → height → weight → target → name → synthesis → pace → secondary goals → event → projection chart → "Building plan" → ATT → plan ready → paywall. | **Hard (trial), SD only** | Two plan cards, **7-day trial** selected, trial timeline. Then **one-time upsells** ("Flat Belly", "Sugar-Free" challenges, 50% off). Ladder $6.99-$41.99. | Timeline to calm trial anxiety. | Upsell chain ("Add to My Plan" x3). | SD $1M / 250K | AI/generic 20%, charge 13% (15 of 150) | Personalised 21, easy 18 | [SD](https://screensdesign.com/apps/betterme-health-coaching/), [showcase](https://screensdesign.com/showcase/betterme-health-coaching) |
| **Noom** | 634598719 | 874,491, 4.70 | **106 screens, 53 Q** (longest). Account first, ~10-question behavioural quiz, repeated "weight-loss date" predictions that move with answers. | Soft (trial) (SD) | **7-day trial for a 2-month plan**, 15-min "reservation" countdown, weekly price breakdown, reminder checkbox. Ladder $44.99-$199.99. | Personal chart + countdown. | "Upgrading to your new program", notifications. | SD now $500K / 35K; SD old $900K / 45K | Scam 13%, bugs 12% (77 of 150) | Habits 12 | [SD](https://screensdesign.com/apps/noom-weight-loss-food-tracker/), [showcase](https://screensdesign.com/showcase/noom-weight-loss-food-tracker) |
| **Simple** | 1467720176 | 412,265, 4.69 | 55 screens, 21 Q, three "analyzing / creating program" loaders, three weight predictions. Sign-up at 5. | Soft (no trial) (SD) | **50% discount, price per week**, monthly vs 3-month welcome offer, testimonials on the paywall. Ladder $14.99-$69.99. | Testimonials + per-week price. | Apple Health permission, AI coach persona pick. | SD now $250K / 100K; SD old $200K / 85K | Scam 19% (16 of 150) | Easy 31 | [SD](https://screensdesign.com/apps/simple-weight-loss-coach/) |
| **Calm** | 571800810 | 1,995,572, 4.77 | **7 screens**: notifications → ATT → goal → account → loader → paywall. | Soft (trial) | **7-day trial**, individual vs family yearly; Apple sheet **$59.99/yr** (SD). Ladder $14.99-$16.99/mo, $69.99-$79.99/yr. | Benefit list, "Try Free and Subscribe"; App Store discount offer as second try. | Home with promo banner. | SD now $2.8M / 100K | Charge 16%, price 16% (32 of 150) | Mornings 8 | [SD](https://screensdesign.com/apps/calm/) |
| **Flo** | 1038369065 | 2,027,153, 4.74 | 61 screens, 22 Q, partner invite mid-quiz, "Calculating your best days" loader, without-vs-with Flo, commitment. | Soft (trial) | **Yearly default, 14-day trial toggle**; monthly and family under scroll; after purchase a **33% off** "gift", $39.99/yr. | Trial toggle. | Premium carousel, sign-up. | SD now $7.8M / 1.8M; SD old $9M / 2.25M | Ads 21% (90 of 150) | Habits 7 | [SD](https://screensdesign.com/apps/flo-period-pregnancy-tracker/) |
| **Headway** | 1457185832 | 117,363, 4.64 | 42 screens, 13 Q, testimonial at 22, "Building plan", **commitment pact**, trial guide timeline, reminder date. | Soft (trial) | **7-day trial → yearly**; annual / quarterly / monthly, annual "best value". Ladder $12.99-$89.99. | Three-step timeline (lock, bell, star). | Premium welcome, account. | SD now $510K / 15K; SD old $850K | Charge 32%, scam 29% (28 of 150) | Easy 18 | [SD](https://screensdesign.com/apps/headway-daily-micro-learning/) |
| **Impulse** | 1451295827 | 853,123, 4.75 | 13 screens, 6 Q: goals → self-discovery → areas → gender → age → daily goal → notifications → attribution → paywall. | **Hard (trial), SD only** ("mandatory paywall") | **Weekly with 3-day trial (selected)**, yearly, lifetime; after first session a **92% off** yearly offer. Ladder $6.99-$49.99. | "Try free and Unlock". | "Finish your first 3 games". | SD now $910K / 200K; SD old $2.75M / 800K | Ads 36%, price 25%, quiz 18% (28 of 150) | Fun 20 | [SD](https://screensdesign.com/apps/impulse-brain-training/) |
| **Lasta Fit** (SD's "Lasta: Healthy Weight Loss" is the 2021 app by the same developer; the 2025 relaunch id is used here) | 6466609362 | 4,751, 4.64 | SD (old app): 26 screens: ATT → gender → graph → goals → interests → **body target zones** → age, height, weight, target → fasting, meal times → notifications → activity → name → plan preview → "getting things ready" loader → plan → email → paywall. | **Hard (no trial), SD only** (old app) | Three plans, "SAVE 59%" most popular (SD). Ladder now $14.99-$34.99. | Not observed. | Not observed. | SD (old app) $35K / 75K; SD old $90K | Scam 62%, charge 46% (only 13 of 150) | Easy 17 | [SD](https://screensdesign.com/apps/lasta-healthy-weight-loss/), [showcase](https://screensdesign.com/showcase/lasta-healthy-weight-loss) |
| **Yazio** | 946099227 | 52,054, 4.70 | **83 screens, 36 Q**, a "reinforcement" screen after almost every answer. | Soft (no trial) | 12 vs 3 months; on close a **spin-the-wheel 75% off**. Ladder $11.90-$47.90. | Wheel "Spin to Save". | Features, "Love It". | SD now $4.2M / 500K; SD old $2.75M / 450K | Bugs 11%, AI 11% (75 of 150) | Habits 7 | [SD](https://screensdesign.com/apps/yazio-calorie-counter-diet/) |
| **Cal AI** | 6480417616 | 376,558, 4.80 | 33 screens, 12 Q, value graph, rating prompt (25), notifications (27), referral code, "Building your plan" 97%, ATT, plan summary, sign-up. | Soft (trial) (SD) | **3-day trial → yearly**; monthly vs yearly, yearly selected; "Continue for FREE" reminder screen. Ladder $2.99-$29.99. | Trial reminder bell, then plans. | "Save your progress" sign-up. | SD now $1.8M / 550K; SD old $2M / 500K | AI accuracy 16%, bugs 12% (76 of 150) | Habits 26 | [SD](https://screensdesign.com/apps/cal-ai-calorie-tracker/) |
| **Co-Star** (Lifestyle #28) | 1264782561 | 205,822, 4.78 | No quiz: birth date, time, place → "Building your chart" → sign-up → notifications → contacts. | Freemium (one-off reports $4.99-$11.99, Pro-Star $8.99/mo) | Pay per report | "Unlock for $11.99" | Daily horoscope | SD $400K / 250K | **"Now AI-written" 59%** (113 of 150) | - | [SD](https://screensdesign.com/apps/costar-personalized-astrology/) |
| **Nebula** (Lifestyle #38) | 1459969523 | 170,964, 4.57 | 22 screens: goals → reason → birth data → testimonials x3 → gender → name → relationship → interests → notifications → paywall. | Soft (trial) | **Weekly / 3-month / yearly; 3-day trial on weekly**, then countdown discount readings, $19.99 one-off chart. Ladder $2.99-$49.99. | Plan cards. | Reminder time, attribution. | SD $240K / 30K | Scam 26% (19 of 150) | Easy 10 | [SD](https://screensdesign.com/apps/nebula-horoscope-astrology/) |
| **Woofz** (Lifestyle #36) | 1532020050 | 58,749, 4.56 | 21 screens, 7 Q about the dog → "Building personalized plan" → paywall. | Soft (trial) (SD) | **Weekly with 3-day trial selected by default, $9.99/wk**; monthly, annual. Ladder $7.99-$59.99. | Plan cards. | Sign-up. | SD $240K / 160K | **Scam 41%, unwanted charge 38%** (71 of 150) | - | [SD](https://screensdesign.com/apps/woofz-puppy-and-dog-training/) |
| **Astra - Life Advice** (Lifestyle #21) | 6473748536 | 39,887, 4.72 | 14 screens: goal → notifications (3) → name → birthday, time, place → "Personalizing" → paywall. | **Hard (trial), SD only** | **7-day trial "Claim my free week" → weekly fee**; later weekly vs monthly special offer. Ladder $6.99-$19.99. | Zodiac symbol, welcome text. | AI chat home. | SD $390K / 55K | Charge, paywall 15%, AI 18% (87 of 150) | Personalised 5 | [SD](https://screensdesign.com/apps/astra-life-advice/), [showcase](https://screensdesign.com/showcase/astra-life-advice) |
| **CHANI** (Lifestyle #14) | 1532791252 | not looked up | No quiz: birth data → chart reveal → free content; paywall inside. | Soft (trial) | Annual and monthly with trials (2-week on monthly) | Feature list | Course content | SD $640K / 25K | not pulled | not pulled | [SD](https://screensdesign.com/apps/chani-your-astrology-guide/) |

Notes on the table:
- "First screen after onboarding + first 3 buttons": the first screen is from SD; **buttons are not observed** unless
  named in quotes in that cell (SD describes screens, not every button).
- "Unwanted charge" = charged after a trial, after cancelling, or without knowing; "scam" = the word scam,
  rip-off, deceptive or predatory. These two overlap heavily.
- Where the SD showcase gives two revenue sets they can differ 2-3x for the same app (Impulse $910K vs $2.75M,
  Life Reset showcase label vs page). Treat every revenue number here as an order of magnitude.

### Five walkthroughs, onboarding to paywall

Picked because each runs **quiz -> personalised "your plan" -> hard or trial paywall** in a morning / routine /
self-improvement niche: Wayk (alarm, our closest flow), RiseGuide (picks famous people, the closest thing to picking
a CEO), Life Reset and DAWG (hard paywalls), Me+ (routine, trial plus exit offer). Fabulous is summarised after
them as the warning case.

Source for all five: the free ScreensDesign page of each app (read 2026-11-21), which lists every screen of one
recorded run in order. **The wording is ScreensDesign's AI description of each frame**, so headlines are
paraphrased; text in quotes is how SD quotes on-screen text (likely but not certainly verbatim). Close-button
delay, exact prices and progress-bar style are not visible in descriptions: marked "not observed".

#### 1. Wayk: Alarm Clock to Wake Up (102 screens recorded, price at ~50)

[SD page](https://screensdesign.com/apps/wayk-alarm-clock-to-wake-up/), chapters with timings in brackets.

1. Splash (white, then dark starry with a glowing orb).
2. Hero: sun graphic, "Become a morning person". **ATT prompt shown here (screen 4).**
3. Screen 5: star rating + social proof + **"Build my plan"** button. [0:00-0:16]
4. Quiz part 1, "Habits & Goals" [0:16]: Do you feel like a morning person? ("Not yet") -> "What's your age range?"
   (25-34...) -> What best describes you? (Male / Female / Other) -> morning habits, 4 cards ("Sleep through
   alarms"...) -> what you do when the alarm rings ("Just 5 more minutes"...).
5. Value prop "Groggy zone": energy-level graph. [0:36]
6. Quiz part 2, "Feelings & Alarms" [0:40]: how many alarms do you set (2-3) -> would one alarm wake you
   (Sometimes) -> another habit question (Sometimes).
7. Value prop: typical morning vs Wayk morning. [0:52]
8. Quiz part 3, "Waking experience" [0:56]: how alarms make you feel ("Anxious about sleep") -> how you feel after
   waking ("Anxious or stressed") -> how long until fully awake (10-15 min).
9. Value prop "Biology, not laziness": sleep inertia, DNA helix. Top progress indicator visible from here. [1:08]
10. **Goal setting** [1:11]: what time do you get out of bed (time picker, 8:00 AM) -> **ideal wake-up time (5:30
    AM)** -> goal screen: "5:30 AM" with **calculated time gained** -> **quote by Tim Ferriss**.
11. Mission & alarm setup [1:32]: pick a wake-up mission ("Make Your Bed") -> why making your bed helps -> **alarm
    time picker, button "Set alarm for 5:20 AM"** -> days -> sound -> play alarm during mission?
12. Acquisition & social proof [2:05]: where did you hear about us -> referral code (optional) -> "5.0x" speed gauge.
13. **Rating prompt** (system stars) over a testimonial wall (screens 35-36). [2:19]
14. Notification warm-up with bell, "Enable", then system prompt. [2:19-2:30]
15. **Commitment** [2:30]: signature pad, **"I Commit" to waking at 5:20 AM** -> "commitment locked" card.
16. Customisation: pick a "wake receipt" style (5 styles: classic, modern, film, Bold, dark push-up receipt).
17. **Plan generation** [2:50]: 100% checklist of finished setup steps -> "Morning plan" with tomorrow's timeline,
    countdown and receipt card.
18. Account creation: Sign in with Apple / Google, **skip link**. [3:07]
19. System permissions: alarms and timers, **microphone and camera asked on top of the paywall background**. [3:23]
20. **Free trial introduction** [3:31]: phone mockup with an 8-day streak, button **"Try For $0.00"** -> reminder
    screen with bell, **"Continue For Free"** ("we'll remind you" pattern).
21. **Paywall** [3:50]: yearly vs monthly with a benefit timeline, yearly selected; Apple sheet: **yearly with a
    3-day free trial**. Price not in the description; reviews quote $30/yr. Close button: not observed; 2★ review
    says "I couldn't say no".
22. After purchase: home with empty alarm state and a **referral sheet ("Go to Referrals", $10 per referral)**, then
    Add Alarm -> Normal / Mission alarm.

Counts: ~24 questions, 4 value-prop slides, 1 quote, 2 social-proof screens before the price, rating prompt and
notifications before the paywall, commitment signature, 1 plan screen. ~4 minutes of recording to the paywall.

#### 2. RiseGuide: Self Improvement (138 screens, price at 36)

[SD page](https://screensdesign.com/apps/riseguide-top-expert-insights/). Sells lessons from experts (Jim Kwik and others).

1. Splash, welcome "Become a better version of yourself", Get started / log in.
2. Main focus, 3 cards: communication, cognitive skills, social media (screen 3). [0:06]
3. How did you hear about us (5 options, then 6 social platforms). [0:11]
4. **Testimonial card** (screen 6). [0:15]
5. "Personalize your growth plan" -> goals list (multi-select, 3 picked) -> 3D brain "self-growth plan" intro.
6. Quiz with top progress bar [0:26]: thinking style (analytical / creative) -> how distracted (4 emoji cards) ->
   procrastination frequency -> confidence in conversations -> lose your train of thought? -> forget names? (5).
7. **Social proof "200K" laurel** (screen 16).
8. Six agree / disagree statements (4-point scale): scrolling, communication, learning, self-doubt, career, one more.
9. **Authority: "Harvard Medical School" research on brain training** (screen 23). [1:02]
10. Ever tried training your intelligence? (Yes / No / Not sure) -> barriers to self-growth (multi).
11. **"Select inspirational figures" from a grid of circular portraits** (screen 26). This is the screen closest to
    choosing a CEO in our app.
12. Goals section intro -> readiness to train (4 emoji) [1:03] -> **profile summary: high readiness score,
    "analytical" traits** [1:06].
13. Final questions [1:09]: career goal (promotion, become an entrepreneur...) -> daily time (4 options).
14. **Loader to 100% with a testimonial card** ("Building your plan", 1:13) -> **4-week growth projection chart**.
15. **Commitment: "Tap to commit" fingerprint button** (screen 34). [1:21]
16. **Paywall** [1:27]: plan comparison, yearly selected, "start free trial". SD's showcase note: yearly tagged
    **"SAVE 85%"**, price per week, cost compared with a Starbucks coffee. Apple sheet: **3-day free trial**.
    Close button: not observed. SD label: hard paywall.
17. **Account creation only after paying** (name, email, password) [1:43] -> "intelligence plan unlocked" ->
    testimonial "Show me how" -> **Jim Kwik expert card** -> 4-module path -> first lesson (9 min) with quiz.
    Notification ask comes late (screen ~108), not in onboarding.

Counts: ~20 questions, 3 social-proof screens + 1 authority screen before the price, 1 loader, 1 projection chart,
1 commitment, account after payment. ~1.5 minutes of recording to the paywall (fast taps).

#### 3. Life Reset: 66 Day Habit (108 screens, price at ~102)

[SD page](https://screensdesign.com/apps/rise-life-reset-in-66-days/). Formerly "Rise: Life reset in 66 days".

1. **System notification prompt on screen 2**, before anything is explained.
2. **Sign-up first** (Apple / Google / email + verification code) on a dark video with **"1M+ installs"** (3-9).
3. Name (a 66-day grid card shows it) -> "design your tailor-made life reset program" -> Let's start.
4. Quiz with progress bar: gender -> current life (5 moods) -> main reason to reset -> **pick a character** (2
   illustrations) -> age picker.
5. "System recognition" modal addressing the user by handle -> narrative "transformation" screen.
6. When did you last feel like the main character? -> what drives you daily -> dark habits (skull icon) ->
   **before/after with testimonial** -> your endgame (6 goals).
7. **Hours wasted a week (dial, 21 h) -> "time ROI" calculator with hourly-rate slider: money you'd save.**
8. Crystal "got it" -> **66-day science** (research links) -> research cards with social-proof badges.
9. **Four user stories** (Day 1 vs Day 66 photos and task lists) (31-34).
10. Referral code -> notification toggles -> **in-app rating prompt** (37-38) -> "Get my program" with testimonial
    and 4.7★ (39-40).
11. ~25 habit-setup screens: build muscle? cardio type? bad habits, screen time? study discipline? -> pre-filled
    task list -> ATT prompt (47) -> pick up to 12 habits -> sleep hours -> **wake-up time (7:30 AM, Night Shift
    toggle)** -> water, weights, running, screen time... each with a slider.
12. Intensity progression (Easy / Medium / Hard, with a 3-week preview).
13. **Loader "analysing your habits" with social proof** (67) -> **RPG: you are Level 1** -> "See potential rating"
    -> **Level 31 potential**.
14. Hard Mode rules -> **penalty system** -> week-1 plan, editable (75-87) -> FAQ -> pick a streak goal (7 days).
15. "Final truths" loader -> **five yes/no vows** with a torch-bearer illustration -> **"Ready to lock in?"
    fingerprint**, Face ID-style screen (95-96).
16. Three motivational loaders with the user's name -> 66-day outcome preview, "Start My Program".
17. **Paywall cascade**: countdown timer + social proof + "Start My Program" (102) -> radar chart of your metrics +
    start date -> testimonial carousel + **countdown box with discount** -> **monthly vs yearly with savings badge,
    "Kickstart My Journey"** (106) -> on exit **"One Time Offer" gift card** -> **discounted annual with countdown**
    (108). No trial (SD). Prices: not in descriptions; ladder $12.99-$59.99.

Counts: ~10 profile questions + ~25 habit-config screens, 13 social-proof screens before the price, notification at
2, rating at 37, 3 loaders, 2 commitments, 3 paywall screens + 2 exit offers. ~8 minutes of recording to the price.

#### 4. DAWG: Discipline & Motivation (46 screens, price at 46)

[SD page](https://screensdesign.com/apps/dawg-discipline-motivation/), [showcase](https://screensdesign.com/showcase/dawg-discipline-motivation).

1. Wolf splash -> "tap to continue" welcome.
2. **Shows the product first** (3-7): character card with level and today's tasks, hexagon rating "91", community
   feed, rank ladder ("Ascendant II"), week-1 challenges. Each "tap to continue".
3. "Answer a few questions" -> How old are you? (23-29) -> exercise per week (3-5x) -> daily screen time (5-8 h).
4. **Screen-time waste statistic and chart** (12).
5. Life excitement ("Pretty solid") -> anxiety/sadness frequency -> social situations -> learning new things ->
   motivation ("I want to feel more confident", chess rook) -> **"60 days" progress chart** (18).
6. Last felt proud (Last month) -> long-term dream ("impact the world") -> **your potential bar chart** -> science
   cards (22).
7. **"Choose your evolution theme"** carousel: Anime Hero, Fallen Knight, Cyber Agent, Fighter, Samurai, Valkyrie,
   Gladiator, Classic wolf (23-30).
8. **Rating prompt over testimonials** (31-32) -> 4.8★ testimonials + community proof (33).
9. Notification prompt (34-35).
10. **Loader "calculating your ratings"** (physical, social, ambition), ATT prompt during it (36-39).
11. Your current status (level, rank, stats) -> **projection: 1 week, 30 days (level 60), Level 100 "Divine
    Sentinel"** (40-43).
12. Testimonials + member count (44) -> dashboard mockup (45).
13. **Paywall**: monthly vs yearly, yearly selected, feature list, Continue (46). SD: yearly tagged **"SAVE 75%"**,
    no trial. Reviews: **$19.99/mo or $59.99/yr**, and on close a **"one time offer only 60%"**. Close button:
    not observed; a reviewer who was "about to close it" then saw the 60% offer, so some exit path exists.

Counts: 11 questions, product preview before the quiz, 2 social-proof screens + rating prompt before the price,
1 loader, 4 projection screens. ~2.4 minutes to the paywall.

#### 5. Me+ Lifestyle Routine (198 screens, price at 37)

[SD page](https://screensdesign.com/apps/me-lifestyle-routine/), [showcase](https://screensdesign.com/showcase/me-lifestyle-routine).

1. Splash -> **system notification prompt on screen 2**.
2. "More Positive" slide -> **award badges + welcome** -> dashboard mockup -> preset routine plan -> **4.9★
   testimonial card** (3-7).
3. Quiz part 1 [0:47]: nightly sleep (4 cards, "<6 hours") -> **time to get out of bed (0-10 min...)** -> daily
   energy (3) -> lifestyle satisfaction (3).
4. Behaviour-science slide: brain diagram + success stats [1:02].
5. "How to have a better life?" (goal list, "More mindfulness") -> **before/after split screen** [1:08].
6. Quiz part 3 with mascot and progress bar: how easily distracted -> procrastination -> support system (Weak) ->
   habit motivation [1:16] -> happiness-over-time chart [1:27].
7. Quiz part 4: what made you want to get organised ("No daily plan") -> **four yes/no "do you relate?" cards**
   (anxiety, not enough time, distraction, self-reflection) [1:31].
8. Benefits with social-proof text -> **ADHD vs normal brain scan** slide.
9. **Two loaders with testimonial cards and app-store ratings (85% trophy)**.
10. Self-assessment summary: 2x2 wellness status grid + stats [2:08].
11. Three **"Sure! Let's go!" / No** screens (organise your day, build habits, best version of yourself) ->
    confetti "This is a very good start, Well done!"
12. **Commitment contract**: list of affirmations, **signature + stamp**, Confirm [2:29].
13. **Paywall** [2:38]: confetti + **"Start 7-day Free Trial"** -> monthly / quarterly / annual with the trial,
    annual selected, Continue.
14. **Exit offer** [2:52]: monthly vs annual "special offer" -> **discounted 12-month plan $29.99/yr with 7-day
    trial** -> Apple sheet $29.99/yr; also a **"50% off"** three-plan version and a **retention modal pleading to
    keep the free trial**. SD showcase: countdown timer on the special offer.
15. After purchase: "You're all set" -> premium unlocked -> chapter-style first habits (drink water) -> reminder
    time "Allow Reminders!" -> 21-day grid "Let's do it!" -> home. **Account creation only at screen ~174**, deep
    inside the app.

Counts: 18 questions, 6 social-proof screens before the price, notification at 2, 2 loaders, 1 summary, 3
micro-yeses, 1 signed contract, 2 paywall versions + exit offer.

#### Fabulous, the warning case

Same skeleton ([SD](https://screensdesign.com/apps/fabulous-daily-habit-tracker/)): ATT -> **sign-up before
anything** -> 11 questions -> interests -> growth plan -> 9 "habit check" questions -> name, age, gender, **wake-up
time** -> **"tap and hold" contract** -> letter -> paywall with a **7-day trial toggle** on a **quarterly** plan.
Result in reviews: 106 of the last 150 reviews are 1-2★, and **46% say scam, 43% describe an unwanted charge**
(charged after cancelling, several subscriptions, "never accepted"). The flow is not unusual; the billing is.
Ratings average 4.42, lowest of the habit apps here.

#### Erly, what could be seen (the nearest competitor, not on ScreensDesign)

From frames of the Starter Story interview with founder Jake Glacer (published 2026-07-05, no captions, so frames
only; [video](https://www.youtube.com/watch?v=uvIcGuN2iO8), frames at ~1:50-2:10 and 13:59-14:50, read 2026-11-21):
- **App Store Connect screenshots**: Sales $61.2K for one period (ending ~May 2026), first-time downloads 51K
  (early period) and 225K (Jan-Apr 2026). Founder line in the description: "over $50K/month in just 4 months".
- **Paywall built in Superwall** (the editor is on screen). Screen 1 (frame): "We want you to try Erly for free.",
  phone mockup of a push-up mission, "No Payment Due Now", button "Try for $0.00". Screen 2 (frame): Monthly
  $9.99/mo vs **Yearly $29.99/yr with a "3-Days FREE" badge, yearly pre-selected**, "No Payment Due Now", button
  **"Start My 3-Day Free Trial"**, small print "3 days free, then $29.99 per year ($2.49/mo)".
- Core loop (frames): New Alarm -> "Choose a Mission" (push-ups and others) -> camera counts push-ups ("Analyzing
  Push-ups") -> "Alarm Turned Off!".
- Growth (frames): influencer posts ("POV: today is the last day of class in college", a 9:37 AM wake-up clip),
  download spikes tied to individual posts on the ASC chart. Channel details belong to the channel helper.
- Reviews: the quiz comes first, the price at the end, and there is no close button. **41% of recent 1-2★ are
  "I have to pay to use an alarm"**; 7 reviews literally object to paying for an alarm clock. Rating still 4.78 on
  16K ratings.
- **App Sprint estimated Erly at <$5K and 6K downloads a month, against ~$50-60K and ~50K+ in the founder's own
  App Store Connect.** One more data point for `docs/growth/findings.md` #15: free estimates can be off 10x for
  apps that chart mainly in the US.

### Patterns, with counts

37 apps. Counts below are over the apps where the item could be seen; n given each time.

**Paywall type (n=37)**
- Hard (trial): 9. Confirmed 4 (Erly, Wayk, RISE, Lock In); SD only 5 (RiseGuide, Peptalk, BetterMe, Impulse,
  Astra).
- Hard (no trial): 3. Confirmed 2 (Life Reset, DAWG); SD only 1 (Lasta).
- Soft (trial): 18. Soft (no trial): 3 (Not Boring, Simple, Yazio). Freemium: 4 (Habitica, Atoms, Co-Star, Unbed).
- **In the discipline and wake-up niche, recent apps go hard: 7 of the 10 apps released 2024-2026 here** (Erly,
  Wayk, Life Reset, DAWG, Lock In, RiseGuide, Astra). This is partly how I sampled (I searched "discipline", "wake up
  early", "life reset"), so it is a niche habit, not a market trend. **The biggest recent earner in the sample, Cal
  AI ($1.8M/mo SD), is soft with a 3-day trial**, and the Health & Fitness top 5 (MyFitnessPal, LADDER, Flo,
  Strava, Peloton) are all soft-with-trial per SD. The older big apps (Calm, Flo, Headway, Motivation, I am,
  Fabulous) stay soft with a trial.
- **Both wake-up apps that launched recently with a mission alarm (Erly, Wayk) use a hard paywall with a 3-day trial
  on a ~$30/yr plan.** Alarmy, the old leader, is soft with a 7-day trial.

**Quiz length: screens from first open to the first price (n=32 with SD data)**
- Median **31**, range 7 (Calm) to 106 (Noom). Habit / morning / alarm apps: median 34.5 (n=16).
- Hard-paywall apps: median **40** (n=11; 13 Impulse to 102 Life Reset). Hard paywalls sit behind longer quizzes.
- Questions before the price (auto-count, rough): Wayk ~24, Fabulous 24, BetterMe 23, RiseGuide 20, Me+ 18,
  Lock In 13, Motivation 12, I am 12, DAWG 11, Life Reset ~10 + 25 habit settings, Alarmy 1, Structured 1.
- **The question set repeats across apps.** Most common, counted in the chapter lists and screen descriptions:
  age range (most), gender, "how did you hear about us" (13+), main goal, what's in your way (distraction,
  procrastination, screen time), energy / how you feel, support system (Fabulous, Me+, Finch), sleep hours (Fabulous,
  Me+, Finch, BetterMe, Life Reset), **wake-up or get-up time (Wayk, Fabulous, Structured, Routinery, Life Reset,
  Alarmy, Me+ "time to get out of bed")**, "when did you last feel proud" (DAWG, Lock In), long-term dream (DAWG,
  Lock In, Life Reset), agree / disagree statements (RiseGuide, Me+, Noom), name (most, late in the quiz).
- **Picking people you look up to** appears in RiseGuide ("select inspirational figures", portrait grid) and Peptalk
  ("inspirations"); Wayk shows a Tim Ferriss quote right after the wake-time goal. Nobody builds the whole flow
  around a famous person's schedule.

**Value / reinforcement screens between questions (n=37)**
- A "cost of the problem" number: screen time wasted (DAWG), years lost to the phone (Opal, Lock In), hours wasted ->
  money calculator (Life Reset), time gained by waking earlier (Wayk). 5 apps, all recent hard or near-hard ones.
- Before / after or "you vs with app" chart: Wayk, Me+, Life Reset, Lock In, DAWG, Flo, Headway, Nebula, Routinery,
  Opal. 10.
- Science / authority: Harvard (RiseGuide), "medical journals" (Alarmy), brain scans (Me+), research cards (Life
  Reset, DAWG, Lock In). 6.

**Social proof (n=33 with SD data)**
- Before the price in 26 of 33. Types: star rating + testimonial cards (most), user counts ("1M+ installs" Life
  Reset, "200K" RiseGuide), press and awards (Fabulous, Me+, Opal, RISE, Structured, Finch "Editors' Choice").
- Position: often in the first 2-8 screens (Wayk 5, Me+ 4, RiseGuide 6, Alarmy 2, I am 2, Lock In 2), then again
  next to the "plan ready" screen or on the paywall itself (Life Reset had 13 social-proof screens).
- **In-app rating prompt before the paywall: 6 apps** (Wayk, DAWG, Lock In, Life Reset, Cal AI, Opal), always over
  a wall of testimonials, after the user has invested but before the price.

**"Building your plan" loader (n=37): 25 apps.** Usually 1, sometimes 3 (Simple, Life Reset). Often shows a
testimonial or a rating while it fills (Me+, RiseGuide, Simple, Life Reset). Followed by a results screen: a
score (RiseGuide readiness, DAWG and Life Reset RPG levels, Lock In life scores), a projection chart (RiseGuide 4
weeks, DAWG 1 week / 30 days / Level 100, Noom and Simple weight dates), or a plan (Wayk tomorrow's timeline).

**Commitment before the paywall (n=37): 10 apps.** Signature (Wayk "I Commit", Me+ contract with stamp), tap and
hold (Fabulous, Lock In "Hold to Lock In", Miracle Morning after the paywall), fingerprint (RiseGuide "Tap to
commit", Life Reset "lock in"), pact (Headway), commitment screens (Opal, Flo, Yazio).

**Permissions**
- Notification ask before the paywall in ~26 apps, after it in ~7 (Fabulous, RiseGuide, Noom, Simple, Miracle
  Morning, Nebula, Woofz). Very early (screens 2-3) in 8 (Me+, Life Reset, Calm, CHANI, Astra, Yazio, Opal,
  Habitica). Alarm apps tie it to the alarm (Alarmy: warm-up + "schedule alarms" right after setting the first
  alarm; Wayk: bell warm-up after the rating prompt). Motivation, I am, Nebula pair it with a reminder-time picker.
- ATT prompt in most apps that run ads (Wayk at 4, Fabulous at 2, I am at 1).

**Account creation**
- Before the quiz in 9 (Fabulous, Life Reset, BetterMe, Noom, Simple, Finch, Calm, CHANI, Miracle Morning).
- After the paywall, skippable or deep in the app in the newer funnels: Wayk (skip link), RiseGuide (after paying),
  Me+ (screen ~174), Alarmy, Cal AI, Headway, I am, Motivation.

**Price screen and plans**
- **Trial length (n=28 with a trial seen):** 3-day 11 (Erly, Wayk, RiseGuide, Peptalk, Impulse, Motivation, I am,
  Cal AI, Nebula, Woofz, Structured); 7-day 13; 14-day 2 (Flo, CHANI); 28-day 1 (Atoms). **Hard (trial) apps:
  3-day in 5 of 8 seen.**
- **Default plan (n=26 seen):** yearly 19, weekly 3 (Impulse, Woofz, Astra), quarterly 1 (Fabulous), 2-month 1
  (Noom), 3-month offer 1 (Simple). Weekly plans appear only in brain-training, astrology and dog apps here, never
  in the habit / morning / alarm group's observed paywalls (their ladders hold weekly SKUs, e.g. Wayk $6.99).
- **Yearly price seen on a paywall or in reviews:** Erly $29.99, Wayk ~$30, Me+ $29.99 (exit offer), Finch $34.99,
  Atoms $39.99, Flo $39.99 (after discount), Calm $59.99, DAWG $59.99, RISE $69.99, Structured and Not Boring
  $14.99. Median ~$35 (n=11).
- **"Try for $0.00" / "No Payment Due Now" / trial-reminder screen** before the plan picker: 10 (Erly, Wayk, Opal,
  Cal AI, RISE, Headway, Motivation, I am, Noom, Finch). Trial timeline ("Today / Day 2 reminder / Day 3 charge"):
  ~9.
- **Discount framing ("Save X%" or "% off"):** 12 (Atoms 42%, Lasta 59%, Lock In 60%, DAWG 75%, RiseGuide 85%,
  Finch, Simple, Me+, Not Boring 50%, Yazio 75% wheel, Impulse 92% later, Flo 33% after purchase).
- **Price per week or month next to the yearly price:** 6 (Fabulous, RiseGuide, Noom, Simple, I am, Erly
  "$2.49/mo"). RiseGuide compares the daily cost with a Starbucks coffee.
- **Second offer when you close the paywall:** 8 (Me+ 50% + countdown, Life Reset "One Time Offer" + timer, DAWG
  60%, Yazio spin wheel, Astra special offer, Calm App Store discount, Impulse 92% after first session, Flo 33% after
  purchase). Countdown timers: Noom, Life Reset, Me+, Nebula.
- **Close-button delay: not observable** in any source used (SD descriptions and stills don't show timing). Erly has
  no close button at all (review); DAWG shows a 60% offer when a user tries to leave (review).

**After the paywall**
- First screen is usually a celebration or "you're all set", then either one guided first action (Wayk: add an
  alarm; RiseGuide: first 9-minute lesson; Me+: first habit; Impulse: "finish your first 3 games") or more setup
  (widgets in I am and Motivation, permissions in Fabulous). Referral asks right after paying: Wayk ($10 per
  referral), Cal AI ($10), Finch, Opal and RISE (guest pass or gift trial).

### What users ask for and hate (App Store reviews, most recent ≤150 per app, 37 apps, read 2026-11-20/21)

Hate, by share of each app's 1-2★ **written** reviews. Caution: written reviews skew angry. Erly is 4.78★ on 16K
ratings, yet 69 of its last 150 written reviews are 1-2★; Wayk, DAWG, Lock In and Life Reset all ask for a star
rating before showing the price, which likely lifts the average with star-only ratings from people still enjoying
the quiz. So "41%" means 41% of complaining reviewers, not of users. The prompt-before-paywall habit itself is a
pattern (see Social proof).
- **Paying for an alarm / paywall before any use**: Erly 41%, Lock In 34%, DAWG 27%, Life Reset 22%, Me+ 20%,
  Structured 19%. In alarm apps the complaint is specific: 7 Erly reviews object to paying to wake up. Wayk, with
  the same model, gets it in 17% (sample covers only 4 weeks).
- **Long quiz, then a paywall** ("did all that work for nothing", "wastes 10 min"): Lock In 16%, RISE 11%, Erly 9%.
  The anger is about the price arriving last, not the questions themselves.
- **Unwanted charge after a trial or after cancelling**: RISE 39%, Woofz 38% (weekly default), RiseGuide 37%,
  Headway 32%, Fabulous 43%. "Charged after I cancelled / deleted the app" alone: 45 reviews, mostly RISE (13) and
  Fabulous (12). Both hide or complicate billing (RISE sends you to web checkout; Fabulous charged several
  subscriptions).
- **No trial on a hard paywall**: 9 DAWG reviews ask to try before paying.
- **AI-written content**: Co-Star 59% ("now AI slop"), RiseGuide 26%, Cal AI 16%.
- **Alarm reliability**: Unbed 23% "alarm failed", Wayk reviews "alarms are unreliable". An alarm that fails once
  loses the user.

Ask for (mention counts across all reviews, positive and negative):
- A free version or free tier: 74 mentions (Structured 11, Lock In 9, Atoms 7, Life Reset 7).
- Widgets: 41 (Not Boring 9, Habitica 8, I am 8).
- Own alarm sounds / Apple Music: 13 (Peptalk 5, Erly 2, Unbed 2).
- A close (X) button: 7 (Astra 4, Erly 2).

Love (5★ counts): in alarm apps it is overwhelmingly "it finally gets me out of bed" (Alarmy 80, Unbed 71, Wayk
59, Miracle Morning 60, Erly 26). Motivation apps: "changed my life / motivating" (Peptalk 32, Motivation 31).
Peptalk is the only app where "worth paying for" shows up often (11).

### Coverage

| Source | Queries / pages | Found | Blocked / limits |
|---|---|---|---|
| Apple RSS top grossing (US) | Health & Fitness, Lifestyle, top 50 each | Both charts; Lifestyle top 10 is dating + hardware | none |
| iTunes Search API | 30 queries (app names, "billionaire mindset", "ceo morning routine", "5am club", "wake up early", "discipline self improvement"...) | IDs for all 37; found Erly, Wayk, Lock In, DAWG, Unbed, Miracle Morning | no "routine of famous people" app with traction exists (top hit "Billionaire Affirmations", 2 ratings) |
| iTunes lookup | 1 batch of 32 + 4 | ratings, release dates | CHANI not looked up |
| App Store web pages | 36 pages | IAP price ladders (top 10 entries) | ladder ≠ paywall; durations missing in names |
| App Store reviews RSS | 3 pages x 36 apps | 5,379 reviews | ≤150 per app, mixed date spans |
| ScreensDesign showcase | 38 pages | steps, paywall label, 2 revenue figures, written analysis | labels contradict descriptions; full video, larger screens and Pro data behind "Get full access": **Full Pro, $229/yr ($19.08/mo billed annually, + VAT)**, adds the full screen-by-screen videos and larger screens, would give verbatim copy for the walkthroughs ([pricing](https://screensdesign.com/pricing), read in Chrome 2026-11-21; not bought) |
| ScreensDesign app pages | 35 pages | chapter list + one-line description of every screen | descriptions are AI paraphrase; Erly and Unbed not covered; Lasta page is the 2021 app |
| App Sprint free pages | 8 apps (kept under ~10) | revenue / download estimates | Erly estimate 10x below founder's ASC |
| YouTube (watch.sh) | 14 searches; 11 videos pulled | Erly frames (paywall, ASC), RISE App Breakdown transcript (web checkout, no skip), Wayk revenue (Cyann) | Erly and Fabulous videos have no captions (frames only); "Wayk" walkthrough videos showed only the store page |
| Mobbin, Page Flows | not used | - | need login; SD covered the same apps |
| Chrome (own tab, read-only) | ScreensDesign pricing | Pro plan price | curl and WebFetch got only CSS |

Not done: Appfigures and AppTweak free pages (App Sprint used instead), CHANI reviews, verbatim copy for Wayk,
RiseGuide, Life Reset, DAWG and Me+ (would need SD Full Pro, $229/yr, or recording the apps on a device).

### Method notes: review coding

- Regex per theme on title + body of 1-2★ (negative) and 5★ (positive) reviews; script in the scratchpad, not kept.
- Hand check (2026-11-21): 10 hits each for Fabulous "unwanted charge", RISE "unwanted charge", Lock In "paywall",
  Co-Star "AI", 8 for DAWG "price": **46 of 48 were on topic**. The first "price" pattern matched any "$N" or
  "annual" and overcounted; it was tightened before these numbers.
- "Unwanted charge" and "scam" overlap (one review often says both). Percentages are not additive.
- Mention counts in "ask for" include positive mentions ("love the free version").

---

# Appendix C: 1.1 research: videos and benchmark reports on subscription apps


Started 2026-11-20 (overnight run, growth agent, helper 3 of 3). Question: what demonstrably works for onboarding,
hard paywalls, pricing, trials, ASO and rating prompts, so 1.1 (quiz onboarding -> hard paywall, StoreKit 2,
PostHog, new ASO, rating prompt) is built on evidence. Extends `docs/growth/findings.md` #9 (does not repeat it).

How to read the numbers:
- **RevenueCat (R rows) reports medians** across apps. **Adapty (A rows) reports the average of per-app rates**
  (its own methodology note). Do not compare them as like for like.
- RevenueCat's "Social & Lifestyle" = Lifestyle + Social Networking + Dating. Adapty's "Lifestyle" is the App Store
  Lifestyle category only. 1.0 is listed in Lifestyle.
- Vendor data is survivor-biased (only apps that use the vendor) and the vendors sell paywall tools.
- Video claims are what the speaker said; one app's result is an anecdote, not a benchmark. Channels that sell a
  course, agency, template or tool are tagged `promo`.

### 1. Videos

Watched with `~/.claude/skills/youtube/watch.sh` (transcript + contact sheet of frames). Long episodes (60-70 min):
transcript searched for numbers and topic words, passages around them read in full, contact sheet read.

| ID | Title / channel / date / length | Caption source | Key claims with numbers |
|---|---|---|---|
| V1 | [The case for (and against) hard paywalls](https://www.youtube.com/watch?v=L-W6tm-Yk5E), Sub Club by RevenueCat, 2026-10-13, 10 min | manual | "Hard paywall" means 3 separate things: no free tier, no close (X) button, no free trial; the 5x number (R1) only compares free tier vs no free tier. Year-1 retention of annual subs: hard paywall 27% vs freemium 28%. **Bold Voice** ($10M ARR, team of 10, hard paywall since day 1) removed the X: trial starts rose but **refunds rose by more than trial starts**, so they now judge every paywall test on net revenue after refunds and wait a few weeks. Their X now leads to a limited free day-1 experience; trial offered again on day 2. **Opal** ($10M ARR) went hard paywall -> freemium: paid share of MAU fell 20% -> 9%, but DAU and revenue grew ("pays back tenfold", founder's words, no number). Phil Carter (Elemental Growth): one client +75% LTV per user from a multi-step paywall plus pricing changes; another client's freemium switch cut subscriber conversion by >50%, rolled back in weeks; "for the vast majority of apps, hard paywall is the right answer", esp. bootstrapped. **Natal** (women's fitness) removed the trial from the monthly plan: monthly subs +2000%, quarterly +46%, annual +21% (see V2). **Ladder**: 7-day trial with no card, sells through 1-2 workouts. |
| V2 | [How Removing the Free Trial Grew Monthly Subs 2000%, Nancy Anderson, Natal](https://www.youtube.com/watch?v=gqN6Z5WAeiI), Sub Club by RevenueCat, 2026-05-27, 65 min | manual (contact sheet incomplete: download interrupted; talking-head podcast) | Natal (pre/postnatal fitness, ~$25/month, founder-led brand). Removing the free trial from the **monthly** plan: monthly subs **+2000%**, quarterly +46%, annual +21% (baseline not given; idea copied from a Zumba episode). Her trial-to-paid **68% vs ~38% industry**, download-to-trial **17% vs ~6% Health & Fitness**, 93% of web-checkout visitors install. Credits trust built before the paywall (founder content, every DM answered within 24 h), not paywall tricks. Onboarding is short: ~10-15 questions; the first answer (trying to conceive / pregnant / postpartum) changes all content shown. After a posture assessment 68-70% complete the first workout. Host: dismiss-then-80%-off offers "work but feel icky". Anecdote, one strong-brand app. |
| V3 | [LIVE: The State of Subscription Apps 2026, for indie developers](https://www.youtube.com/watch?v=vkKnkRj-aog), RevenueCat, 2026-03-27, 67 min | auto (YouTube ASR) | RevenueCat staff walk through SOSA (R rows). New subscription apps launched per month grew **~7x since 2022** (vibe coding); "accidentally landing on a good search keyword is a lot less likely in 2026". RevenueCat is in ~55% of iOS apps that Appfigures tracks. Advice: test trial length; a **trial-reminder promise** ("we'll notify you 2 days before you're charged") makes more people start the trial (qualitative). 3-day trial users cancel on day 0 far more than 7-day users; once cancelled you must win them back. Slides also show AI apps: more trials, more refunds. |
| V4 | [I made 4,000 app paywalls and learned this](https://www.youtube.com/watch?v=lkwX_kc0NS8), Superwall (Jonathan Parra, Superwall lead designer), 2026-02-08, 57 min | auto (YouTube ASR); test results read from full-size frames | `vendor` (Superwall sells paywall tests). On-screen A/B results: (1) annual first + "No commitment, cancel anytime" + "Continue" button: winner (lift not legible). (2) Annual with a **3-day trial and "No payment due now"**, weekly with no trial: **+33% conversion, yearly share 33% -> 69%, +49.8% proceeds per user**. (3) Feature-comparison paywall -> simple "We want you to try [app] for 50% off" + big app image + "Continue": **+111% conversion, +129% proceeds per user** (copied from Cal AI). Typical Superwall-client paywall conversion ~8%, 15-20% after a few iterations. One-time dismiss offer: 25-33% off (save big discounts for Black Friday). CTA button ~65 pt tall. Users don't read. ~50% of trial starters cancel. $29.99-39.99/yr is where AI-wrapper apps settled. "Clear 30" transformation paywall works for apps that take a user on a multi-day journey. Caution: test (2) shows the per-week price larger than the billed annual price, which Apple now rejects (section 3). |
| V5 | [Our No-Code Apps Made $50M Using THIS Paywall](https://www.youtube.com/watch?v=24QMRDXck70), Superwall (Vahe Baghdasaryan, paywall consultant: Cal AI, Quittr, Claim), 2025-11-16, 43 min | auto (YouTube ASR) | `vendor`/`promo` (consultant + Superwall). His benchmarks: **trial start rate >15% good**, trial-to-paid >30% good; no-trial apps with US traffic: **install-to-paid >=10% good, <4% a problem**. Case: an app with 40-50k organic installs/month went from **1.1% to ~4% install-to-paid** (Apr-Sep) through paywall work only. **3-screen trial paywall** (what you get, then "Today / reminder on day 2 / charged on day 3", "we'll send you a reminder", "Try for $0"): **+20-40% trial starts** typical. Claim app: 34% trial start, 50-55% trial-to-paid, then moved to paid-only. Spin-the-wheel discount and "60% off, limited spots remaining" (Quittr) gave "double-digit" lifts; with/without-trial price switch ($9.99/wk with trial vs $6.99/wk direct). The last two are the kind of designs Apple now rejects (toggle, 5.6). |
| V6 | [How I Build Paywalls That PRINT ($44k/Month App)](https://www.youtube.com/watch?v=aPug2RqXV-A), Steven Cravotta (Puff Count, quit-vaping app), 2026-03-04, 16 min | auto | `promo` (sells a live class). **Install-to-trial-or-sub 8.5% -> ~25% over 5 months** of onboarding + paywall A/B tests (~100 paywall variants in Superwall); "3x more profitable". One button-text change: +7% conversion. Paywall conversion 20-30%. Paywall design via a $600 99designs contest. Price higher than you think, optimize for LTV not conversion. Abandoners get a push with a discount ("drip funnel"). |
| V7 | [How To Build an App Onboarding That PRINTS ($40K/Month)](https://www.youtube.com/watch?v=MZDvGzxr3gY), Steven Cravotta, 2024-08-09, 10 min | auto | `promo`. Puff Count onboarding: congratulations screen -> value screens -> social proof ("500,000+ users") -> **survey that walks the user through their own problem** (how often, how much you spend, have you tried to quit) -> more social proof -> paywall. Long by design. Hard questions late. Measures drop-off per step (Mixpanel; ~7% drop at one step). Shows $40k last 30 days, $500k ARR on screen. |
| V8 | [How to get your first 100 PAID app users](https://www.youtube.com/watch?v=dKif3Eo3frk), Adam Lyttle, 2025-07-16, 8 min | auto | Indie with many small apps. Switching from a ~$2 one-time unlock to a **$10/year subscription with a free trial** took him to 116 / 113 / 117 paid subs per month (Jun-Aug 2022), ">5,000%"; now >1,000 trial-to-paid per month across apps. The trial, not the price, made the difference. Best paywall spots: **right after onboarding**, when the user tries the core action, and on relaunch. Most trials start right after onboarding, before using any feature. |
| V9 | [The app onboarding secrets that convert](https://www.youtube.com/watch?v=QMo2T5apdYw), Adam Lyttle, 2025-08-08, 11 min | auto | Cal AI: ~$2M/month from ~800k downloads, **~$2.50 per download** (his estimate, likely Sensor Tower, unverified). Cal AI onboarding ~20 steps: mix of questions, stats ("80% maintain weight loss after 6 months"), affirmations, "results are slow at first" expectation-setting, Apple Health, notifications, **review prompt**, a fake "generating your plan" wait, then paywall. Simpler pattern (Gen Z Bible): why are you here -> affirmation -> benefits -> one personal question -> demo -> social proof -> review prompt -> paywall. His warning: a review prompt in onboarding brings some 1-star reviews. |
| V10 | [This app onboarding hides the paywall](https://www.youtube.com/watch?v=uw0Y_FiKkYQ), Adam Lyttle, 2026-03-13, 5 min | auto | Idea, no result yet: make the onboarding a playable first level (Piano Pals), paywall ($24.99) at the moment of the first win, "a hard paywall that doesn't feel like one". He planned an A/B test; no follow-up found in this run. |
| V11 | [How to Instantly 2X Your App Store Ratings](https://www.youtube.com/watch?v=KBjqIx_4Yec), App Masters (Steve P. Young, agency), 2023-05-11, 6 min | auto | `promo` (agency). Client app: native rating prompt shown **right after the user starts a trial** in the onboarding paywall (before using the app). Frames (App Store Connect, a Utilities app with 3.4k ratings): ratings per download **1.36% (Nov) / 1.39% (Dec) -> 4.52% (Jan, 3.25x)**, 49 / 73 -> **391 ratings a month** on 3,595 / 5,247 / 8,658 downloads, average new rating **4.27 -> 4.54** (Jan: 313 five-star, 26 one-star). Asking on first launch gave him 1-star reviews. ~75% of first-open users never open a second time. New apps need ~150 ratings to be judged; Apple Ads on apps with 5-10 ratings barely spend (his guess). One app, 2023. |
| V12 | [TikTok: "I took my app Cloey from 0.2% to 5% initial conversion"](https://www.tiktok.com/@creating.kev/video/7707778858061155597), creating.kev, 2026-11-13, 1.5 min | creator captions | Install-to-paid 0.2% -> 5% (no time frame). Tracks every onboarding screen in **PostHog** and reviews weekly. Target: **80% of installs reach the paywall view**; move account sign-up as deep as possible; make onboarding fun, not a survey. Possibly PostHog-sponsored (branded item in hand), anecdote. |
| V13 | [Live Paywall Roasts: What's Working (and What Apple is Banning)](https://www.youtube.com/watch?v=xebC6oltWSQ), Sub Club by RevenueCat (Vahe Baghdasaryan), 2026-04-03, 61 min | auto | Apple enforcement "stricter and stricter" in 2026: exit offers no longer allowed "the way they used to", the **free-trial toggle** no longer allowed. Two new failure modes: (1) in-app Stripe / Apple Pay web checkouts get apps threatened with removal; (2) **when the refund rate climbs to ~10%, Apple pauses payouts** ("probably six clients" paused in one month); cause is usually a misleading paywall. If you show a per-month price you must also show the full billed price. A lifetime upsell right after an annual purchase leaves the annual renewing, which drives refunds. "Limited time offer: 7-day free trial" framing inside a multi-step paywall improved conversion (no number). Consultant's client reports, no public data. |
| V14 | [How Life360 Thinks About Freemium vs. Hard Paywall](https://www.youtube.com/watch?v=08MBmONP89w), Sub Club by RevenueCat, 2026-05-30, 8 min | manual | Life360 (100M users) stays freemium: network effects, word of mouth (parents tell parents), ad business. ~3% of MAU subscribe (~12% benefit via family). Cutting free location history from 2 days to 6-12 h **doubled subscribers** in a test, but they did not ship it (hurts free users, safety). Still has **a paywall in onboarding** "like every other app": removing it would cut a significant share of new subscribers. Rule: expensive-to-serve features are paid; software features start free. Hard paywall fits high-conviction, non-social apps. |
| V15 | [App Store Optimization: The Proven ASO Framework for 2026](https://www.youtube.com/watch?v=ytAKZDh5eHU), App Masters (Steve P. Young), 2026-02-17, 15 min | auto | `promo` (agency, course, ASO tool sponsor). Ranking factors in his order: metadata (title, subtitle, keywords) and download volume first, ratings next. The US store also indexes other localizations (e.g. Spanish-Mexico): put extra English keywords there. Pick 6-10 relevant keywords with popularity ~30 for title/subtitle in US + es-MX. Case: two such keywords at #1 gave ~**150 downloads/day** and $1,600 in the first 22 days (2023). For new apps without paid channels: long tail, popularity-5 keywords as a quantity game; a client ranked #1 for **92 popularity-5 keywords and made ~$2-3k/month**. Don't target competitor brand names. Short free-lifetime promos (Reddit, his own site) to burst downloads after a keyword change. ASO is "getting really hard" with vibe-coded app volume. |
| V16 | [How to personalize onboarding and paywalls by persona](https://www.youtube.com/watch?v=786BhvfV6Os), Sub Club Live (RevenueCat), 2026-11-13, 69 min | manual | Consultant (Thomas, ex-growth lead at Matter). **Persona-matched paywall** (hero line, design and features change with a quiz answer): **+36% ARPU** at a scaled Health & Fitness app; personalized onboarding at a kids' education app: **+18% activation**. Flo: the same personalization test lost -10% twice, won +23% on the third version. Start with 1-2 personas that are each **>=25% of installs**, not 50. At ~100+ new users/day, only big bold paywall changes are readable. Keep the quiz short (a 100-question survey self-selects the 2 people who finish). Host plans **PostHog** for a new app (cheap, avoid collecting PII). Asking why on paywall skip ("need more time" -> 30-day trial, "too expensive" -> ...) gave the most useful data. |
| V17 | [What 100M Paywall Views a Month Reveal About Pricing](https://www.youtube.com/watch?v=AhvGTgI0xzY), App Talks (Brian, Superwall co-founder), 2026-08-31, 8 min | auto | `vendor`. Few numbers. Biggest lever: fit offers to different demand levels (casual vs serious), later discounts for non-buyers; aggressive offers test well but cost brand. Web checkout only pays off outside the Small Business Program (15% fee) at scale: slightly lower conversion, higher trial-to-paid, $0.99 intro to validate cards. Winners have distribution from day 1: "what is the viral feature that looks good on camera"; Coconote built a more dramatic waveform screen just for UGC videos. |
| V18 | [Extreme Micro-SaaS: $50K/Month with This Alarm App that Forces You to Wake Up](https://www.youtube.com/watch?v=PR5mF1DgbtQ), Little Code Hero, 2026-07-21, 9 min | auto | **Closest comparable to us.** Secondary: a NotebookLM-generated slide explainer of a founder interview (frames show NotebookLM branding); numbers unverified, original interview not found in this run. **Erly** ("Erly: Wake Up Early", spoken as "Early"; name read from V28's frames): alarm you turn off by doing push-ups (camera + AI check), solo ex-accountant founder. MVP day 19, native alarm day 38, **$30k MRR month 3, $50k MRR month 4, 200k first downloads in 2026**. Built on **iOS 26 AlarmKit** (reliable system alarms for third-party apps), Superwall, Mixpanel. Pricing: **free trial, then $29.99/year or $9.99/month**. Acquisition: lifestyle/college creators, 2-4 POV morning-routine videos a month each, view guarantees at **$2-3 CPM**; viewers ask "what's the app?", creator pins the name. Attribution: "track views, measure spikes; put in 5K, get out 10". |
| V19 | [Exposing Cal AI: Hard Paywall & Viral Strategy, $2M MRR in 12 Months](https://www.youtube.com/watch?v=hSIE3DudT68), The SaaS Breakdown, 2025-12-07, 8 min | auto | Secondary, unverified (auto-generated-looking slide explainer, same style as V18). Cal AI: ~$2M MRR in 12 months, ~800k downloads in a month. Long quiz -> hard paywall with "Try for $0" trial; $9.99/month shown as anchor against yearly; **one-time downsell ~$20/year** after a no. Growth: creators slip the app into already-viral formats, posting up to 7x/day, best organic videos boosted with ~$7k/day ads. Its "pinned comment" trick uses comments from accounts the brand controls: fake engagement, off-limits for us. |
| V20 | [Why Korean apps do onboarding & paywalls differently](https://www.youtube.com/watch?v=5_Jq-T4_fKc), App Leaders by Adapty, 2025-04-11, 58 min | auto | Korea-specific. Case (translated blog): moving the paywall earlier in onboarding raised subscription conversion "from 60% to 80%" (relative index) while **day-1 retention fell ~6%**. Making the X less prominent plus adding social proof ("50 million users", "#1 on App Store") kept retention and gave **+15-30% conversion**. Korea now requires consent 30 days before a free trial converts to paid. Korean users prefer short onboardings; skippable feature intros. |
| V21 | [We Studied 18,000+ Apps and Turned Their Onboardings Into Templates](https://www.youtube.com/watch?v=_otKRaM5DRI), App Leaders by Adapty, 2026-08-13, 4.5 min | auto | `vendor` product update, no data: Adapty now builds onboarding quiz + paywall as one remotely editable flow (branching on answers, no app release). Relevant only as a build option; no evidence value. |
| V22 | [TikTok: "Why your app needs a hard paywall"](https://www.tiktok.com/@stevencravotta/video/7454381821879553326), Steven Cravotta, 2024-12-31, 2 min | creator captions | `promo`. Puff Count went **$3k -> $14k MRR in one month (Nov -> Dec 2024)** after one change: an unskippable paywall at the end of onboarding where users must start a free trial to use the app; later $44k MRR (revenue chart on screen). Likelihood to pay is highest right after download. Names Yazio, Muscle Booster, Peloton as hard-paywall apps (their revenue figures are estimates). |
| V23 | [TikTok: "Best way to make money with free trials"](https://www.tiktok.com/@bymarcoperez/video/7685784686139804942), Marco Pérez, 2026-09-15, 1.3 min | creator captions | 3-screen trial paywall: (1) confirms the free trial exists, "no payment due now"; (2) "we'll remind you before you're billed"; (3) the plan screen with the same low-commitment wording. **Share of paywall viewers who tap purchase: 35% -> 70%+**. He notes purchase attempts are not purchases. Anecdote, one app. |
| V24 | [TikTok: Cal AI paywall breakdown](https://www.tiktok.com/@colintam._/video/7700302142875110686), Colin Tam, 2026-10-24, 43 s | creator captions | Secondary. Cal AI: paywall in sign-up, another on every food scan if skipped; discounted offer on back-out, some versions a spin wheel; **123 paywall tests raised trial-to-paid by 31%**; first **$2,000 creator post -> ~1,000 downloads in 2 days, ~100 paying**. Source of the numbers not stated (founder interviews). |
| V25 | [TikTok: "Your paywall is in the wrong place"](https://www.tiktok.com/@colintam._/video/7681414139545259294), Colin Tam, 2026-09-03, 35 s | creator captions | Restates Adapty correctly: ~half of purchases on day 1 (A11), onboarding paywalls with a trial convert ~50% better than in-app ones (A18: 1.35% vs 0.89%). Adapty's other report says ~4x (P2). No own data. |
| V26 | [TikTok: "People sign up but don't pay"](https://www.tiktok.com/@chris.buildgreatproducts/video/7686136634886163744), Chris Builds With AI, 2026-09-16, 2 min | creator captions | Opinion + RevenueCat restatement (10.7%, 3-day day-0 cancellations). Put the paywall right after a manufactured "aha" win at the end of onboarding (peak-end rule), not at the start "at an emotional low". No own data. |
| V27 | [We Studied 2,995 Paywalls. Here's What Actually Converts.](https://www.youtube.com/watch?v=9ypqs_2fAl8), Mobbin, 2026-07-09, 12.5 min | auto (YouTube .vtt; watch.sh's srt conversion failed, converted by hand) | `vendor` (Mobbin), case studies from public sources. **Opal**: selling the outcome before the paywall ("get 8 years of your life back") took **trial sign-ups 7% -> 17%**. **Blinkist**: step-by-step trial timeline -> more trials, fewer "tricked" complaints, more push opt-ins. **Tipstop**: clearer trial + discount badge, same offer -> **direct conversions ~3x**. **Slopes** "pay ramp" (single "Redeem your free week" action instead of a paywall): **+25% trial starts**. **Outsider**: requiring a card for the trial halved sign-ups but **5x conversion, >2x paying customers**. **Headspace** tested 7/14/30-day trials: **14-day on the annual plan won**. Moonly: trial only on annual. Superwall designer: default to yearly + one other plan (2 visible, more behind "view all plans"); "no commitment, cancel anytime" helps; on close, offer the monthly plan, not a deep discount ("to stay compliant, offer a longer trial instead"). Spin-the-wheel works for weekly-revenue maximizers but erodes trust; Apple rejecting trial toggles since early 2026. |
| V28 | [A Simple Alarm App Makes $40,000 Every Month](https://www.youtube.com/watch?v=MSnsEAasFSM), Muhammad Haris, 2026-07-09, 3 min | none on YouTube; local Whisper (small) | Secondary. **Erly** again (see V18; frames show its store page "Erly: Wake Up Early"): Sensor Tower estimate ~**60k downloads and ~$40k revenue last month**. What users pay for: wake-up verification, daily streaks, accountability, challenges, progress tracking: "they are buying better mornings", not an alarm. Subscription (weekly/monthly/yearly per the video). Sensor Tower estimates are rough (findings #24). |
| V29 | [TikTok: "Comment where you would add your rating prompt"](https://www.tiktok.com/@nels_ysng/video/7693276196070526230), Nelson, 2026-10-05, 40 s | creator captions | His app had 3 ratings, which he believes costs "half my downloads" (no data). Moved the prompt to after onboarding, only from the 2nd open, behind a custom modal that **can't be closed** until the native prompt shows. That forcing modal conflicts with 5.6.1 / HIG (RR3-RR4): example of what not to copy. |
| V30 | [TikTok: "Your App Store review prompt might never show up"](https://www.tiktok.com/@martinlasek/video/7695481936990489888), Martin Lasek, 2026-10-11, 1.7 min | creator captions | `promo` (sells WishKit). Users can turn off all rating prompts in Settings > App Store; 3 shows per 365 days; `requestReview` gives no callback; never behind a button; use the `action=write-review` link for a "Rate us" button (all match RR1). Adds an in-app feedback board so unhappy users write to you instead of a 1-star. |
| V31 | [TikTok: "Your app's name might be the most underrated growth lever"](https://www.tiktok.com/@mutazdotdev/video/7706488478489513222), Its Mutaz, 2026-11-10, 22 s | creator captions | Claim from a Reddit post, citing Apple's new Ads Platform API: name "keywords - Brand" ranks better than "Brand: keywords". No data shown; untested. |
| V32 | [TikTok: "Test your paywalls and pricing"](https://www.tiktok.com/@yoniman.mp4/video/7552399995538918711), Yoni Smolyar, 2025-09-21, 1.4 min | creator captions | Old paywall $30/yr or $4/wk: ~12% of paywall viewers paid. New: one plan, **$60/yr with a 7-day free trial**: **~18%** after 5-6 days (he says premature). Doubling the annual price and adding a trial raised conversion in this one app. |
| V33 | [TikTok: "Apple Search Ads are key for indie iOS devs"](https://www.tiktok.com/@the_ylevanon/video/7602900599566290189), ylevanon, 2026-02-04, 35 s | creator captions | Use an Apple Ads Advanced account as a free keyword-popularity tool (matches findings #13). |
| V34 | [TikTok: "Abandonment paywall"](https://www.tiktok.com/@bymarcoperez/video/7688079625204878605), Marco Pérez, 2026-09-21, 1.1 min | creator captions | Shown after a user opens the Apple purchase sheet and cancels (highest intent): reduced one-time yearly or lifetime offer, or a cheap weekly. Live and approved in his 3 apps (latest approved 2026-09). No numbers. Contrasts with V13's report of stricter exit-offer enforcement: approval varies by design. |
| V35 | [What Happens When You Show 2 Paywalls? (Result)](https://www.youtube.com/watch?v=hs_hZS__hvA), App Masters (Steve P. Young), 2026-09-15, 7.9 min | none on YouTube; local Whisper (small) transcript + contact sheet | `promo` (agency pitch at the end; the app is a team member's photo cleaner). Onboarding with 2 paywalls: first a soft paywall, no trial, X after a 3 s delay, slightly cheaper weekly; then 3 trial-explainer screens ("set a reminder", timeline); then a second paywall labelled "Hard Paywall" with a 3-day trial on weekly plus star-rating social proof. Plans on frames: $4.99 weekly, $24.99, $69.99 yearly. RevenueCat table on frames: May 8,894 new customers, start rate 2.4%, trial-to-paid 23.7%; June 6,709, 4.4%, 28.9%; July 4,621, 7.7%, 24.6% (he says "about 3%" for May; the frame says 2.4%). Says sales went from ~$1k (May) to ~$3k (July) on fewer downloads. One app, 3 months, no control group, and the first month mixed a trial change. "8 paywall views before diminishing returns" is a years-old remark he attributes to Superwall's co-founder, not data. Weekly with trial suits this cleaner app; he says put a trial on weekly, not yearly. |
| V36 | [We've Tested 100s of Paywalls. Here's What Actually Converts.](https://www.youtube.com/watch?v=vZXn_BSi5AE), App Masters (Steve P. Young), 2026-08-18, 17.9 min | none on YouTube; local Whisper (small) transcript + contact sheet | `promo` (agency, client cases without names). Each number tied to its test: (1) **Hard paywall on a bought app** (onboarding + price rise + hard paywall, no new features): revenue "from 1 to 2,000" up to "8 to 10,000" (units unclear); **adding an X halved revenue**: trial-to-paid unchanged, trial-start rate halved. It also drew **1-star reviews** from users used to the free app (frame: a 1-star review titled "Scam Pay Model"). (2) Slide "when to test a hard paywall": paid traffic; downloads but no sales; an aggressive launch, especially Health & Fitness. Variant: show the X only to users who answered "App Store search" in an attribution question, hide it for Meta-ad users (a Superwall user's tweet, no number). (3) **Explain the trial** in 3 screens before the paywall: +56% trial activations in one of their apps; Blinkist's timeline +23% (2021); the same 3-screen pattern copied into another app did worse, so the wording matters. (4) Longer scrolling paywall (plans above the fold, then benefits, reviews, CTA): frames label tests +65% and "12x more revenue" (not explained in the audio); an old case $200 -> $1,000 at 15 downloads/day; an emoji app +50% sales. (5) Video on the paywall (a friend's app): conversion 3.5% graphics -> 4.7% real person -> 6.8% video, soft paywall; the frames show a "Free Trial Enabled" toggle on those screens, which Apple restricts since Jan 2026 (section 3), so don't copy the layout. (6) **Offer**: $9.99/year shown with a $1.99/month anchor beat $9.99/year alone by **1.5x sales** (removing the unbought monthly tanked sales); 2-3 plans; he says monthly "generally is not as good as you'd imagine". Moving the trial from 7-day yearly to **3-day weekly** ($49.99/yr, $6.99/wk) gave **3x sales** on similar downloads (an app with trial starts but few conversions). (7) CTA: "Continue" beat "Subscribe" and "Start free trial" on iOS; for a lifetime plan, "Unlock lifetime insights" won. (8) **Paywall before a mandatory sign-up** (fitness app, hard paywall): paywall views 40% -> 94% (60% dropped at sign-up), trial activations +190%, **sales +52%**; Calm asks for sign-in only after the trial starts. All single client cases, no sample sizes. |

### 2. Reports

#### RevenueCat, State of Subscription Apps 2026 (SOSA 2026)
Source: [revenuecat.com/state-of-subscription-apps](https://www.revenuecat.com/state-of-subscription-apps), read
2026-11-20 from the page text. Sample: 115,000+ apps, $16B revenue, 1B+ transactions, 2025 data. All medians.
Refund rate = share of paid subscriptions refunded in their first billing period. Retention = subscription level.

| ID | Metric | Number |
|---|---|---|
| R1 | Day-35 download-to-paid, hard paywall vs freemium | **10.7% vs 2.1%** median (hard: floor 4.2%, top quartile >20%, top 10% 38.7%; freemium 0.3-8.2%). Health & Fitness overall 2.9%. RevenueCat calls the gap partly selection. |
| R2 | Revenue per install, hard paywall vs freemium | D14 **$2.32 vs $0.27**; D60 $3.09 vs $0.38. All apps D14 $0.23. Health & Fitness D14 $0.48, D60 $0.66. |
| R3 | Year-1 retention, hard paywall vs freemium | annual 27% vs 28%; monthly 9% vs 8%; weekly ~1-2% both. "Access method is a conversion choice, not a retention strategy." |
| R4 | Refund rate, hard paywall vs freemium | **2.5% vs 2.9%** median, max ~9% both ("probably noise"). By category 2.5% (Travel) to 4.7% (Productivity), most 3-4%. By price: low 2.7%, mid 3.9%, high 4.5%. North America 3.4%, IN/SEA 7.7%. |
| R5 | Trial-to-paid by trial length | **<=4 days 25.5%**, **5-9 days 37.4%**, 10-16 days 35.4%, 17-32 days 42.5% (medians). Health & Fitness trial-to-paid 37.7% (top quartile 51.4%). |
| R6 | Trial length in use | <=4 days 46.5% of trials (up from 42.1%), 5-9 days 39.9%. Health & Fitness: 54% use 5-9 days, lowest share of <=4. |
| R7 | Trial cancellations on day 0 | 3-day trials 55.4%, 7-day 39.8%, 14-day 35.7%, 30-day 31.1%. 84% of 3-day and 64% of 7-day cancellations happen within day 0-1. |
| R8 | When trials start | **Health & Fitness 82.1% on day 0**; most categories 80-89%; after day 3 under 5% per category. |
| R9 | When people pay | 50.6% of conversions on day 0. Hard paywall: spike on day 4-7 (25.7%, 7-day trials ending). Social & Lifestyle 24-25% convert after week 6. |
| R10 | Trial strategy by category | Social & Lifestyle: **43.6% no trial** (highest; only category where no-trial beats mixed). Health & Fitness: 59% mixed, 18.3% no trial. |
| R11 | Download-to-trial (D30) | Health & Fitness 6.9% (top performers >23%); North America 7.1%. High-priced apps ~2x low-priced (8.9% vs 4.4%). |
| R12 | Download-to-paid by price tier | high 2.8%, mid 2.0%, low 1.4%. |
| R13 | Median prices | weekly $5.99 (most common $5), monthly $10 (most common $10), yearly $34.80 (most common $30, up from $31.60). North America monthly $9.99, yearly $39.99. **Health & Fitness: weekly $4.99, monthly $9.99, yearly $39.94.** Yearly concentrates at $29.99 or $39.99 in 8 of 11 categories. |
| R14 | Plan mix (units) | overall 42% monthly, 34% yearly; North America 36% monthly / 40% yearly. Weekly share by category 4-47%, Social highest, Health & Fitness lowest. Annual share fell 41.4% -> 33.6% YoY. (The page contradicts itself on Health & Fitness "68%" annual vs monthly; use revenue share below.) |
| R15 | Revenue share by plan | Health & Fitness **59% of revenue from annual**. Weekly rarely >30% of category revenue except Gaming. Annual ~2x RPI of monthly, ~5x of weekly. |
| R16 | 6-month retention, weekly vs monthly | monthly median 14-26%, weekly 3-6% (summary bullet) / 5-15% (chart bullet). Social & Lifestyle lags (11% weekly / 24% monthly). |
| R17 | Year-1 retention by plan | yearly 28% (was 31%), monthly 8%, weekly 1.2%. Yearly by price: low 36%, mid 26%, high 23%. Social & Lifestyle annual ~25%. |
| R18 | First renewal | weekly 1st renewal 35-58% (Social & Lifestyle lowest, 35%); monthly 53-61% (Social & Lifestyle 42%); annual 23-40%. Renewal 1 is the main drop. Higher-priced annual loses more at renewal 1 (37% vs 24% for low price). |
| R19 | Paywall layout norms | 41-60% of paywalls show 2 plans (Health & Fitness 60%); annual appears on 28-44%; highlighted plan 74.5%; free-trial messaging 54%; countdown timers 1.4%. Only 9.3% of apps use intro offers (Health & Fitness 14%); median intro discount -50%. |
| R20 | Paid intro offers | Expert commentary in the report: paid intros ($0.99 first month, discounted first week) increasingly replace free trials, "often convert at higher quality". Rise (web): discounted first month beat a free trial. Qualitative, no sample. |
| R21 | Trust on the paywall | Duolingo (cited in report): a timeline of what happens during the trial, when you're charged and how refunds work raised conversions more than harder selling. One expert: loss-prevention framing took freemium conversion 0.4% -> 4.5% (single case). |
| R22 | Time to $1K/month | Social & Lifestyle median 45 days (from first revenue). |

#### Adapty, State of In-App Subscriptions 2026
Source: [adapty.io/state-of-in-app-subscriptions-report](https://adapty.io/state-of-in-app-subscriptions-report/),
read 2026-11-20; chart values taken from the data embedded in the page. Sample: 16,000+ apps, $3B revenue, 2023-2025.
Conversion benchmarks = average of per-app rates. Install-to-trial is one number per category (repeated across plans).

| ID | Metric | All apps | Lifestyle | Health & Fitness |
|---|---|---|---|---|
| A1 | Install -> trial (trial cohort) | 11.2% (NA 14.5%) | 8.4% | 9.5% |
| A2 | Trial -> paid, weekly / monthly / annual | 27.8% / 45.0% / 32.1% | **23.2% / 41.8% / 32.0%** | 42.2% / 55.6% / 36.0% |
| A3 | Install -> paid, direct (no trial) cohort | 4.9% | 5.0% | 7.4% |
| A4 | Refunded share of revenue, trial / no trial | 3.7% / 3.1% | **3.4% / 2.7%** | 4.9% / 2.7% |
| A5 | 1st renewal, weekly: trial / direct | 59.2% / 37.0% | 50.9% / 35.0% | 67.7% / 50.6% |
| A6 | 1st renewal, annual: trial / direct | 19.2% / 17.7% | 12.9% / 16.6% | 18.0% / 14.0% |
| A7 | Share of apps offering a trial (2025) | 71% | **57% (43% no trial)** | 77% |
| A8 | Revenue share by plan (2025): weekly / monthly / annual / one-time | 55.5% / 11.7% / 22.5% / 10.3% | 29.8% / 28.8% / 15.2% / **26.3%** | 12.3% / 17.2% / **60.6%** / 10.0% |
| A9 | Median price, global (North America): weekly / monthly / annual | $7.48 ($7.29) / $12.99 ($12.99) / $38.42 ($39.99) | $9.48 ($9.99) / $24.10* ($29.99*) / $39.99 ($39.99) | $6.99 ($6.99) / $7.99 ($9.99) / $29.99 ($29.99) |
| A10 | Trial starts on day 0 | 89.4% | 88.6% | 86.1% |
| A11 | Purchases on day 0 / day 1-3 / day 4-7 | 44.5% / 29.0% / 9.7% | 42.7% / 31.6% / 5.2% | 31.9% / 21.7% / 28.1% |
| A12 | Revenue share of top 10% apps | 94.5% | **97.9%** (most concentrated) | 92.6% |
| A13 | Median one-year install LTV (revenue per install over 12 months) | - | **$0.70** | $1.21 (highest) |
| A14 | Trial vs direct buyer value | - | trial converts worth **21% less** than direct buyers (Sven Jurgens, quoting the data) | trials raise LTV on annual |

\* Lifestyle monthly median looks driven by a few high-priced apps; do not use it as a price anchor.

Other Adapty numbers: 58% of new apps earn under $1K in their first year, 8% pass $100K; newer apps' median monthly
revenue is 22% lower than a year earlier while launches grew 31%. Weekly plans convert 2-7x better than annual at
install (all apps, high-price weekly install-to-trial 9.9% vs annual 3.4%). Higher-priced weekly tiers retain 12%
better at first renewal. Hannah Parvaz (Aperture): 77% of people never return after day 1; a paywall right after a
moment of progress converts better than one before any progress (expert opinion).

More from the same Adapty data (Adapty blog posts on it, [high-performing paywall 2026](https://adapty.io/blog/high-performing-paywall-2026/),
2026-03-13; [Lifestyle benchmarks](https://adapty.io/blog/lifestyle-app-subscription-benchmarks/), 2026-04-09):

| ID | Metric | Number |
|---|---|---|
| A15 | Hard vs soft paywall | **hard: 21% higher LTV; soft: ~50% better conversion**; hard-paywall payers spend 20-33% more than the median. |
| A16 | Trial vs direct, 12-month LTV by category | Utilities +85.1% for trials, Health & Fitness +63.6%, Education +50.4%, Productivity -13.7%, **Lifestyle -21.2% (direct buyers worth more, the largest gap)**. Adapty's own conclusion for Lifestyle: test hard paywall, direct purchase, no trial. |
| A17 | Best and worst setups by 1-year LTV | weekly + 3-day trial best (1.5x average; adding a trial to weekly: $7.40 -> $54.50); annual with no trial worst. (Per-payer LTV; RevenueCat R15 ranks annual first per install. Different metrics.) |
| A18 | Placement | onboarding paywall with a trial converts **1.35% vs 0.89% in-app (~1.5x)**; without trial 0.82% vs 0.76%; the best placement x trial combination. (State of Paywalls' P2 measures ~4x on a different sample: two Adapty figures, same direction.) In-app paywalls convert 45% better than web paywalls (1.60% vs 1.10%); in-app LTV $40.10 vs web $35.80. |
| A19 | After the onboarding paywall is closed | a 24-hour welcome discount shown only to non-converters: typically +10-15% ARPU (Adapty's "expected impact", not a measured median). |
| A20 | Testing | apps that test continuously earn "up to 40x" more; top testers run 14.7 experiments on average (correlation, not cause). |

The Lifestyle post also claims direct install-to-paid "reaches 18-38% in Lifestyle"; this does not match A3 (5.0%)
and looks like a top-performer range. Not used.

A second refund metric in the same data, share of paid users refunded (`paid_to_refund_rate`), is far higher
(Lifestyle trial annual 16.6%, all-apps trial weekly 8.3%) and does not match the revenue share above; meaning
unclear, not used for decisions.

#### Adapty, State of Paywalls 2026 (paywall-level data)
Source: [adapty.io/state-of-paywalls-2026](https://adapty.io/state-of-paywalls-2026/) (FAQ, ungated) and Adapty's
own write-up of it, [paywall-optimization-tests](https://adapty.io/blog/paywall-optimization-tests/) (2026-11-01).
Sample: 78,000+ paywalls, 30,000+ App Store apps, Oct 2025 - Sep 2026; plus 100 top-app paywalls from Mobbin
(patterns only, no effect measured). The full report is behind a form (not filled in).

| ID | Metric | Number |
|---|---|---|
| P1 | Paywall view -> paid within 30 days (median) | **US 2.75%**, Europe 1.38%. US fell 14% since FY24, Europe rose 18%. |
| P2 | **Onboarding paywall vs later paywall** | **0.85% vs 0.23%** of views convert to paid (~4x; $170 vs $40 per 1,000 views). 93% of first purchases on install day; 60% of buyers buy on the first paywall view (Health & Fitness only 40%). |
| P3 | Later paywalls still matter | 7 in 10 paywall views happen after the first session and bring **38% of revenue**; **Lifestyle and Utilities: 48%** of revenue starts after the first session. |
| P4 | **Hard (no close button) vs soft, same app** | hard: **4.7%** of viewers start a trial vs 3.2% (+48%); soft: more direct purchases, 0.75% vs 0.50% (-33% for hard). Trials + purchases combined: hard wins in **57% of apps**. Only 11% of apps use one. |
| P5 | Trial-to-paid (median) | US 26.2%, MEA 15.1%; Health & Fitness highest in every region (33.3% US). |
| P6 | Trial length | 79% of trial starts are 1-3 days. **3-day trials do better on weekly, 7-day on monthly and annual.** Longer trials: fewer day-1 cancellations. Health & Fitness: 55% of trials run 4-7 days. |
| P7 | Trial cancellations | 32% within 1 hour, 44% within 24 h (Europe 55%, US 40%). |
| P8 | What wins A/B tests (share of tests that raised LTV) | localization 62%, trial 60%, plan duration 59%, adding products 53%, **visual/copy only 35%**. Price tests: 46% raise LTV, only 28% raise conversion. |
| P9 | Biggest lifts in winning tests | annual pre-selected with the trial on it: **+25-40% ARPU**; trial-timeline explainer: +12-36%; onboarding personalization: +13-35%; social proof: +10-30% conversion; lifetime plan next to annual: +10-15% revenue. Winning tests only. |
| P10 | Pre-selection | 90% of buyers keep a pre-selected weekly plan, 46% keep a pre-selected annual; both convert about the same. 43% of paywalls pre-select annual (Health & Fitness 63%). |
| P11 | Second offer after close | only 4% of apps show one; converts at 0.88x the main paywall and beats it in 45% of those apps; typical discount 38%. Revenue over 6 months vs full price: <=30% off keeps 90%, 31-60% off 70%, >60% off 46%. |
| P12 | Trial timeline / personal headline | only 24% of trial paywalls show a timeline; 2% of headlines use onboarding answers ("We'll help you reach 70 kg by April 7"). |
| P13 | Paywall norms (100 top apps) | 62% show 2 plans, 67% pre-select annual, 83% mention the trial on the button, 68% "cancel anytime", 27% social proof, 4% show annual per week. |
| P14 | Prices (median) | weekly ~$6.99 (US), annual $39.99 (US), $30.11 (LATAM); Europe $8.06/wk, $11.55/mo, $40.88/yr incl. VAT. Health & Fitness cheapest weekly in every region. Lifetime: 14% of apps, ~1.3x annual. |
| P15 | Test sample size | ~**200 subscriptions per variant** before a result can be trusted. |

### 3. Apple Guideline 3.1.2 checklist

Primary sources read 2026-11-20: [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
(last updated 2026-10-16), [Auto-renewable subscriptions](https://developer.apple.com/app-store/subscriptions/),
Schedule 2 section 3.8 of the Developer Program License Agreement (v127, 2026-10-13, [PDF](https://developer.apple.com/support/downloads/terms/schedules/Schedule-2-and-3-English-UK.pdf)).
Rejection reports: 39 posts in our Reddit corpus mention "3.1.2" (2025-10 to 2026-11), read the relevant ones.

**What Apple's text requires**
1. **Ongoing value** (3.1.2(a)): an auto-renewable subscription "must provide ongoing value", period at least 7 days,
   available on all the user's devices. Apple rejected a game that sold a finite set of levels by subscription:
   "only appropriate for services that provide dynamic, ongoing value" ([r/iosapps 1r5mpst](https://www.reddit.com/r/iosapps/comments/1r5mpst/)).
   *Alarm risk:* a fixed list of CEO wake times could read as finite content. The paywall and review notes must name
   the recurring value (new figures added regularly, daily routine/streak features, ongoing alarm features).
2. **Sign-up screen must show** (subscriptions page): subscription name and duration, what you get in that period;
   **full renewal price, clear and prominent, localized**; a way to **restore purchases**. Links to **Terms of Use
   and Privacy Policy** in the app and in the App Store metadata.
3. **Billed amount is the most prominent price** (subscriptions page): per-month or per-week breakdowns and "save X%"
   must be smaller and subordinate.
4. **Free trial**: state how long it lasts and the price billed after it (subscriptions page). The intro offer must
   exist in App Store Connect (Free, 1 week, new subscribers) if the paywall advertises it.
5. Schedule 2 §3.8(b): disclose "clearly and conspicuously" title, length, price (and price per unit if appropriate);
   Privacy Policy and Terms links accessible in the app.
6. No bait-and-switch or tricking users into a subscription (3.1.2(a)); Code of Conduct 5.6: no tricking users into
   unwanted purchases, no manipulative practices. 2.3.1: no false price in marketing.
7. Users must get what they paid for without extra tasks (sharing, check-ins) (3.1.2(a)).
8. Taking away functionality existing users already have is a risk when a free app adds a subscription (3.1.2(a):
   don't take away what they paid for; dev report [1swhk7d](https://www.reddit.com/r/iosdev/comments/1swhk7d/) added
   "all v1.3 features remain free" to notes and listing). 1.0 is free, so 1.1's hard paywall must not lock existing
   1.0 users out of what they had.

**What gets apps rejected in 2025-2026 (dev reports in the corpus)**
- **Missing Terms of Use (EULA) link in the App Store description** is the single most common 3.1.2 rejection:
  [1oqsber](https://www.reddit.com/r/iosdev/comments/1oqsber/), [1r927b3](https://www.reddit.com/r/iosdev/comments/1r927b3/),
  [1t5twlg](https://www.reddit.com/r/iOSProgramming/comments/1t5twlg/), [1tb6wkk](https://www.reddit.com/r/iosdev/comments/1tb6wkk/),
  [1vjm52v](https://www.reddit.com/r/iOSProgramming/comments/1vjm52v/), [1w5oc4r](https://www.reddit.com/r/AppBusiness/comments/1w5oc4r/),
  [1wbkk2w](https://www.reddit.com/r/iOSProgramming/comments/1wbkk2w/), [1wcdvzm](https://www.reddit.com/r/AppBusiness/comments/1wcdvzm/) (8 reports).
  Fix: a "Subscription details" block at the bottom of the description with title, length, price, the standard
  Apple EULA link and the privacy link. Often fixable by reply, without a new build.
- **Terms/Privacy links missing on the paywall itself** (in Settings is not enough): 3 apps in [1s2e3lj](https://www.reddit.com/r/iOSProgramming/comments/1s2e3lj/).
- **Trial or intro price more prominent than the billed amount**, e.g. a big "Try for Free" CTA with the price in
  small print: [1r5mpst](https://www.reddit.com/r/iosapps/comments/1r5mpst/), [1s8xasy](https://www.reddit.com/r/iosdev/comments/1s8xasy/),
  [1vlotgd](https://www.reddit.com/r/iOSProgramming/comments/1vlotgd/), [1tb6wkk](https://www.reddit.com/r/iosdev/comments/1tb6wkk/).
  Apple's rejection text: other pricing elements "must be displayed in a subordinate position and size to the total
  billed amount" (font, size, color, location).
- **Post-trial price not next to the button**: fixed by one line directly above the CTA, "After your 7-day free trial,
  [price]/year. Auto-renews unless cancelled. Cancel anytime." ([1tzd3s9](https://www.reddit.com/r/iOSProgramming/comments/1tzd3s9/),
  [1ty90k7](https://www.reddit.com/r/iosdev/comments/1ty90k7/)).
- **Per-month price shown larger than the billed annual amount** ([1wbkk2w](https://www.reddit.com/r/iOSProgramming/comments/1wbkk2w/);
  a 2026-09 PSA title says the same, post removed).
- **Toggle paywalls** (switch between annual-no-trial and weekly-with-trial) mass-rejected since mid-January 2026,
  even on updates of previously approved apps ([1rd7bv6](https://www.reddit.com/r/iosdev/comments/1rd7bv6/), an
  Adapty employee, disclosed; [1s3dcim](https://www.reddit.com/r/iOSProgramming/comments/1s3dcim/)).
- **IAP not attached to the version / not loading for the reviewer** (often on iPad, Paid Apps Agreement not signed):
  greyed-out buy button = 2.1 rejection ([1q7buzi](https://www.reddit.com/r/iosdev/comments/1q7buzi/), [1t5twlg](https://www.reddit.com/r/iOSProgramming/comments/1t5twlg/), [1s2e3lj](https://www.reddit.com/r/iOSProgramming/comments/1s2e3lj/)).
- **"Benefits aren't clear"**: rejected 3 times while the paywall said "Record unlimited trips and unlock HUD"
  ([1r109mz](https://www.reddit.com/r/iosdev/comments/1r109mz/)). Name concrete things you get.
- **Hard paywall rejected under 5.6** as manipulating users into unwanted purchases, even with a close arrow added
  ([1s553co](https://www.reddit.com/r/iosapps/comments/1s553co/), 2026-03, details not given). Rare: hard paywalls
  are common in top charts (Cal AI) and 11% of apps use one (P4), but it shows reviewers judge the whole flow.
- **Price words in screenshots** ("Free", plan prices) flagged under 2.3.7 ([1wcdvzm](https://www.reddit.com/r/AppBusiness/comments/1wcdvzm/),
  [1xeq4zr](https://www.reddit.com/r/AppStoreOptimization/comments/1xeq4zr/)). Keep prices out of store screenshots.

**Checklist for the 1.1 paywall** (each line maps to a rule or report above)
- [ ] Visible close (X) control on the paywall (refund risk: V1, V13). Where it leads is a product call (section 4, rec 2).
- [ ] Billed amount ("$29.99/year") is the largest price on screen; per-week figure smaller, below it.
- [ ] One line right above the button: trial length, price after it, auto-renews, cancel anytime.
- [ ] Button text may mention the trial but must not out-shout the price; no toggles.
- [ ] Plan name, duration and concrete benefits listed (alarm-specific, recurring).
- [ ] Restore Purchases, Terms of Use, Privacy Policy links on the paywall.
- [ ] Description ends with a subscription-details block + Apple standard EULA link + privacy link.
- [ ] Intro offer configured in App Store Connect to match the paywall exactly; IAPs attached to the version;
      tested on iPad; Paid Apps Agreement active.
- [ ] Review notes: what the subscription gives on an ongoing basis; how 1.0 users are treated.
- [ ] No prices or "Free" in screenshots.

### 3b. Rating prompt: Apple's rules vs what devs report

Primary sources read 2026-11-20: [RequestReviewAction](https://developer.apple.com/documentation/storekit/requestreviewaction),
[Requesting App Store reviews](https://developer.apple.com/documentation/storekit/requesting-app-store-reviews),
[HIG: Ratings and reviews](https://developer.apple.com/design/human-interface-guidelines/ratings-and-reviews), guideline 5.6.1.

| ID | Source | What it says |
|---|---|---|
| RR1 | Apple StoreKit docs | The system shows the prompt **at most 3 times in 365 days** per person (if they haven't rated); if they have rated, only for a new version and after 365 days. The call may show nothing: **don't call it from a button tap**. Never shows in TestFlight; always shows in development builds. A persistent "Rate" link can use the product page URL with `action=write-review`. |
| RR2 | Apple sample code | Ask at the end of a completed task, not on launch; their example waits for 4 completed tasks and a few seconds on the "done" screen, once per app version. |
| RR3 | Apple HIG | "Avoid asking for a rating on first launch **or during onboarding**"; people may leave more negative feedback. At least a week or two between asks. |
| RR4 | Guideline 5.6.1 | Use the provided API; Apple "will disallow custom review prompts". (A custom "Enjoying the app?" screen that sends unhappy users to a form and happy ones to the native prompt is common, [1vndurc](https://www.reddit.com/r/iOSProgramming/comments/1vndurc/), but sits in a gray zone.) |
| RR5 | V11 (agency, one Utilities app, 2022-23, numbers read from frames) | Native prompt right after trial start in onboarding: ratings per download 1.39% -> 4.52%, average new rating 4.27 -> 4.54. |
| RR6 | Corpus [1s5e5a9](https://www.reddit.com/r/AppBusiness/comments/1s5e5a9/) (motivation app with historical figures, 2026-03) | Rating ask inside a personalized onboarding, after an emotional moment and only for users who lingered on screens: **50 -> 300+ ratings a month**, average stayed >4.6. Asking after the first quote flopped (too early). |
| RR7 | Corpus [1rw06ir](https://www.reddit.com/r/AppBusiness/comments/1rw06ir/) | onboarding -> rating prompt -> hard paywall: went from ~0.03% of users rating to "actually getting ratings"; long-term effect unknown. |
| RR8 | Corpus [1rvc8d2](https://www.reddit.com/r/iosdev/comments/1rvc8d2/) | Moving the prompt from "after 3 sessions / after onboarding" to right after a completed positive action took the average from **3.2 to 4.1**. |
| RR9 | V9 (Lyttle) | Cal AI and Gen Z Bible both ask inside onboarding, before the paywall; he warns it brings some 1-star reviews. |

Reading: devs who ask during onboarding get many more ratings (RR5-RR7, all anecdotes, n=3), against Apple's own
design advice (RR3). The common ground: ask right after a positive moment the user just completed. For an alarm app
the clean positive moment is **the morning after: the first alarm the user woke up to and dismissed**, which also
satisfies Apple's advice.

### 4. What this means for a hard-paywall alarm app

**Deliberate overrides of the 1.1 brief's fallback** (brief: annual with 3-day trial + weekly, hard paywall):
(a) **7-day trial on annual, not 3-day** (R5, R7, P6, V27); (b) **monthly without trial instead of weekly** (R17,
R18, V2, V18); (c) **a visible X leading to a browse-only app**, alarms still paywalled (V1, V13, P3). Each is argued
below.

Each recommendation cites the evidence rows above. "Anecdote" = one app; vendor rows are survivor-biased.
At our volume (findings #9: ~1 download/month on 1.0) no A/B test is readable: Adapty puts it at ~200
subscriptions per variant (P15), Sub Club at 100+ new users/day for bold changes only (V16). So 1.1 should ship
the evidence-backed default below and use PostHog funnels (drop-off per screen) rather than experiments.

**Paywall model**
1. **No free tier for setting alarms, paywall at the end of the onboarding quiz.** Hard paywall (no free tier) converts
   ~5x freemium at the median (R1: 10.7% vs 2.1%), ~8-9x revenue per install (R2), same year-1 retention (R3), no
   more refunds (R4), +21% LTV vs soft (A15). Onboarding paywalls convert ~1.5x (A18) to ~4x (P2) better than later ones and 82-89% of trials
   start on day 0 (R8, A10). Indie cases: Puff Count $3k -> $14k MRR in one month after going hard (V22), Lyttle's
   paywall-after-onboarding (V8), Life360 keeps an onboarding paywall even as freemium (V14).
2. **But keep a visible close (X), and let it lead into a browse-only app where every "Set alarm" opens the paywall
   again.** Definitions: this is still "hard" in RevenueCat's sense (no free core use, R1) but "soft" in Adapty's
   P4 sense (the paywall can be closed). The case for the X: Bold Voice's no-X test raised refunds more than trial
   starts (V1), and Apple pauses payouts around a 10% refund rate (V13). The case against, to be honest about: in
   Adapty's same-app data the no-close paywall wins in 57% of apps, with 48% more trial starts but 33% fewer direct
   purchases (P4); and one hard paywall was rejected under 5.6 even with an arrow added (corpus 1s553co), so an X
   alone doesn't guarantee approval. One agency case: adding an X to a hard paywall halved revenue (trial starts
   halved, trial-to-paid unchanged, V36), but the same hard paywall drew 1-star "scam" reviews (V36): the browse-only
   app and an honest store description (rec 16) are what answer that complaint. Also: in Lifestyle 48% of revenue starts after the first session (P3) and
   core-action paywalls work (V8), which needs users inside the app. Browsing the figures for free also gives reviewers and users "what you get" (3.1.2(c)).
3. **Two plans visible: annual pre-selected with the free trial on it, plus monthly without a trial.** Annual: ~2x RPI
   of monthly, ~5x weekly (R15), annual-first layout +25-40% ARPU in winning tests (P9), +49.8% proceeds per user in
   V4 test 2; 2 plans is the norm (R19, P13). Monthly without trial: Natal +2000% monthly subs after removing its
   trial (V2, anecdote), Cal AI and Moonly put the trial only on annual (P9 text, V27). **Not weekly**: year-1
   retention ~1% (R17), Social & Lifestyle has the lowest weekly first renewal, 35% (R18); weekly + 3-day trial wins on
   per-payer LTV in Adapty's data (A17), and one agency app tripled sales moving its trial from 7-day yearly to 3-day
   weekly (V36, anecdote), so it is the first thing to test once there is traffic. Keep the monthly visible even if few
   buy it: as an anchor it made the yearly sell 1.5x better than yearly alone (V36).
4. **Price: $29.99/year and $9.99/month (US).** Closest comparable, the AlarmKit push-up alarm Erly: free trial then
   $29.99/yr or $9.99/mo, reported $50k MRR in month 4 (V18, secondary). Medians: yearly most common $30, $29.99 or
   $39.99 in 8 of 11 categories (R13); Health & Fitness yearly $29.99 (A9), $39.94 (R13); monthly $9.99 (R13).
   Higher prices convert installs better (R12) but refund more (R4) and lose more at renewal 1 (R18); start at $29.99,
   test $39.99 later (price tests raise LTV 46% of the time, P8; one indie doubled annual to $60 with a 7-day
   trial and paywall conversion rose 12% -> 18%, V32, anecdote).
5. **Trial: 7 days on the annual plan, not 3.** Trial-to-paid 37.4% for 5-9 days vs 25.5% for <=4 days (R5); 3-day
   trials lose 55% of their cancellations on day 0 (R7); Adapty: 7-day does better on annual, 3-day on weekly (P6);
   Health & Fitness mostly runs 4-7 day trials (P6, R6); Headspace's winner was 14 days on annual (V27). For an alarm
   app the value only shows on the next mornings, so a 3-day trial is ~2 alarms. Counter-evidence to keep in mind:
   in Lifestyle, direct buyers are worth 21% more than trial converts and 43% of apps skip trials (A16, A7, R10);
   that is why the monthly plan has no trial.

**Paywall screen (compliance and conversion together)**
6. **Trial timeline on or just before the paywall**: "Today: full access. Day 5: we remind you. Day 7: $29.99/year
   starts. Cancel anytime in Settings." Evidence: +12-36% ARPU in winning tests (P9), +20-40% trial starts (V5),
   purchase attempts 35% -> 70% (V23), Blinkist fewer complaints (V27), Duolingo (R21); only 24% of apps do it (P12).
   **Actually send the reminder** (local notification 2 days before the charge); Korea requires consent 30 days
   ahead for trials (V20), a sign of where regulation goes.
7. **Billed amount biggest; per-month breakdown small; one line above the button** with trial length, price after,
   auto-renew, cancel anytime (section 3). No toggle (section 3, V13, V27). "Try for free" in the button only if the
   price line is larger and next to it (corpus 1vlotgd, 1s8xasy).
8. **Headline uses the quiz answer** ("Wake at 5:30 like Tim Cook, starting Monday"). Personalized onboarding/paywall:
   +13-35% ARPU (P9), +36% ARPU persona-matched (V16), Yazio/Runna examples (P12); only 2% of apps do it.
9. **Skip a discount exit offer in 1.1.** It can work (P11: beats the main paywall in 45% of the 4% of apps that use
   one; A19 +10-15% ARPU), but Apple is stricter on exit offers in 2026 (V13), it needs volume to tune, and deep
   discounts keep only 46-70% of revenue (P11). If added later: <=30% off, once, or offer the monthly plan / a longer
   trial instead (V27). The strongest version seen is not a discount but a second chance: V35 shows a no-trial
   paywall first and a trial paywall after 3 explainer screens, start rate 2.4% -> 7.7% in 2 months (one app, no
   control, `promo`); worth a test in 1.2 once there are ~200 subscriptions per variant (P15).

**Onboarding quiz**
10. **6-10 screens to the paywall, aim for >=80% of installs reaching it** (V12); short beats exhaustive (V2: 10-15
    questions; V16: long surveys self-select). Pattern from the winners: why are you here -> a personal question
    (current wake time, goal wake time) -> walk through their own problem (V7) -> a personal result/plan (the "aha",
    V26, V27 Opal 7% -> 17%) -> social proof only if real -> paywall. No account sign-up (V12).
11. **No sign-up before the paywall** (the app has none; keep it that way: moving a mandatory sign-up after the paywall
    raised paywall views 40% -> 94% and sales +52% in V36). **Ask for the alarm permission after the paywall decision**, when setting the first alarm (brief); the first
    alarm the user sets is the product's first real value.

**Rating prompt**
12. **First request on the first app open after an alarm set in the app has fired** (AlarmKit may not report the
    dismissal itself, so "fired + user opened the app that morning" is the observable proxy; check what AlarmKit
    exposes), not in onboarding. The brief says the 3rd alarm, Apple's sample waits for 4 completions (RR2);
    pick the **2nd fired alarm**: most users never open an app a second time (V11: ~75%), so waiting for the 3rd-4th
    morning loses most of them, while the 1st morning may still be the novelty. Apple caps it at 3 per 365 days and advises against onboarding (RR1-RR3);
    a prompt after a completed positive action raised one app's average 3.2 -> 4.1 (RR8). Onboarding prompts do get
    more ratings (RR5-RR7, 3 anecdotes) but against Apple's HIG and with 1-star risk (V9). Add a permanent "Rate"
    row in Settings with `action=write-review` (RR1).

**Review and money hygiene**
13. **Make the subscription's ongoing value explicit** in the paywall copy and review notes (new figures added
    regularly, unlimited alarms, routines): 3.1.2(a) requires ongoing value and Apple rejected a finite-content
    subscription (section 3). Subscription alarm apps exist and sell exactly this: Erly's paid value is wake-up verification, streaks,
    accountability and progress tracking (V18, V28), so it is passable if stated and built.
14. **Grandfather 1.0 users** (don't lock alarms they already had): 3.1.2(a) on taking away paid-for functionality;
    V1's weather-app founder grandfathered free users when he went hard.
15. **Watch refunds from day 1**: benchmark median 2.5-3.4% (R4, A4); Apple pauses payouts near 10% (V13). Judge any
    change on net revenue after refunds, a few weeks later (V1).
16. **Description ends with a subscription-details block + Apple EULA link**: the most common 3.1.2 rejection in 2026
    dev reports (8 posts, section 3). No prices or "Free" in screenshots (2.3.7).

**Expectations and what actually limits revenue**
17. **Benchmarks say traffic, not the paywall, is our constraint.** At $0.48 (Health & Fitness median) to $2.32 (hard-paywall
    median) revenue per install by day 14 (R2), 30 downloads a month earn ~$15-70. Lifestyle install LTV $0.70/yr (A13),
    top 10% take 97.9% of Lifestyle revenue (A12), 58% of new apps earn <$1k in year one (Adapty). The comparables
    that made money had a distribution engine first: Erly paid creators for morning-routine POV videos at $2-3 CPM
    (V18), Cal AI's first $2k creator post gave ~1,000 downloads and ~100 payers (V24), "what feature looks good on
    camera" (V17). A CEO's 3:45 alarm going off on camera is that feature for us; any paid creator test needs
    Jakub's yes and a `ct=` campaign link.
18. **ASO: put extra English keywords in the Spanish (Mexico) localization**, which the US store also indexes, and
    chase several low-popularity long-tail terms (V15, agency claim; Apple's own list of which localizations each
    storefront indexes should be checked before relying on it).
19. **Category is a lever worth a decision**: on every benchmark row Health & Fitness beats Lifestyle (install LTV
    $1.21 vs $0.70, A13; trial-to-paid 36-56% vs 23-42%, A2; concentration 92.6% vs 97.9%, A12; trials add +63.6% LTV
    vs -21.2%, A16). Whether an alarm app fits Health & Fitness (sleep) is Apple's and Jakub's call; flagged, not
    decided here.

### 5. Coverage

| Source | Queries / method | Found | Blocked / notes |
|---|---|---|---|
| YouTube (yt-dlp search, 8 results each) | "RevenueCat Sub Club onboarding paywall", "Superwall paywall best practices", "Adapty webinar paywall", "hard paywall vs freemium subscription app", "quiz onboarding app paywall revenue", "how I made per month iOS app onboarding paywall", "Sub Club podcast trial length", "ASO app store optimization 2026 indie", "rating prompt app store reviews best time ask", "RevenueCat state of subscription apps 2026", "Superwall Jake Mor paywall", "Cal AI onboarding paywall breakdown", "alarm app subscription revenue", "weekly vs annual subscription app pricing" | ~25 relevant of 112 | rating-prompt and pricing queries returned mostly off-topic results |
| RevenueCat SOSA 2026 | full page text | all sections incl. retention, refunds | the web summarizer garbled numbers; raw page text used instead |
| Adapty 2026 report | page text + embedded chart data | category-level splits | charts are interactive; values read from the page's embedded data |
| TikTok (his Chrome, own tab, read-only, no login) | "app paywall onboarding revenue", "hard paywall app revenue trial", "how to get app store ratings indie app" | ~40 results seen, 14 queued, 12 written up (V12, V22-V26, V29-V34), watched via watch.sh (yt-dlp handles TikTok, creator captions) | web search with `site:tiktok.com` returned nothing useful; TikTok's own search worked |
| Adapty State of Paywalls 2026 | ungated FAQ + Adapty's own 2026-11-01 write-up | P1-P15 | full report behind a form (not filled in) |
| Adapty blog posts on SOIS 2026 | high-performing paywall, Lifestyle benchmarks (markdown endpoints) | A15-A20 | Lifestyle "18-38% direct conversion" claim inconsistent, not used |
| RevenueCat blog | "SOSA in 10 minutes" (2026-03-19) | 2025 -> 2026 comparisons (hard paywall 12.1% -> 10.7%, 3-day day-0 cancellations 51% -> 55%) | per-category SOSA URLs redirect to the main page (no separate category data) |
| Superwall | web search "Superwall paywall benchmarks 2026"; superwall.com | no annual report; data only in talks (V4, V5, V17, V27) | a "multi-page onboarding paywalls +37%" figure appears in search snippets, original page not found; not used |
| Apphud, Purchasely, Business of Apps | one web search each | no 2025-2026 benchmark report found | Business of Apps is a summarizer of the above; not used |
| Apple | App Review Guidelines (2026-10-16), Auto-renewable subscriptions page, Schedule 2 v127 PDF (2026-10-13), RequestReviewAction + Requesting reviews docs, HIG Ratings and reviews | section 3 + 3b | Schedule 2 "20251008" URL returned HTML; UK PDF read instead (same clause) |
| Reddit corpus (metrics host, read-only SQL) | posts containing "3.1.2" (39), "hard paywall" + "reject" (15), "requestReview" / "rating prompt" / "review prompt" (20) | ~25 posts read | 3 key posts removed by mods ([removed] bodies): 1uo5bwa, 1wsit17, 1qvkfmg; titles only |
| Videos without YouTube captions | 9ypqs_2fAl8 (Mobbin) had a .vtt that watch.sh failed to convert: converted by hand. hs_hZS__hvA, MSnsEAasFSM, vZXn_BSi5AE: local faster-whisper (small) | see V rows | whisper needs ~10 min per video on the Mac |

Video count: 36 watched. YouTube 24 (Sub Club / RevenueCat 6, Superwall 2 + 1 Superwall co-founder interview,
Adapty 2, Mobbin 1, indie devs 5, App Masters agency 4, explainer channels 3); TikTok 12. Caption sources: manual 4, YouTube
auto 17, local Whisper 3, TikTok creator captions 12. Long episodes (40-70 min) were searched for numbers and topic
words with the surrounding passages read in full. Contact sheets read for all videos except V2 (download
interrupted, talking-head podcast) and V21 (product update); full-size frames extracted for V4's A/B results; V11's
numbers were corrected from its frames. Two explainers (V18, V19) are auto-generated-looking slide videos: their
numbers are secondary.
