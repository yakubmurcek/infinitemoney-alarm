# Sleep Like CEO: Market Research

Updated 2026-09-30. Research dated as marked; facts about Sleep Like CEO checked against the code and App Store Connect.

> **Status (read this first)**
>
> - **What this is:** a market research pass from **2026-06-12**, written for a "$1,000 in June" goal. The competitor part was redone on **2026-08-12** in [`competitive-analysis-2026-06.md`](competitive-analysis-2026-06.md), which replaces the competitor table that used to be here.
> - **Still holds:** the category read (alarm apps sell function, sleep apps sell wind-down, nobody sells "borrow a real person's morning"), the advice to stay narrow, and "no paid ads at this size". The August refresh confirmed the white space as of 2026-08-12; it was not re-checked since.
> - **Expired:** the June $1,000 plan, the $2.99 premium pack and tip jar, the plan to merge the June feature branch, and every persona count it used (12, 16, 20). They are kept below under "June plan (expired)" for the thinking only.
> - **Our app as of 2026-09-30:** version 1.0 in App Review (Apple asked for more information on 2026-09-30; the reply went out the same day). Free, no in-app purchase. 10 people. Alarms can repeat daily. Not live yet.
> - **Current runbook:** [`execute-this.md`](execute-this.md).

---

## Sleep Like CEO 1.0 in one screen

Everything in this box was checked on 2026-09-29/30 against the code on `origin/dev` and App Store Connect.

| | |
|---|---|
| **Platform** | iPhone only, iOS 26+ (AlarmKit). Version 1.0, build 3, App ID 6817108927 |
| **Status** | In App Review. Not live. Store URL once approved: https://apps.apple.com/app/id6817108927 |
| **Price** | Free. No StoreKit, no in-app purchase, no tip jar, no ads, no subscription. Earns $0 as shipped |
| **Name / subtitle** | Sleep Like CEO / "Wake up on a CEO's schedule" |
| **Category** | Lifestyle |
| **Keywords** | alarm, wake up, morning routine, early riser, sleep schedule, bedtime, 5am, habits, productivity, alarm clock |
| **People (10, by wake time)** | Bob Iger 04:15 · Howard Schultz 04:30 · Anna Wintour 05:00 · Satya Nadella 05:30 · Richard Branson 05:45 · Sundar Pichai 06:30 · Bill Gates 07:00 · Jeff Bezos 07:00 · Elon Musk 07:00 · Mark Zuckerberg 08:00 |
| **Not in 1.0** | Tim Cook and Indra Nooyi were cut before review; they are planned for 1.0.1 after approval (ClickUp task). Goggins, Murakami, Huberman, Wahlberg, Kobe, Obama, Jocko, Toni Morrison and Steve Jobs were never in the app |
| **What it does** | 3-page onboarding, one alarm-permission prompt; list sorted by wake time with search; person screen with the wake time on a dial, sleep / wake / window stats, a short note on how they start the day and its source; "Wake at HH:MM" sets a real AlarmKit alarm that rings through silent mode and Focus; "Repeat every day" toggle (daily only); countdown ("Rings in 19h 41m"); Remove; ON / DAILY markers in the list; "Open Settings" button if permission was denied; "not affiliated" footer on every person |
| **Privacy** | No network requests, no analytics, no accounts. Two local settings saved |
| **Look** | Night-sky gradient. The accent colour follows the wake-hour bucket, not the person: violet before 04:00, rose before 05:30, amber before 07:00, peach from 07:00 (`App/NightTheme.swift`). Nobody in 1.0 wakes before 04:00, so the violet band is only used in onboarding now. Portrait code exists but there are no images, so everyone shows a moon badge |
| **Not built** | Streaks, wake journal, bedtime nudge, weekday picker, share card, premium pack, tip jar, widgets, wake counter, routine timeline, sunrise alarm, wake photo |
| **Old feature branch** | `origin/feat/community-and-habit-suite` (last commit 2026-06-05) is about 3.5 months stale and conflicts with `dev` in 9 files. It will not be merged. Per ClickUp, its wake-journal idea is parked until the app has users |

---

## TL;DR: what the June research found

**The category was wide open in June and still was on 2026-08-12.** June searches for `celebrity alarm`, `wake up like`, `CEO alarm`, `millionaire morning routine`, `5AM Club` and `Miracle Morning` found no app pairing a real person's schedule with a real alarm. The one near-competitor (The 5AM Club - 66 Days Challenge) has since been delisted (see competitive analysis §1.5).

**The white space:** identity + alarm + story. Alarmy owns mission alarms. Sleep Cycle and RISE own sleep tracking. Calm and Headspace own meditation. Nobody owns "borrow a real person's morning."

**What changed after June** (details in the competitive analysis):
- Erly (streaks + accountability) was missed in June. Streaks are not a moat.
- About ten mission-alarm clones launched June to August. Missions are not a differentiator.
- Our moat is the identity layer: the named person, their sourced schedule, and the sleep window that follows from it.

---

## Competitors

The June competitor table was replaced by the August refresh, which has more apps (Erly, Wayk, SuperAlarm, Unbed, the clone wave), live prices, and The 5AM Club marked delisted. Use **[`competitive-analysis-2026-06.md`](competitive-analysis-2026-06.md) §2 and §3**. RISE and Fabulous from the June table were not profiled in August.

### June lessons from competitors that still apply

- **Stay narrow.** Alarmy is feature-dense (243 MB, 32 languages in June). "Borrow one CEO's morning" is the advantage. Resist scope creep.
- **Nobody uses Calm as an alarm.** We are not competing on sleep content; we are the alarm those apps don't have.
- **Value on day one.** RISE needs many nights of data before its model works (June claim, not re-checked). Our value is immediate: pick a person, set an alarm, done.
- **Don't compete on data.** Compete on story.
- **Daily return is what keeps these apps alive** (Calm's "Daily" content, Sleep Cycle's smart alarm). In 1.0 the daily repeat alarm is our only daily touchpoint; there is no bedtime nudge.

---

## App Store listing

The June doc said "the current listing has nothing optimized" and proposed a subtitle `Wake as Tim Cook, Bezos, Jobs` and keywords with Tim Cook, Elon and Indra. That is superseded:
- The 1.0 listing is in the table above (subtitle "Wake up on a CEO's schedule", no person names in keywords).
- Tim Cook, Indra Nooyi and Steve Jobs are not in 1.0, so they don't belong in the listing.
- The 1.0 screenshots are 4 shots at 6.5" with no captions: onboarding, the list, Bob Iger's screen, Jeff Bezos's screen (made by `scripts/app-store-screenshots.sh`). The June 6-slot plan (streak card, Polaroid, premium pack) showed features that don't exist.

Still open from June: keyword competitiveness was never measured (competitive analysis §9). Localization: the June advice (English only for now) still stands.

---

## Ideas, not built

None of these are in 1.0. Sources: the June roadmap in this doc and `docs/feature-brainstorm.md` on the stale June branch. Effort and impact columns are June guesses.

| Idea | What it is | June effort guess | Conflict or note |
|---|---|---|---|
| Your bedtime tonight | "To wake at 04:15 you sleep at 22:00 tonight" line | 0.5 day | Partly covered: the person screen already shows their sleep / wake / window. No personal "tonight" line |
| Routine timeline | "Your CEO right now": what the person is doing at this hour | 1-2 days | Needs more sourced detail per person than the one note we have |
| Wake photo (Polaroid) | Photo at wake-up, framed as a card | 1-2 days | Needs camera permission and a share card; both unbuilt |
| Sunrise alarms | Alarm anchored to local sunrise | 2 days | Would need the user's location, which would strain the "collects no data" privacy promise unless done on-device only |
| Day-shape triad | Combine three people's days | 7+ days | Large; no demand signal yet |
| Anonymous wake counter | "3,217 people are rising with Iger right now" | 1 day (Cloudflare Worker + KV) | **Contradicts the privacy promise.** The listing says the app collects no data, makes no network requests and works offline |
| Premium pack | $2.99 one-time unlock for extra people | n/a | 1.0 is free by decision. Any paid plan is a later call, not part of 1.0 |
| Tip jar | $0.99 / $2.99 / $4.99 "support indie dev" | n/a | Same as premium pack |
| Streaks / wake journal | Day count, wake log | On the stale June branch | Parked until the app has users (ClickUp). Erly already owns streaks |
| Bedtime nudge | Reminder before bed | On the stale June branch | Needs notification permission |
| Weekday picker | Repeat on chosen days | On the stale June branch | 1.0 has daily repeat only |
| Share card | Image of your wake to post | On the stale June branch | Would be the main sharing mechanic if built |
| More people | Athletes, artists, scientists | n/a | Possible future people only. Tim Cook and Indra Nooyi are the planned 1.0.1 additions |

**June "skip for now" list, still valid:** friend pact (needs accounts; revisited 2026-12-23, iCloud removes that, see `wake-challenge.md`), user-submitted routines (fact-check cost), custom person (breaks the curated idea), group chat (moderation cost).

---

## Risks

| Risk | Note as of 2026-09-30 |
|---|---|
| Rejection over real names | In review now. The app shows name and role only, no photos, a "not affiliated or endorsed" footer on every person, and the listing says the times are estimates. The June claim that Apple "already approved similar apps" was never sourced |
| Slow review | Happened: Apple asked for more information on 2026-09-30 (Guideline 2.1, standard for new developer accounts); reply sent the same day |
| iOS 26-only audience | June guessed iOS 26 was 5-10% of iPhones. Stale and not re-checked. Worth a fresh number before any post that says "iOS 26 only" |
| No revenue | Expected: the app is free and earns $0 as shipped |
| First review matters | Still true. Do not ask anyone for a fake or bought review |

---

## June plan (expired)

> **Replaced by [`execute-this.md`](execute-this.md)**, the current runbook. Everything in this section assumed a June launch, a $2.99 premium pack, a tip jar, and merging the June feature branch. None of that happened, and the app ships free. Kept only for the reasoning.

### What the June plan was

1. Merge `feat/community-and-habit-suite` into `dev` (streaks, weekday alarms, bedtime nudge, share card, more people). **Dropped:** the branch is 3.5 months stale, conflicts in 9 files, and will not be merged.
2. Add StoreKit 2: $2.99 "Premium Routines Pack" (non-consumable) plus a $0.99 tip jar, paywall after the second alarm. **Dropped:** 1.0 is free.
3. Launch in four free channels over four weeks: Reddit, TikTok, Product Hunt, X/Threads, then newsletters. The channel thinking is below; the dated week-by-week tables and the "next 8 hours" list were cut because every step was superseded.

### The pricing reasoning (in case monetization comes back)

- **One-time purchase over subscription.** June argued a subscription needs a reason to keep paying (Calm: new content; Sleep Cycle: data piles up). A small set of people has neither. June's model: 60% month-2 churn would make a $4.99/mo subscription a treadmill. The August refresh adds that every rival is subscription-heavy and running price tests, so "no subscription" is itself a position.
- **The June $1,000 math** assumed 9,500 installs across Product Hunt, Reddit, TikTok, press and search, converting at 2-5% to a $2.99 unlock, for about $810 net after Apple's 15% cut. The conversion rates and install counts were guesses, never tested. With no purchase in the app, this is $0 at any install volume.

### The channel thinking

Current copy and the launch sequence live in `execute-this.md`. The June reasoning per channel, with what no longer applies:

- **Reddit:** judged the best fit for the category. Read each subreddit's rules before posting; the June member counts were not sourced and the June post template described unbuilt features (20 people, streaks, nudges, $2.99 pack). Don't reuse it.
- **TikTok / Reels:** short, faceless clips led by a wake time in big text. The June scripts used Tim Cook, Goggins and Murakami (none in 1.0) and a "30 days" first-person story that never happened. Any first-person clip must describe what Yakub actually did.
- **Product Hunt:** single-day spike. Still an option; the June traffic numbers were not sourced.
- **X / Threads:** June planned an `@sleeplikeceo` account posting live wake counts. No such account exists, and the counter conflicts with the privacy promise (see Ideas table). A build-in-public thread about AlarmKit from Yakub's own account still fits.
- **Newsletters / podcasts:** slow, long half-life. The June note that Huberman "is one of your personas" was wrong; he was never in the app.
- **Skip paid ads** (social ads, Apple Search Ads, big YouTube sponsors): still true at this size.

Measurement: the app has no analytics by design. App Store Connect App Analytics (impressions, product page views, downloads) and per-channel campaign links (generated in App Analytics > Campaigns, names in `execute-this.md`) are the only tracking.

---

## Sources

- App Store listings fetched in June 2026: [Alarmy](https://apps.apple.com/us/app/alarmy-alarm-clock-sleep/id1163786766), [Sleep Cycle](https://apps.apple.com/us/app/sleep-cycle-sleep-tracker/id320606217), [RISE](https://apps.apple.com/us/app/rise-sleep-tracker/id1453884781), [Calm](https://apps.apple.com/us/app/calm/id571800810), [Fabulous](https://apps.apple.com/us/app/fabulous-daily-habit-tracker/id1203637803). August re-checks are in the competitive analysis.
- June roadmap ideas: `docs/feature-brainstorm.md` on the stale branch `origin/feat/community-and-habit-suite`.
- Facts about our app: `App/people.json`, `App/NightTheme.swift`, `App/AlarmService.swift` on `origin/dev`, and the App Store Connect API (checked 2026-09-29/30).
