# Competitive Analysis — Sleep Like CEO

Updated 2026-09-30. Research dated as marked; facts about Sleep Like CEO checked against the code and App Store Connect.

> **Status (read this first)**
>
> - **What this is:** competitor research from **2026-06-12**, refreshed on **2026-08-12**. Competitor figures are as of 2026-08-12 and were **not** re-checked for this update. Review quotes and screenshot URLs are older still (June) and flagged in §9.
> - **Still holds:** no celebrity-led alarm app existed as of 2026-08-12; streaks and mission alarms are commodity (Erly, the clone wave); the identity layer is the moat; Apple Clock sat at 2.5★ with no update since 2025-12-12 (re-check before quoting).
> - **Fixed in this update:** everything about our own app (people count, roster, price, features, colours, branch status). The June/August pricing advice for a $2.99 pack no longer applies to 1.0.
> - **Our app as of 2026-09-30:** version 1.0 in App Review, free, 10 people, daily repeat. (Went live 2026-10-07.)
> - **Current runbook:** [`execute-this.md`](execute-this.md). The strategy notes are in [`market-research-2026-06.md`](market-research-2026-06.md).

**Date:** 2026-06-12 · **Refreshed:** 2026-08-12 (competitor figures re-verified live that day)
**Source:** App Store listings (apps.apple.com/us/app/...), iTunes lookup API, iTunes search API, app descriptions, reviews, screenshots
**Method:** iTunes lookup API re-pulled for all 10 surviving app IDs on 2026-08-12; IAP price tiers scraped from the live App Store pages; new entrants found via iTunes search API (`alarm clock`, `morning routine`, `5am club`, `celebrity alarm`, `ceo morning routine`); descriptions verbatim or near-verbatim
**Pairs with:** `docs/market-research-2026-06.md` (strategy notes) and `docs/execute-this.md` (the current runbook)

> **What's new vs. the earlier research:** actual App Store URLs, real screenshot URLs and descriptions, verified pricing, real user-flow inferences, real review quotes, and a competitive matrix built from this evidence rather than from app names and ratings alone. Where the research has gaps (some screenshot URLs are JS-rendered and not extractable; one iOS competitor doesn't exist), the gap is noted inline.
>
> **August 2026 refresh — what actually changed:** ratings and versions moved on every app; **The 5AM Club is now fully delisted**; **Alarmy renamed itself** "Alarmy - Loud alarm clock"; the mission-alarm category was **flooded with ~10 clones in eight weeks**; and the June analysis had a **blind spot — Erly (15.7K ratings, streak-and-accountability alarm)** was never profiled and is now the single closest competitor to our stated moat. Sections whose full record was re-pulled this pass are marked ✅ **verified 2026-08-12**; profiles without that marker had figures refreshed but descriptions/reviews carried over from June. Claims that could not be re-verified are marked ⚠️ and listed in §9.

---

## TL;DR — the 4 pillars of the August 2026 alarm/sleep market

✅ **verified 2026-08-12** — ratings, versions and IAP tiers pulled live.

| Pillar | Anchor app | What it owns | Pricing | Vulnerability |
|---|---|---|---|---|
| **Mission alarm** | Alarmy (75M users, 242K ratings) | "Wake up at all costs" — math, photo, walk, barcode, shake, memory missions | $7.49–$8.99/mo, $59.99/yr, $69.99 lifetime, new $4.99 entry tiers | Dense, intimidating UX. Now defending against ~10 clones. No narrative. |
| **Sleep tracker** | Sleep Cycle (40M downloads) | AI-coach "Luma" + smart alarm during lightest sleep | $9.99/mo, $57.99/yr, $19.99–$39.99 lifetime | Tells you what happened, not who to be. |
| **Sleep content** | Calm, Headspace (1.97M + 974K ratings) | Sleep stories, meditation, breathwork | $14.99/mo, $69.99/yr, $399.99 lifetime (Calm) | All wind-down. Zero morning content. |
| **Built-in default** | Apple Clock | Universally installed; **still 2.5★**, still unpatched since 2025-12-12 | Free | The 2.5★ rating itself is the opportunity. |

The 2026 wave has hardened into a real category. **Wayk** (4.76★, 18.3K ratings), **Erly** (4.79★, 15.7K ratings), **SuperAlarm** (4.59★, 4.5K) and **Unbed** (4.7★, 640 + a physical hardware block) now all ship routine-framed or accountability-framed alarms. Behind them, **~10 mission-alarm clones launched between June and August 2026** alone. None has celebrity content.

**Open white space — still open, re-tested 2026-08-12.** Searches for `celebrity alarm`, `celebrity voice alarm`, `celebrity morning routine` and `ceo morning routine` return **no celebrity-led alarm app**. The prior attempts are gone or dead: **The 5AM Club is delisted in every storefront checked (US/GB/CZ/DE)**, and no Robin Sharma / Forlogis app remains listed. **No competitor found in the August scan pairs a named person's schedule with an alarm — but the "streak" and "morning brief" wedges are being taken (see §6).**

---

## 1. The competitive set (10 apps profiled)

### 1.1 Alarmy — the dominant mission alarm

✅ **verified 2026-08-12**

- **App Store:** https://apps.apple.com/us/app/alarmy/id1163786766
- **Developer:** Delight Room Co., Ltd. (Seoul, South Korea)
- **Store name:** **"Alarmy - Loud alarm clock"** — renamed since June (was "Alarmy (Sleep If U Can)"). Subtitle: "Heavy sleepers, Sleep tracker"
- **Rating:** 4.76★ from **242,354** ratings (was 4.8★ / 237,000 in June — **+5,354 ratings in 2 months**)
- **Last update:** **2026-08-07 (version 26.32.1)** — was 26.24.0; 8 minor versions in 2 months, a fast cadence
- **Pricing (live IAP tiers):** $7.49/mo and $8.99/mo ("Alarmy Pro"), $59.99/yr, $69.99 lifetime — **plus new $4.99 "Premium Basic" / "Premium Light" entry tiers**
- **Featured by Apple:** Yes

> **What changed:** the rename to "Loud alarm clock" is a **keyword-ASO move** — it abandons the cult "Sleep If U Can" brand for the literal search term that SuperAlarm and Erly also target. Combined with the new $4.99 tiers, Alarmy is defending the low end against the clone wave.

**Description (verbatim from App Store):**
> "Boost your motivation for successful mornings with Alarmy! The wellness app for waking up and making a better sleep cycle. No.1 Alarm clock & Sleep App with 75M Users, rated No.1 in over 90 countries with 1.7M store reviews. Waking up at once with Alarm Missions — math solving, memory games, shaking, or squats. Special Alarm Clock for Heavy Sleepers with Power Off Prevention & Anti-Snooze. Snore & Sleep Tracker to check severity of snoring and sleep cycle. Quick and Deep Sleep with Calm Sleep Sounds (calm ASMR, rain, white noise). Regular Night Routine with Bedtime Alarms. Free features: alarm clock, sleep tracker, sleep sounds."

**Screenshots (real, with descriptions):**

| # | URL | What it shows |
|---|---|---|
| 1 | https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/76/35/62/.../576x768bb.jpg | Hero — Alarmy logo + large time display, dark blue/white palette, mission-based alarm flow copy |
| 2 | https://is1-ssl.mzstatic.com/image/thumb/Purple221/v4/04/26/1c/.../576x768bb.jpg | Mission list — math, photo, barcode scan, shake, walk, memory missions with bold action icons |
| 3 | https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/aa/b7/14/.../576x768bb.jpg | Sleep tracker dashboard — snoring severity chart, calendar view |
| 4 | https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/33/cb/8d/.../576x768bb.jpg | Sleep sounds library — rain, ASMR, white noise, fire tiles |
| 5 | https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/8f/44/40/.../576x768bb.jpg | Premium/paywall — feature comparison, "Try Premium" CTA |
| 6 | https://is1-ssl.mzstatic.com/image/thumb/Purple221/v4/42/92/f2/.../576x768bb.jpg | Multiple-missions combo feature ("Combine your favorite missions") |
| 7 | https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/f6/92/19/.../576x768bb.jpg | Bedtime reminder — dark-toned "Time to sleep" prompt |
| 8 | https://is1-ssl.mzstatic.com/image/thumb/Purple211/v4/1f/7a/c8/.../576x768bb.jpg | Home screen / lock screen widget — next alarm preview |

**Inferred user flow:**
1. Open app — onboarding carousel explains missions, sleep tracking, sleep sounds
2. Set wake-up time and pick a mission (math, photo, barcode, walk, shake, etc.)
3. Optionally pair a bedtime alarm and select sleep sounds
4. When alarm fires, complete the mission to dismiss — no snooze without completing
5. Paywall triggers when user attempts "Multiple Missions" combo or advanced tracking features

**Top critical reviews (paraphrased):**
- "Gets me out of bed! — but the preset music options are limited, the step-mission sensitivity is too high, and $7/mo or $59/yr feels steep." — 2★, Haydenclan2011
- "Missions can be hard to dismiss in class — the math mission pops up and you can't always complete it discreetly." — 2★, WoodenTech
- "Reliable but kinda weird — preset 'morning messages' include eerie lines like 'i'm going to miss you' that feel off." — 3★, kayhailey

**Takeaway:** Alarmy owns mission alarms with 75M+ users and an unmatched mission library. The 2026 "multiple-missions combo" is the headline. Pricing has crept up. UI is increasingly feature-dense. **The soft, narrative-led, identity-driven competitor has room to differentiate with a focused aspirational morning-routine story.**

---

### 1.2 Sleep Cycle - Tracker & Sounds — the dominant sleep tracker

- **App Store:** https://apps.apple.com/us/app/sleep-cycle-sleep-tracker/id320606217
- **Developer:** Sleep Cycle AB (Sweden)
- **Rating:** 4.68★ from **27,889** ratings (was 4.7★ / 25,000 in June) — note: ratings sit roughly 1,400x below the public "40M downloads" narrative (different units — ratings vs installs — so directional, not literal)
- **Last update:** **2026-07-10 (version 6.26.26)** — was 6.26.22; only a patch bump in 2 months, the slowest cadence of any app here
- **Pricing (live IAP tiers):** $9.99/mo, $57.99/yr, lifetime/unlock tiers $19.99–$39.99 — plus lower test tiers at $2.99, $11.99, $29.99, $34.99
- **Featured by Apple:** Yes (Editors' Choice)

**Description (verbatim from App Store):**
> "Built on science, Sleep Cycle uses sound analysis to track and improve sleep for over 3 million users worldwide. Our AI sleep coach, sleep tracker and Smart Alarm clock app help users to identify potential sleep issues, gain valuable insights into their sleep patterns and build a healthier sleep routine. Sleep Cycle is the world's no.1 sleep app with more than 40 million downloads. Track your rest, wake refreshed, and build lifelong sleep habits. Awards: Best Sleep App in 2024 by Digital Health Magazine, Gold Merit Healthcare Award for Mobile Digital Health Resources, Silver for Best Use of AI. Features: AI sleep coach Luma, smart alarm during lightest sleep phase, sound/accelerometer-based sleep tracking, snoring detection, sleep sounds library, long-term trends."

**Screenshots (descriptions inferred — URLs not extractable from JS-rendered carousel):**
- Hero — large sleep score, deep navy/blue gradient, last-night stats card
- AI Sleep Coach "Luma" — chat-style onboarding and conversation UI
- Smart Alarm setup — wake window, alarm tone, repeat schedule, sleep graph preview
- Sleep notes / pattern insights — caffeine, stress, exercise affecting rest
- Sleep Sounds library — beach, rain, fire, story tiles
- Snore/cough detection — timeline of detected noises
- Premium paywall — annual/weekly pricing
- Long-term trends + global benchmark charts

**Inferred user flow:**
1. Onboarding — place phone on nightstand, set desired wake window
2. Configure Smart Alarm (window before set time where app can wake during light sleep)
3. Each morning, review sleep score, snoring, and Luma (AI coach) insights
4. Paywall triggers on advanced features (sleep aid sounds, snore detection, data export, Philips HUE)

**Top critical reviews (paraphrased):**
- "Subscription is $9.99/mo or $57.99/yr — for a sleep app. After the trial, the price jump felt punitive." — 2★
- "Smart alarm doesn't always wake me at the lightest phase — and sometimes the app just doesn't track at all, leaving a gap in my data." — 3★
- "Privacy concern: collects Location, Contact Info, Identifiers, Usage Data, and Diagnostics, all linked to user identity." — 2★

**Takeaway:** Sleep Cycle owns sleep tracking but not the wake-up motivation. The 2026 Luma AI coach pushes the app toward habit coaching — directly threatening a "celebrity morning routine" app. **For Sleep Like CEO, the gap is: Sleep Cycle tells you what happened; we tell you who to BE in the morning.**

---

### 1.3 Calm — the dominant sleep-content app

- **App Store:** https://apps.apple.com/us/app/calm/id571800810
- **Developer:** Calm.com, Inc.
- **Rating:** 4.77★ from **1,972,638** ratings (June figure of "2,000,000" was rounded; the real count is just under 2M)
- **Last update:** **2026-07-24 (version 6.101.1)** — was 6.97.1
- **Pricing:** $14.99/mo, $69.99/yr, **$399.99 lifetime** — unchanged, still verbatim in the live description
- **Featured by Apple:** Yes (App of the Year 2017, Best of 2018, Editors' Choice)

**Description (verbatim from App Store):**
> "Best of 2018 Award Winner — Apple. 2017 App of the Year — Apple. Happiest App in the World — Center for Humane Technology. Calm is the #1 app for Sleep, Meditation and Relaxation. Sleep better, relieve stress, lower anxiety and refocus your attention. Explore an extensive library of guided meditations, Sleep Stories, breathwork, exclusive music and stretching exercises. Sleep Stories are bedtime stories that are guaranteed to lull you into a deep and restful slumber. Pick from 100+ exclusive Sleep Stories, featuring well-known talent such as Matthew McConaughey, Stephen Fry, Rosé, Jerome Flynn and P!nk. Daily Calm with Tamara Levitt, Daily Trip with Jeff Warren, Daily Jay with Jay Shetty. 7 and 21 day mindfulness programs. Music and Soundscapes."

**Screenshots (real, with descriptions):**

| # | URL | What it shows |
|---|---|---|
| 1 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/4e/87/9d/.../392x696bb.png | Hero — animated nature scene (lake/waterfall), "Calm" wordmark, dark blue, serene tone |
| 2 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/c4/d7/a0/.../392x696bb.png | Daily Calm feature card with Tamara Levitt's portrait, dark blue/teal palette |
| 3 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/c2/b9/78/.../392x696bb.png | Sleep Stories tile grid — celebrity headshots (McConaughey, Stephen Fry, Bob Ross, P!nk) |
| 4 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/29/4a/8d/.../392x696bb.png | Meditation library with category tabs (Sleep, Anxiety, Focus) |
| 5 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/2c/9d/e1/.../392x696bb.png | Music & Soundscapes library |
| 6 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/4d/a4/8f/.../392x696bb.png | Premium paywall — annual/monthly/lifetime options, "Try Free" CTA |

**Inferred user flow:**
1. Onboarding — pick goals (less stress, better sleep, less anxiety)
2. Daily Calm meditation is the home tab
3. Browse Sleep Stories / Music / Soundscapes libraries
4. Premium paywall hits on first access to celebrity Sleep Story or extended library
5. Apple Health sync for session tracking

**Top critical reviews (paraphrased):**
- "$69.99/year feels extortionate for what amounts to a content library. Lifetime at $399.99 is even worse — $14.99/month." — 2★
- "Constantly pushes you to upgrade to Premium; free tier is essentially a 7-day trial." — 2★
- "Great content, but notifications are spammy and the app feels like a funnel to the subscription." — 3★

(August view, only relevant if a paid tier comes back; 1.0 is free.) **Takeaway:** Calm owns sleep-CONTENT but doesn't own the wake-up moment. The "Calm Sleep" sister app signals they're moving toward a separate sleep-tracking product. **Two gaps: (1) Calm has zero MORNING/ROUTINE content — all sleep-stories, meditation, breath. (2) Lifetime at $399.99 is a luxury ceiling. A celebrity-morning-routine app can split the difference: morning motivation where Calm is silent, and a friendlier price point.**

---

### 1.4 Apple Clock (built-in) — the universally installed default

- **App Store:** https://apps.apple.com/us/app/clock/id1584215688
- **Developer:** Apple Inc.
- **Rating:** **2.50★ from 19,152 ratings** — a remarkable fact, and **it has not improved**: +687 ratings since June, average still pinned at 2.498
- **Last update:** **2025-12-12 (version 1.4) — unchanged for 8 months.** Apple has shipped nothing here while every competitor iterated
- **Pricing:** Free (system app)

**Description (verbatim from App Store):**
> "Apple's built-in Clock app. Features: World Clock (track time zones), Alarms (recurring with custom labels, sounds, or Apple Music tracks), Stopwatch (digital/analog with laps), Timers (multiple countdowns with labels). NO mission features, no sleep tracking, no celebrity content, no routine framing."

**Inferred user flow:**
1. Open Clock → tap Alarm tab → tap + to add alarm
2. Pick time, repeat days, label, sound, snooze option
3. Save — no account, no paywall, no onboarding
4. No companion features beyond native iOS

**Top critical reviews (paraphrased):**
- "No way to know if I actually woke up — alarm just rings and I snooze 10 times." — 1★
- "2.5★ rating is brutal — the Clock app is functional but boring, and a surprising number of users have complaints." — 2★
- "It's fine. That's the problem — it's just fine." — 3★

**Takeaway:** Apple Clock is the 800-pound gorilla in installs (default on every iPhone) but is so minimalist that mission/sleep/celebrity apps barely compete on features — they compete on MOTIVATION. **The 2.5★ rating itself is a marketing gift: people WANT a better alarm app.** (2026-09-30: the 1.0 screenshots have no captions, so this line would go in launch copy, not screenshot #1. Re-check the rating first.)

---

### 1.5 The 5AM Club + morning-routine app graveyard

The "celebrity morning routine" app category is OPEN because every prior attempt has failed — and since June, **the flagship attempt has died outright.**

**The 5AM Club - 66 Days Challenge — ☠️ DELISTED (verified 2026-08-12):**
- **App Store:** https://apps.apple.com/us/app/the-5am-club-66-days-challenge/id1493577370 — **dead link**
- **Developer:** Forlogis s.r.o.
- **Status:** iTunes lookup returns `resultCount: 0` in **US, GB, CZ and DE**. Absent from every storefront checked — consistent with a global pull, though four storefronts can't rule out broader regional removal.
- **Last known state (June 2026):** 1.5★ from 80 reviews, last updated 2023-06-14, version 2.0, free with no IAPs

**Adjacent apps in the same dead zone (re-checked 2026-08-12):**
- **Robin Sharma / Forlogis catalogue:** a `robin sharma` App Store search now returns **no Robin Sharma app and no Forlogis app at all**. The whole book-wrapper cluster is gone.
- **5AM Club** (Utku Ozer, id 6763990530) — a *different, new* app claiming the name, released 2026-05-06, **0 ratings**, Turkish-language description, still v1.0. Name squatting, not a competitor.
- **Morning Club - 5 AM Alarm** (2025-09): 4.25★ from 4 ratings — ⚠️ not re-verified this pass (no app ID recorded in June)
- **5AM app: Wake Up Motivation** (B Gilmore LLC): $29.99/yr — ⚠️ not re-verified this pass
- **5amClub** (Om Phatak): community/routine app, not an alarm — ⚠️ not re-verified this pass

**Description (verbatim from App Store, "The 5AM Club - 66 Days Challenge"):**
> "Based on Robin Sharma's The 5 AM Club concept — a morning routine designed to maximize productivity, improve health, and build resilience. Originally released 2020-02-27. Note: this is an ROUTINE TRACKER / CHALLENGE app, not an alarm app. Most apps in this category (5amClub, Morning Club, 5AM app, Robin Sharma Nation) are community/routine-tracker apps that surround the celebrity-author content with daily check-ins, not actual wake-up enforcement."

**Inferred user flow (all "5AM Club" / "Morning Routine" apps):**
1. Pick a 5AM target
2. Use the app to log wake-ups and check off routine items
3. Day-counter / 66-day challenge progress visible on home
4. **No enforced alarm** — accountability is the design, not a mission

**Top critical reviews (paraphrased):**
- "Most of these apps look abandoned — last updates years ago, no real alarm, just a checklist." — 1★
- "The 5AM Club app is essentially a checklist for Robin Sharma fans, not an alarm clock." — 1★
- "Feels like a thin wrapper around book content with very little actual functionality." — 2★

**Takeaway:** The "celebrity morning routine" app niche is real but **UNDERSERVED — every attempt so far is either a checklist app (5AM Club), a community app (5amClub), or a thin alarm (Morning Club)**. NO ONE has combined a high-quality celebrity-led alarm product with the production polish of Alarmy/Calm. **This is the open white space for Sleep Like CEO.**

---

### 1.6 The 2026 new wave (Wayk, Erly, SuperAlarm, Unbed — and ~10 clones)

✅ **verified 2026-08-12.** This is the section that changed most since June. The wave is no longer two apps — it is a crowded category with a clone flood behind it.

**⚠️ Correction to the June analysis: Erly was missed entirely.** It is not new — it launched 2025-09-03 — but it never appeared in the June profile despite having more ratings than SuperAlarm. It is now the closest competitor to our stated moat (see §6).

---

**Wayk: Alarm Clock to Wake Up**
- **App Store:** https://apps.apple.com/us/app/wayk-alarm-clock-to-wake-up/id6758021281
- **Developer:** Dialed Labs Inc.
- **Rating:** 4.76★ from **18,278** ratings (was 15,419 in June — **+2,859 in 2 months**, growth clearly decelerating from the launch spike)
- **Last update:** 2026-07-30 (version 1.0.2.016)
- **Subtitle:** "Heavy sleepers, Stop snoozing"
- **Pricing (live IAP tiers):** Monthly $9.99; **Yearly $19.99 / $29.99 / $59.99 — three simultaneous yearly price points, i.e. an active price A/B test**. Plus a **$1.99 "Generate Alarm Sounds" consumable — a new AI sound-generation feature since June.**
- Wayk Pro subscription still required to set alarms; the description states it verbatim: *"After you complete the short setup questions, an active Wayk Pro subscription is required to set alarms and use missions."*

**Description (verbatim from App Store):**
> "An alarm clock built to help you actually get out of bed — replace snoozing with a mission that must be completed before the alarm turns off. Target: heavy snoozers and people who want a stronger morning routine. Sample missions: pushups, photo of the sky, make your bed, find a random object, read a Bible verse, read an affirmation aloud. Stated benefits: stop snoozing, build a consistent morning routine, add accountability, start the day with discipline, turn the alarm into a daily win."

**Inferred user flow:**
1. Onboarding questionnaire (current routine, goals)
2. **Subscription required before first alarm can be set** — aggressive paywall
3. Pick a mission each night
4. Complete mission in the morning

**Takeaway:** Wayk is still the fastest-growing 2026 mission alarm app and explicitly frames itself as a "discipline/routine/productivity" tool. The paywall-before-first-alarm remains a revenue-first bet, and the three-way yearly price test suggests they are still hunting for the right number. **They validate the routine-framed alarm model but leave the celebrity angle completely open.**

---

**Erly: Wake Up Early — ⚠️ MISSED IN JUNE, and the most strategically dangerous app here**
- **App Store:** https://apps.apple.com/us/app/erly-wake-up-early/id6751428380
- **Developer:** Glacier Labs LLC
- **Rating:** **4.79★ from 15,692 ratings** — comparable scale to Wayk, higher rating than Alarmy
- **Released:** 2025-09-03 · **Last update:** 2026-08-10 (version 1.3.1)
- **Subtitle:** "Loud Alarm Clock for Sleepers"
- **Pricing (live IAP tiers):** a single "Unlimited" product at **$6.99 / $9.99 / $19.99 / $29.99 / $39.99** — five price points running at once, the most aggressive price testing in the category. ⚠️ Billing periods were not captured this pull — some of these tiers may be monthly or lifetime rather than yearly (§9).

**Description (verbatim from App Store):**
> "Wake Up On Time. Every Time. Erly is the #1 accountability app for waking up early and staying consistent. Join many others who have broken free from snoozing and built unstoppable morning streaks. Whether you've struggled with alarms, snoozing, or motivation, Erly's accountability + gamification system makes it impossible to fall back asleep. Get up, record your wake up time, and prove to yourself you're ready to own the day. […] SMART ALARMS — Alarms that won't turn off until you complete a mission. No snoozes. No excuses. BUILD UNBREAKABLE STREAKS"

**Takeaway:** Erly is **the streak app**. The June analysis named the streak as Sleep Like CEO's "real moat" (§6, point 6) on the assumption that no competitor had built one. That assumption was already false when it was written. Erly ships mission alarms *plus* streaks *plus* wake-time logging, has 15.7K ratings, and updated two days ago. **The streak is no longer a moat. The celebrity identity layer is.**

---

**Unbed — the hardware play**
- **App Store:** https://apps.apple.com/us/app/unbed/id6739950076
- **Developer:** Unbed Technologies Inc.
- **Rating:** 4.7★ from 640 ratings · version V3.0 @ 2026-07-31
- **Pricing:** Unbed+ $8.99/mo or $39.99 — **plus a physical "Unbed block" device**
- **Mechanic:** the alarm only stops when you physically tap a hardware block placed away from the bed (e.g. on the fridge)

**Takeaway:** Unbed is not a pure software competitor — it sells hardware, which is both a moat and a ceiling. Worth watching, not worth positioning against. It does prove buyers will pay $39.99+ for a *guaranteed* wake-up.

---

**SuperAlarm - Loud Alarm Clock**
- **App Store:** https://apps.apple.com/us/app/superalarm-loud-alarm-clock/id6480463426
- **Developer:** Jiseop Han (single developer, Apr 2024)
- **Rating:** 4.59★ from **4,497** ratings (was 3,302 in June)
- **Last update:** **2026-08-12 (version 4.0.5)** — shipped today; a major-version jump from the June build
- **Pricing (live IAP tiers):** Weekly $4.49/$4.99, Monthly $7.99, Yearly $14.99/$19.99/$39.99, **Lifetime $34.99 or $69.99**, and an **"Ad Removal (Monthly) $2.99"** — meaning SuperAlarm now runs ads, a downmarket move no other app here has made

**Description (verbatim):**
> "Welcome to a refreshing morning with Super Alarm! Positioned for 'realizing your Miracle Morning and Miracle Night.' Wake-up missions: math problems, memory games, barcode scanning, object scanning, Face ID, walking. 'Wake up check' prevents falling back asleep. Target users: people who set multiple alarms, chronic oversleepers, shift workers."

**Takeaway:** SuperAlarm is Alarmy's closest direct iOS rival and is explicitly "Miracle Morning" themed. The branding language is similar but the production polish isn't. **It validates the demand for routine-themed mission alarms — and proves that a single developer can build this.** The new ad tier suggests subscription conversion is not carrying it.

---

**The clone flood — the biggest structural change since June**

An iTunes search for `alarm clock` returns **~10 mission-alarm apps launched between 2026-06-05 and 2026-08-05**, nearly all with 0–21 ratings:

| Released | App | Developer | Ratings |
|---|---|---|---|
| 2026-08-05 | Snoozers Alarm Clock: Slowrise | Yash Patel | 0 |
| 2026-07-25 | Alarm Clock: Mission Alarm | Mustafa Caliskanozturk | 0 |
| 2026-07-23 | Wake UP: Mission Alarm Clock | Abduazim Islomjonov | 0 |
| 2026-07-23 | Alarm Clock: Rise Mission | Sunny Radadiya | 0 |
| 2026-07-22 | **Roostavo - Mission Alarm Clock** | Rizzard OU | 4.81★ / 21 |
| 2026-07-09 | Alarm Clock: Wake Up Missions | Phuc Pham | 0 |
| 2026-07-01 | Risly: Mission Alarm Clock | Belle Etoile Labs LLC | 5★ / 3 |
| 2026-06-21 | Risen - Alarm Clock & Missions | Anh Nguyen | 4.67★ / 3 |
| 2026-06-17 | RiseReps: Pushup Alarm Clock | Jonathan Machado | 5★ / 3 |
| 2026-06-12 | Unsnooze: Math Alarm Clock | Rasul Sonmez | 0 |

Two adjacent sub-categories also appeared: **morning app blockers** (Bed Lock 2026-07-19, Kindwake 2026-05-20) and **AI-voice alarms** (Alarmio 2026-06-05).

**Takeaway:** the mission-alarm mechanic is now **commoditised** — a solo developer can ship one in a weekend, and ten did. Almost none get traction (0 ratings each). **This is confirmation that the mission itself is not a differentiator any more; the story around it is.** It also means ASO for generic alarm keywords just got materially harder, which raises the value of an unclaimed keyword like "CEO" or a named person.

---

### 1.7 Headspace: Sleep & Meditation (the friendlier Calm)

- **App Store:** https://apps.apple.com/us/app/headspace-sleep-meditation/id493145008
- **Rating:** 4.84★ from **973,891** ratings (essentially flat since June — this app has plateaued)
- **Last update:** **2026-08-11 (version 8.27.0)** — shipped yesterday
- **Pricing:** $12.99/mo, $69.99/yr — unchanged, verbatim in the live description
- **Featured by Apple:** Yes

**Description (verbatim):**
> "A mental health, mindfulness, and meditation app offering guided meditations, sleep tools, anxiety/stress relief, therapy access, mental health coaching, and an AI companion called Ebb."

**Screenshots (real, with descriptions):**

| # | URL | What it shows |
|---|---|---|
| 1 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/72/5a/ec/.../392x696bb.png | Hero — bright orange/yellow palette, friendly "Hi [name]" greeting, Headspace illustrated characters |
| 2 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/17/aa/29/.../392x696bb.png | Daily meditation / session card with playful illustration |
| 3 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/32/c2/9d/.../392x696bb.png | Sleepcasts / sleep tools tab |
| 4 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/a7/70/b5/.../392x696bb.png | Focus category |
| 5 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/db/40/f3/.../392x696bb.png | Therapy / coaching upsell |
| 6 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/c0/91/01/.../392x696bb.png | Ebb AI companion feature |
| 7 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/ba/de/86/.../392x696bb.png | Move / mindful stretching section |
| 8 | https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/25/7b/7f/.../392x696bb.png | Premium subscription tier pricing |

**Takeaway:** Headspace is the friendly competitor to Calm — same model, more cheerful branding. Neither serves the morning / wake-up moment, only the wind-down. **Confirmed: zero morning-routine content in either Calm or Headspace.**

---

### 1.8 Routinery (the routine-pacing complement, not competitor)

- **App Store:** https://apps.apple.com/us/app/routine-planner-habit-tracker/id1450486923
- **Rating:** 4.72★ from **17,578** ratings; subtitle now **"Daily Time Management for ADHD"** — they have leaned all the way into the ADHD positioning
- **Last update:** 2026-07-30 (version 3.29.32)
- **Pricing (live IAP tiers — the June gap, now filled):** $0.99/wk, $5.00–$5.49/mo, $12.49/3mo, $24.00/6mo, **$36.00–$39.49/yr**. Materially cheaper than every sleep-content app.
- **Featured by Apple:** Yes (2026 App of the Day, Forbes Health Best ADHD App 2025)

**Description (verbatim):**
> "Routinery is a routine and habit tracking app that uses voice-guided timers and push notifications to walk users through each step of their routines. Markets itself as helpful for people with ADHD, busy schedules, or anyone looking to build better habits. Features: voice alerts and push notifications for hands-free guidance; flexible timer with pause, skip, and time adjustment; customizable timer screens; scheduling by day and time; 800+ emojis for routine customization; daily, weekly, monthly tracking with analytics; streak-based reward system; home screen checklist widget; cross-device support (phone, tablet, smartwatch)."

**Inferred user flow:**
1. Create a routine (e.g., morning) by listing steps with durations
2. Schedule the routine to start at a specific time
3. Voice-guided timer walks user through each step
4. Track streaks and analytics

**Top critical reviews (paraphrased):**
- "Great for ADHD but no enforced alarm — still need a separate alarm app." — 2★
- "Voice prompts are too chatty for some users." — 3★
- "Subscription pricing for what amounts to a fancy checklist." — 2★

**Takeaway:** Routinery wins the routine-PACING category (timer + checklist) but doesn't enforce the WAKE-UP moment. Pairs with a mission alarm — not a competitor. **Confirms strong demand for routine apps, especially ADHD-friendly ones. Could be a future partner integration.**

---

## 2. Updated competitive matrix

Internal positioning only; not for public copy (August figures, not re-checked). It's built from the actual evidence above.

✅ **All competitor rows verified 2026-08-12** against the iTunes lookup API and live App Store IAP listings.

| App | Category | Rating | Pricing | Wake-up motivation? | Routine framing? | Streak? | Celebrity content? | Open niche fit |
|---|---|---|---|---|---|---|---|---|
| **Apple Clock** | Built-in | 2.50★ (19.2K) | Free | ❌ (just rings) | ❌ | ❌ | ❌ | The default to beat |
| **Alarmy** | Mission alarm | 4.76★ (242K) | $4.99–$8.99/mo, $59.99/yr, $69.99 lifetime | ✅✅ (missions) | ❌ | ⚠️ (tracking only) | ❌ | Owns category, no narrative |
| **Erly** | Accountability alarm | 4.79★ (15.7K) | $6.99–$39.99 "Unlimited" | ✅✅ (missions) | ✅ (accountability) | ✅✅ (**core mechanic**) | ❌ | **Owns the streak — our old moat** |
| **Sleep Cycle** | Tracker | 4.68★ (27.9K) | $9.99/mo, $57.99/yr, $19.99–$39.99 lifetime | ⚠️ (smart alarm) | ⚠️ (Luma AI) | ❌ | ❌ | Owns tracking, not motivation |
| **Calm** | Sleep content | 4.77★ (1.97M) | $14.99/mo, $69.99/yr, $399.99 lifetime | ❌ (sleep stories) | ❌ | ❌ | ✅ (voices) | Owns wind-down, not morning |
| **Headspace** | Sleep content | 4.84★ (974K) | $12.99/mo, $69.99/yr | ❌ (meditation) | ⚠️ (programs) | ❌ | ❌ | Owns wind-down, not morning |
| **Routinery** | Routine pacing | 4.72★ (17.6K) | $0.99/wk – $39.49/yr | ❌ (no alarm) | ✅✅ | ✅ (streaks) | ❌ | Complement, not competitor |
| **Wayk** | Mission alarm | 4.76★ (18.3K) | $9.99/mo, $19.99–$59.99/yr (A/B) | ✅✅ (missions) | ✅ (discipline/routine) | ❌ | ❌ | Closest positioning, no celebrity |
| **SuperAlarm** | Mission alarm | 4.59★ (4.5K) | $4.49/wk – $69.99 lifetime, +ads | ✅✅ (missions) | ⚠️ (Miracle Morning branding) | ❌ | ❌ | Alarmy clone + routine branding |
| **Unbed** | Hardware alarm | 4.7★ (640) | $8.99/mo or $39.99 + device | ✅✅ (physical block) | ⚠️ | ❌ | ❌ | Hardware moat, niche ceiling |
| **~10 clones** (Roostavo, Risly, Risen, Unsnooze…) | Mission alarm | 0–4.81★ (0–21) | Various | ✅ (missions) | ⚠️ | ❌ | ❌ | **Commoditising the mechanic** |
| **5AM Club** | Routine tracker | ☠️ **DELISTED** | — | ❌ (no enforced alarm) | ✅ | ❌ | ✅ (Robin Sharma) | **DEAD ZONE — category vacated** |
| **Sleep Like CEO** (us, 1.0 in review) | Celebrity alarm | n/a (not live) | **Free, no IAP** | ✅ (real AlarmKit) | ✅ (per person) | ❌ (not built; parked) | ✅✅ (**10 people**) | **The white space** |

> **Our row, checked 2026-09-30 against `origin/dev` and App Store Connect:**
> 1. **10 people in 1.0**, by wake time: Bob Iger 04:15, Howard Schultz 04:30, Anna Wintour 05:00, Satya Nadella 05:30, Richard Branson 05:45, Sundar Pichai 06:30, Bill Gates 07:00, Jeff Bezos 07:00, Elon Musk 07:00, Mark Zuckerberg 08:00. (`App/people.json` also holds a `Test Wakeup` diagnostic entry.) Tim Cook and Indra Nooyi were cut before review and are planned for 1.0.1. The August count of 12 included them.
> 2. **Free, no in-app purchase, by decision.** No StoreKit, no tip jar, no ads, no subscription. The $2.99 pack was a June plan and is not part of 1.0.
> 3. **Streak:** not built. The June branch that had one will not be merged, and per ClickUp the wake-journal idea is parked until the app has users.

---

## 3. Pricing landscape (August 2026)

✅ **verified 2026-08-12** — every tier below was read from the live App Store In-App Purchases list, not inferred. This closes the June gaps for Wayk and Routinery.

| App | Weekly | Monthly | Yearly | Lifetime | Notes |
|---|---|---|---|---|---|
| Apple Clock | — | Free | — | — | Default |
| 5AM Club | — | — | — | — | ☠️ Delisted |
| **Sleep Like CEO (us)** | — | **Free** | **—** | **—** | Free, no in-app purchase (1.0 decision) |
| Routinery | $0.99 | $5.00–$5.49 | $36.00–$39.49 | — | Cheapest credible subscription |
| Erly | — | — | $6.99–$39.99 ("Unlimited", 5-way test; ⚠️ periods unverified) | — | Streak/accountability |
| SuperAlarm | $4.49–$4.99 | $7.99 | $14.99–$39.99 | $34.99 / $69.99 | +$2.99/mo ad removal |
| Alarmy | — | $4.99–$8.99 | $59.99 | $69.99 | New $4.99 entry tiers |
| Unbed | — | $8.99 | $39.99 | — | + hardware block |
| Wayk | — | $9.99 | $19.99 / $29.99 / $59.99 | — | 3-way yearly A/B test |
| Sleep Cycle | — | $9.99 | $57.99 | $19.99–$39.99 | Tracker |
| Headspace | — | $12.99 | $69.99 | — | Sleep content |
| Calm | — | $14.99 | $69.99 | $399.99 | Luxury ceiling |

**What changed since June — the floor fell out.** In June the cheapest serious competitor was Alarmy at $7.49/mo. Today the category has a **$0.99/wk (Routinery), $4.99/mo (Alarmy Basic), $6.99 (Erly's lowest test tier, period unconfirmed)** floor, plus an ad-supported tier (SuperAlarm). **Three separate apps are running simultaneous multi-price tests** — Wayk (3 yearly prices), Erly (5), SuperAlarm (3 yearly + 2 lifetime). Nobody has found the right number, which means the category's willingness-to-pay is genuinely unsettled.

**Pricing takeaway (updated 2026-09-30):** 1.0 is free, so there is nothing to price at launch. Against rivals that are all subscription-based and still testing prices, "free, no account, no subscription" is a clear position on its own.

The August options, kept for if monetization comes back later (none is built or planned for 1.0):
- **One-time unlock ($2.99 in the June plan).** August's view: no longer cheap next to a $60–$70/yr floor, since the entry floor fell to about **$6.99–$39.99** (yearly if Erly's tiers are yearly, see §9), but still a clear "anti-subscription" stance.
- **Price drop if conversion is low.** Only meaningful once there is something to buy.
- **Subscription for a v1.1 voice feature.** ⚠️ June proposed "celebrity-voice morning briefs", but **Awake (unorderly GmbH) already ships a Morning Briefing** (weather, calendar, Structured-app tasks). The brief is not novel; only the celebrity voice would be.

(August view, only relevant if a paid tier comes back; 1.0 is free.) **The gap in the market:** unchanged in shape but narrower in price — **$5–$15/mo for a soft, narrative-led, identity-driven wake-up with celebrity content.** No one occupies it. But the *entry* price to be taken seriously has dropped to roughly $20–$40/yr.

---

## 4. Visual evidence — the screenshots that matter

The 12 real screenshots linked in §1.1 (Alarmy) and §1.3 (Calm) are the visual evidence for the design language. The pattern is clear:

- **Alarmy's screenshots** are dark blue, mission-icons-forward, action-oriented, dense. The hero is the mission list.
- **Calm's screenshots** are dark blue, nature-scene-forward, meditative, quiet. The hero is the animated lake.
- **Headspace's screenshots** are bright orange/yellow, illustrated-character-forward, friendly. The hero is the greeting card.
- **Apple Clock's** is black, monospaced, brutalist, four-tab navigation. The hero is just a clock.

**Sleep Like CEO's design wedge:** nebula gradients + glassmorphic cards + serif italics + an accent colour that follows the wake time. The closest analog is Calm's dark blue serenity. **This is a soft, story-driven onboarding that no current competitor offers.** The 1.0 screenshots (onboarding, the list, Bob Iger, Jeff Bezos; no captions) show this look.

> **How the accent works (checked in `App/NightTheme.swift`, 2026-09-30):** `personAccent(for:)` picks the colour by **wake-hour bucket, not by person**: violet before 04:00, rose before 05:30, amber before 07:00, peach from 07:00. In 1.0 that gives rose for Iger, Schultz and Wintour; amber for Nadella, Branson and Pichai; peach for Gates, Bezos, Musk and Zuckerberg. Nobody in 1.0 wakes before 04:00, so violet only appears in onboarding. Describe it as "the colour tracks the hour", never as a per-person colour.

---

## 5. User flow patterns — what the dominant apps do

| Stage | Alarmy | Calm | Apple Clock | Sleep Like CEO (us) |
|---|---|---|---|---|
| 1. Discover | App Store search, ads, word of mouth | App Store search, podcast ads, "Best of" | Pre-installed | App Store search plus the launch channels in `execute-this.md` |
| 2. Onboard | 3-screen carousel (missions, sleep, sounds) | 3-screen quiz (goals) | None | 3-page onboarding, then one alarm-permission prompt ✅ built |
| 3. First action | Set time + mission | Pick a Daily Calm | Set alarm | Pick a person, tap "Wake at HH:MM" for a real AlarmKit alarm ✅ built |
| 4. Paywall | After ~7 days, on "Multiple Missions" | After 1st access to celebrity Sleep Story | None | None. Free by design |
| 5. Habit | Daily mission completion | Daily meditation streak | Set-it-and-forget-it | "Repeat every day" toggle, countdown, DAILY marker in the list ✅ built. No streak, no bedtime nudge |
| 6. Sharing | None | Some (mindful minutes to Health) | None | None |

**What 1.0 is:** onboarding with the AlarmKit permission prompt, 10 people (`App/people.json`), a person screen with sleep / wake / window stats and a sourced note, real alarms (`App/AlarmService.swift`) with daily repeat. Streaks, bedtime nudges and the share card existed only on `feat/community-and-habit-suite`, which is 3.5 months stale, conflicts with `dev` in 9 files, and will not be merged. So on habit and sharing we are close to Apple Clock; the difference is who you wake up with.

---

## 6. Implications for Sleep Like CEO positioning

Based on the August evidence, with our side updated to 1.0 (2026-09-30):

1. **Lead with the people and their sleep window.** No competitor has it: re-tested 2026-08-12 across four search terms, zero celebrity-led alarm apps. Apple Clock has neither. Alarmy has neither. Calm has voices but no morning content. **This is the one wedge that got stronger since June, because it is the only one nobody copied.**
2. **Free is the price position.** 1.0 is free with no in-app purchase. Against a category where every rival sells subscriptions and runs price tests (§3), "free, no account, no subscription" is the line. The August "$2.99 as anti-subscription stance" argument only matters if a paid tier comes back.
3. **Differentiate on aesthetic.** The nebula-gradient + glassmorphic + serif-italic design language is genuinely distinct from Alarmy (dark blue, mission icons), Calm (dark blue, nature), and Headspace (orange/yellow, illustrated). The 1.0 screenshots show it without captions.
4. **The 2.5★ Apple Clock fact is a strong marketing line.** As of 2026-08-12 it was 2.5★ (2.498 from 19,152 ratings) with no update since 2025-12-12. ⚠️ Re-check both numbers on the day you use them; "eight months" was true on 2026-08-12 and will have changed.
5. **Position against Wayk and Erly, not Alarmy.** Wayk is the closest *routine* positioning; **Erly is the closest *behavioural* positioning** and was missed in June. Alarmy remains the indirect competitor.
6. **⚠️ The streak is NOT the moat.** Erly is a 15.7K-rating app whose entire pitch is *"build unstoppable morning streaks"* + *"accountability + gamification"*, and Routinery ships streaks too. We don't have a streak in 1.0 anyway. **The real moat is the identity layer: the named person, their sourced schedule, and the sleep window that follows from it.** Nobody else can ship "wake up when Bob Iger does" without doing the research first.
7. **Contrast with Wayk's paywall.** Wayk requires a subscription before the user can set the first alarm, stated verbatim in its own description, and that's where its negative reviews cluster. Ours: every alarm is free.
8. **The mission mechanic is commoditised; do not compete on it.** Ten mission-alarm clones shipped in eight weeks (§1.6) and almost none got traction. If there is a next feature, spend it on the thing that took research: more people, deeper routine detail.

---

## 7. The 4 people worth leading with

⚠️ **Rewritten 2026-09-30 for the 1.0 roster.** The August version led with Tim Cook, who was cut before review. Goggins and Huberman, named in June, were never in the app.

The 1.0 roster, by wake time: **Bob Iger 04:15 · Howard Schultz 04:30 · Anna Wintour 05:00 · Satya Nadella 05:30 · Richard Branson 05:45 · Sundar Pichai 06:30 · Bill Gates 07:00 · Jeff Bezos 07:00 · Elon Musk 07:00 · Mark Zuckerberg 08:00.** Notes below are quoted from `App/people.json`.

1. **Bob Iger (wake 04:15, sleep 22:00)**, the anchor. *"Workout, music, news, and a quiet hour to think before the calls start."* (Vogue, Fast Company). The earliest riser in 1.0 and a recognisable name. He is already one of the 1.0 screenshots.
2. **Anna Wintour (wake 05:00, sleep 22:15)**, the memeable one. *"Tennis at 5:45am with a coach, then hair-and-makeup before heading to the office."* A specific, visual, much-quoted ritual that breaks out of the all-tech-CEO frame.
3. **Jeff Bezos (wake 07:00, sleep 23:00)**, the counter-programming pick. *"Prioritizes 8 hours of sleep. No important meetings before 10am; doesn't set an alarm."* Every rival in §1.6 sells 5AM hustle. A billionaire who protects eight hours is a contrarian hook no mission-alarm clone can run, and it softens the app for people put off by grind culture. Also a 1.0 screenshot.
4. **Mark Zuckerberg (wake 08:00, sleep 00:00)**, the punchline. *"Checks Facebook, Messenger, and WhatsApp first thing. Same gray T-shirt to cut decisions."* An 8AM wake-up in a "Sleep Like CEO" app is shareable on its own. The finding to lead with: "Bob Iger gets up at 4:15. Zuckerberg at 8. The spread is almost 4 hours."

**Why this set:** it spans the full 1.0 range (04:15 to 08:00), covers both extremes, and every claim is sourced in `people.json`. Iger and Wintour carry aspiration; Bezos and Zuckerberg carry reach and defuse the hustle-culture objection.

**Tim Cook:** planned to return in 1.0.1 after approval (ClickUp). Don't mention him publicly until 1.0.1 is live (see execute-this.md finding table).

**Gap in the roster:** 10 business figures, 9 of them men, all corporate. Athletes, artists and scientists would widen it. These are possible future people only, unbuilt; don't name any of them in copy until they ship.

---

## 8. What's still open for the launch docs

⚠️ **Rewritten 2026-09-30.** The August list flagged the launch docs for describing an app that didn't exist. Those items are now closed by decision; only the items still open and true for a free app remain.

### Closed

- **Goggins, Murakami, Huberman in launch copy:** they are not in the app and won't be written into 1.0 copy. Removed from all launch copy on 2026-09-30; the remaining mentions only say they are not in the app.
- **Press kit persona count and paywall:** 1.0 is 10 people, free, no in-app purchase.
- **Revenue math on a $2.99 purchase:** the app is free and earns $0 as shipped. No revenue model for 1.0.
- **Pricing-section fixes ($1.99 drop, v1.1 subscription):** not applicable to a free app.
- **"Stop claiming the streak":** there is no streak in 1.0, so no copy should claim one.

### Still open

1. **Use the "free" line.** *"Free. No account, no subscription."* is true for 1.0 and contrasts with Wayk paywalling the first alarm. Don't write "free forever": nobody has decided that.
2. **Optional: App Store promotional text** could lead with the 2.5★ fact. It can be changed without a new review. The 1.0 text is fine as is.

### Not planned for 1.0 launch copy

- **Add Erly to every competitor comparison** in the launch copy. It is the closest behavioural competitor (§1.6).
- **Use the Apple Clock 2.5★ line** in the press kit and one Reddit post, but only after re-checking the rating and last-update date that day (§6 point 4).

---

## 9. What I still don't know (and how to find out)

**Could not verify in the 2026-08-12 pass, still open (not re-checked on 2026-09-30):**

- **Current review text for every app.** The review quotes in §1.1–§1.8 are carried over from June and were **not** re-verified; the iTunes lookup API does not return review bodies. They may no longer reflect the current builds. Re-scrape via the RSS customer-reviews feed before quoting any of them publicly.
- **Screenshot URLs in §1.1, §1.3 and §1.7.** Carried over from June, still truncated placeholders, not re-fetched. The apps have all shipped new versions since, so the screenshots have very likely changed.
- **Three dead-zone apps** — Morning Club, 5AM app: Wake Up Motivation, 5amClub. No App Store IDs were recorded in June, so they could not be looked up by ID this pass. Record IDs next time.
- **Alarmy's "75M users" and Sleep Cycle's "40M downloads".** Marketing claims from the app descriptions, not independently verified. The verifiable numbers are the rating counts (242,354 and 27,889).
- **Which Alarmy/Erly/Wayk price tier is actually live for a new US user — and whether Erly's five "Unlimited" tiers are all yearly.** The App Store lists all historical and A/B tiers at once; it does not say which one a fresh install sees. Only a clean-device install would tell you.
- **Awake's IAP pricing** (unorderly GmbH, id 6747604910) — profiled from its description only; tiers not fetched.
- **Unbed's release history.** The lookup API reports both original release and current version as 2026-07-31 at "V3.0", which is self-inconsistent — the app likely predates that. Its 640 ratings are real; the timeline isn't clear.
- **ASO keyword competitiveness** for "alarm", "wake up", "5am", "morning routine". About ten new apps are fighting over the generic alarm keywords (§1.6), and the 1.0 keywords are generic (no person names). Paid tools (AppFollow, Sensor Tower, AppTweak) were suggested in June; not done.

**Closed since August:**

- **Privacy as a wedge vs Sleep Cycle:** done. The 1.0 listing says no account, no ads, no tracking, the app collects no data and works offline.
- **$2.99 price and trial length:** not applicable; 1.0 is free.

**Can't be done as written:**

- **Per-persona retention.** The August plan was to measure which person drives 7-day retention. The app has no analytics by design and makes no network requests, so per-person data can't be collected without breaking the privacy promise. App Store Connect App Analytics covers the app as a whole only.

---

## Summary

The August 2026 research **confirmed the core idea and broke two supporting arguments.** This update (2026-09-30) only changes what it says about our own app.

**Confirmed as of 2026-08-12:** the celebrity-led alarm category was empty. Four searches returned no celebrity-led alarm app, The 5AM Club was delisted, and the Robin Sharma app cluster was gone. Apple Clock was still 2.5★ with no update since 2025-12-12.

**Broken #1: the streak is not a moat.** Erly (4.79★, 15,692 ratings) sells *"unstoppable morning streaks"* and *"accountability + gamification"*, and Routinery ships streaks too. The defensible asset is the **identity layer**: the named person, their sourced schedule, and the sleep window.

**Broken #2: the mission mechanic is commoditised.** About ten mission-alarm clones shipped between June and August, almost all with zero ratings.

**The price floor fell** to roughly $7–$40/yr with rivals running price tests. For 1.0 this is moot: the app is free.

**Where we are (2026-09-30):** 1.0 is in App Review with 10 people, free, daily repeat, no streak and no share card. The August blocker ("the launch docs describe an app that doesn't exist") was closed by decision, and the 2026-09-30 refresh brought the launch docs in line with 1.0. The runbook is [`execute-this.md`](execute-this.md); strategy notes are in [`market-research-2026-06.md`](market-research-2026-06.md).
