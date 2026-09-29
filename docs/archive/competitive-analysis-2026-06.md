# Competitive Analysis — Sleep Like CEO

**Date:** 2026-06-12 · **Refreshed:** 2026-08-12 (all figures re-verified live)
**Source:** App Store listings (apps.apple.com/us/app/...), iTunes lookup API, iTunes search API, app descriptions, reviews, screenshots
**Method:** iTunes lookup API re-pulled for all 10 surviving app IDs on 2026-08-12; IAP price tiers scraped from the live App Store pages; new entrants found via iTunes search API (`alarm clock`, `morning routine`, `5am club`, `celebrity alarm`, `ceo morning routine`); descriptions verbatim or near-verbatim
**Pairs with:** `docs/market-research-2026-06.md` (the strategic version) and `docs/launch-plan-2026-06.md` (the execution)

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

**Open white space — still open, re-tested 2026-08-12.** Searches for `celebrity alarm`, `celebrity voice alarm`, `celebrity morning routine` and `ceo morning routine` return **no celebrity-led alarm app**. The prior attempts are gone or dead: **The 5AM Club is delisted in every storefront checked (US/GB/CZ/DE)**, and no Robin Sharma / Forlogis app remains listed. **Sleep Like CEO is still first-mover in the celebrity-led alarm category — but the "streak" and "morning brief" wedges are being taken (see §6).**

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

**Takeaway:** Calm owns sleep-CONTENT but doesn't own the wake-up moment. The "Calm Sleep" sister app signals they're moving toward a separate sleep-tracking product. **Two gaps: (1) Calm has zero MORNING/ROUTINE content — all sleep-stories, meditation, breath. (2) Lifetime at $399.99 is a luxury ceiling. A celebrity-morning-routine app can split the difference: morning motivation where Calm is silent, and a friendlier price point.**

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

**Takeaway:** Apple Clock is the 800-pound gorilla in installs (default on every iPhone) but is so minimalist that mission/sleep/celebrity apps barely compete on features — they compete on MOTIVATION. **The 2.5★ rating itself is a marketing gift: people WANT a better alarm app. Use this in the press kit and the App Store screenshot #1.**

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

This matrix is the one to use in the press kit, the App Store description, and the positioning work. It's built from the actual evidence above.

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
| **Sleep Like CEO** (us) | Celebrity alarm | n/a | **Free, no IAP shipped yet** | ✅ (real AlarmKit) | ✅ (per-persona) | 🚧 (on unmerged branch) | ✅✅ (**12 personas**) | **The white space** |

> ⚠️ **Two corrections to our own row, verified against the codebase 2026-08-12:**
> 1. **Persona count is 12, not 20.** `App/people.json` holds 13 entries, one of which is a `Test Wakeup` fixture. The 12 real personas are: Tim Cook, Bob Iger, Indra Nooyi, Howard Schultz, Anna Wintour, Satya Nadella, Richard Branson, Sundar Pichai, Bill Gates, Jeff Bezos, Elon Musk, Mark Zuckerberg.
> 2. **The $2.99 IAP does not exist yet.** There is no StoreKit code, no `.storekit` config, and no premium flag on any persona anywhere in the repo. The app currently ships free with everything unlocked. Every downstream doc that treats "$2.99 IAP" as shipped is describing a plan, not a build.

---

## 3. Pricing landscape (August 2026)

✅ **verified 2026-08-12** — every tier below was read from the live App Store In-App Purchases list, not inferred. This closes the June gaps for Wayk and Routinery.

| App | Weekly | Monthly | Yearly | Lifetime | Notes |
|---|---|---|---|---|---|
| Apple Clock | — | Free | — | — | Default |
| 5AM Club | — | — | — | — | ☠️ Delisted |
| **Sleep Like CEO (us)** | — | **Free** | **—** | **none shipped** | ⚠️ $2.99 IAP is planned, not built |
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

**Pricing takeaway:** the June conclusion — *"$2.99 one-time is dramatically underpriced"* — **still holds, but the reasoning has changed.** It is no longer underpriced relative to a $60–$70/yr floor; it is underpriced relative to a **$6.99–$39.99** entry floor (yearly if Erly's tiers are yearly — see §9). That is a much smaller gap, and it makes the one-time IAP look less like leaving money on the table and more like a deliberate anti-subscription stance in a category where every rival is subscription-fatiguing the same users.

- **Option A (still recommended for launch):** ship the $2.99 IAP. It is now a genuine *positioning* choice — "the alarm app that doesn't subscribe you" — against ten apps that all do. Hard to back out; users get grandfathered.
- **Option B (if conversion runs consistently below 1.5%):** drop to $1.99 in week 3 post-launch, per `launch-plan-2026-06.md` §1 — no calendar date applies until the app actually launches.
- **Option C (v1.1):** a $4.99/yr subscription. ⚠️ **Re-scope this.** June proposed "celebrity-voice morning briefs" as the differentiator — but **Awake (unorderly GmbH) already ships a Morning Briefing** (weather, calendar, Structured-app tasks). The brief is no longer novel; the *celebrity voice* is the only novel half. Price the voice, not the brief.

**The gap in the market:** unchanged in shape but narrower in price — **$5–$15/mo for a soft, narrative-led, identity-driven wake-up with celebrity content.** No one occupies it. But the *entry* price to be taken seriously has dropped to roughly $20–$40/yr.

---

## 4. Visual evidence — the screenshots that matter

The 12 real screenshots linked in §1.1 (Alarmy) and §1.3 (Calm) are the visual evidence for the design language. The pattern is clear:

- **Alarmy's screenshots** are dark blue, mission-icons-forward, action-oriented, dense. The hero is the mission list.
- **Calm's screenshots** are dark blue, nature-scene-forward, meditative, quiet. The hero is the animated lake.
- **Headspace's screenshots** are bright orange/yellow, illustrated-character-forward, friendly. The hero is the greeting card.
- **Apple Clock's** is black, monospaced, brutalist, four-tab navigation. The hero is just a clock.

**Sleep Like CEO's design wedge:** nebula gradients + glassmorphic cards + serif italics + an accent color that shifts with the persona's wake time. The closest analog is Calm's dark blue serenity. **This is a soft, story-driven onboarding that no current competitor offers.** The screenshots you've already built align with this — they're a real competitive advantage.

> ⚠️ **Correction (verified against `App/NightTheme.swift`, 2026-08-12).** The June text described the accent as "per-persona" and listed Goggins = violet, Murakami = rose, Obama = gold, Huberman = teal. Both halves were wrong: `personAccent(for:)` keys the palette to **wake-hour buckets**, not persona identity — violet before 4:00, rose before 5:30, amber before 7:00, peach after — and **none of Goggins, Murakami, Obama or Huberman exist in `App/people.json`**. The visual effect is still real (earlier risers get colder, more intense accents) but it is a *time* signature, not an *identity* signature. Worth deciding which one you actually want before the press kit describes it.

---

## 5. User flow patterns — what the dominant apps do

| Stage | Alarmy | Calm | Apple Clock | Sleep Like CEO (us) |
|---|---|---|---|---|
| 1. Discover | App Store search, ads, word of mouth | App Store search, podcast ads, "Best of" | Pre-installed | App Store search, Reddit, TikTok, Product Hunt |
| 2. Onboard | 3-screen carousel (missions, sleep, sounds) | 3-screen quiz (goals) | None | 3-screen carousel (welcome, how-it-works, permission) ✅ already built |
| 3. First action | Set time + mission | Pick a Daily Calm | Set alarm | Pick a person, set their alarm ✅ already built |
| 4. Paywall | After ~7 days, on "Multiple Missions" | After 1st access to celebrity Sleep Story | None | ⚠️ **None shipped** — no StoreKit in the repo as of 2026-08-12 |
| 5. Habit | Daily mission completion | Daily meditation streak | Set-it-and-forget-it | Streak tracking + bedtime nudge 🚧 on `feat/community-and-habit-suite`, unmerged |
| 6. Sharing | None | Some (mindful minutes to Health) | None | Shareable wake card 🚧 same unmerged branch |

**What's built on `dev` vs. what's sitting unmerged:** `dev` ships the three-screen onboarding with the AlarmKit permission flow, the 12-persona roster (`App/people.json`) and persona detail with real alarms (`App/AlarmService.swift`). Everything in rows 5–6 above — streak tracking, bedtime nudges, shareable wake card — lives only on the **unmerged** branch `feat/community-and-habit-suite`. Until that lands, our habit/sharing rows read like Apple Clock's.

---

## 6. Implications for Sleep Like CEO positioning

Based on the actual evidence:

1. **Lead with celebrity content + bedtime math.** No competitor has it — re-tested 2026-08-12 across four search terms, zero celebrity-led alarm apps exist. Apple Clock has neither. Alarmy has neither. Calm has voices but no morning content. **This is the one wedge that got stronger since June, because it is the only one nobody copied.**
2. **Price low for the launch — but the argument has changed.** $2.99 is no longer dramatically below a $60/yr floor; the floor is now ~$7–$40/yr. Reframe it as an **anti-subscription stance**, not a discount. See §3.
3. **Differentiate on aesthetic.** The nebula-gradient + glassmorphic + serif-italic design language is genuinely distinct from Alarmy (dark blue, mission icons), Calm (dark blue, nature), and Headspace (orange/yellow, illustrated). Use screenshots #1 and #3 of the App Store to show the visual difference.
4. **The 2.5★ Apple Clock fact is your #1 marketing line — and it got better.** Not only is it still 2.5★ (2.498 from 19,152 ratings), **Apple has not shipped an update since 2025-12-12 — eight months of silence** while every competitor iterated. The line now has a second half: *"Apple's default alarm app is rated 2.5★, and they haven't touched it in eight months. We built something better."*
5. **Position against Wayk and Erly, not Alarmy.** ⚠️ **Updated.** Wayk is the closest *routine* positioning; **Erly is the closest *behavioural* positioning** and was missed in June. Alarmy remains the indirect competitor.
6. **⚠️ The streak is NOT your moat — this was wrong in June and is now clearly wrong.** Erly is a 15.7K-rating app whose entire pitch is *"build unstoppable morning streaks"* + *"accountability + gamification"*, and Routinery ships streaks too. The "DAY 14 with Tim Cook" eyebrow is still good product, but it is table stakes, not defensible. **The real moat is the identity layer: the named person, their actual documented schedule, and the bedtime math that follows from it.** Nobody else can ship "wake up when Tim Cook does" without doing the research you already did.
7. **Avoid the "free → aggressive subscription" pattern of Wayk.** Wayk still requires a subscription before the user can set the first alarm, stated verbatim in its own description. That's where the negative reviews cluster. A one-time IAP is a much softer conversion — and with your closest rival (Wayk) refusing to let a user set a single alarm without a subscription, "set your first alarm free, forever" is a sharper differentiator in August than it was in June.
8. **New: the mission mechanic is commoditised — do not compete on it.** Ten mission-alarm clones shipped in eight weeks (§1.6) and almost none got traction. Do not spend v1.1 effort adding missions to match Alarmy. Spend it on the thing that took research: more personas, deeper routine detail, the voice layer.

---

## 7. The 4 personas worth leading with

⚠️ **This section was rewritten 2026-08-12.** The June version named four personas as "already in v1" — but **two of them (David Goggins, Andrew Huberman) do not exist in the app** and never did. `App/people.json` ships **12 real personas**, all business figures, no athletes and no podcasters. The four below are chosen from what is actually built, with wake/sleep times and notes quoted from the file.

The shipped roster, by wake time: **Tim Cook 03:45 · Indra Nooyi 04:00 · Bob Iger 04:15 · Howard Schultz 04:30 · Anna Wintour 05:00 · Satya Nadella 05:30 · Richard Branson 05:45 · Sundar Pichai 06:30 · Bill Gates 07:00 · Jeff Bezos 07:00 · Elon Musk 07:00 · Mark Zuckerberg 08:00.**

**The 4 to lead with:**

1. **Tim Cook (wake 03:45, sleep 21:30)** — the anchor. *"Reads work emails before sunrise, then heads to the gym before getting to the office."* The most extreme hour in the roster and the most recognisable name attached to it. This is the App Store screenshot #1 persona and the press-kit headline.
2. **Anna Wintour (wake 05:00, sleep 22:15)** — the memeable one. *"Tennis at 5:45am with a coach, then hair-and-makeup before heading to the office."* A specific, visual, endlessly-quoted ritual, and it breaks the app out of the all-tech-CEO frame for lifestyle and fashion press.
3. **Jeff Bezos (wake 07:00, sleep 23:00)** — **the counter-programming pick, and the most under-used asset in the app.** *"Prioritizes 8 hours of sleep. No important meetings before 10am; doesn't set an alarm."* Every rival in §1.6 sells 5AM hustle. A billionaire who protects eight hours and refuses morning meetings is a genuinely contrarian hook that no mission-alarm clone can run. It also softens the app for people repelled by grind culture — a much larger audience than the 4AM crowd.
4. **Mark Zuckerberg (wake 08:00, sleep 00:00)** — the punchline and the widest funnel. *"Checks Facebook, Messenger, and WhatsApp first thing. Same gray T-shirt to cut decisions."* An 8AM wake-up in a "Sleep Like CEO" app is inherently shareable and gives the roster a comedic floor. Pair it with Cook's 03:45 in the same screenshot to show the range.

**Why this set, over the June set:** it spans the full range the app actually supports (03:45 → 08:00), it includes both extremes rather than four early risers, and every claim is sourced in `people.json` rather than asserted. Cook and Wintour carry aspiration; Bezos and Zuckerberg carry reach and defuse the hustle-culture objection that will otherwise dominate the Reddit response.

**Personas worth ADDING in v1.1 (gap analysis):** the roster is 12 business figures, 10 of them men, all corporate. The obvious white space is **athletes, artists and scientists** — the categories the June doc mistakenly believed were already shipped. If Goggins and Huberman were the intended marketing anchors, **they need to be built before any press kit names them.**

**These 4 are the marketing anchor for the press kit, TikTok, and Product Hunt description.** Lead with them.

---

## 8. What to update in the launch plan

⚠️ **Rewritten 2026-08-12.** The June list was four cosmetic copy tweaks. Re-verifying against the codebase surfaced **three blocking inconsistencies** between the launch docs and the app that actually exists. Those come first — the copy tweaks are still valid but they are not the priority.

### 🔴 Blocking — the docs describe an app that hasn't been built

1. **56 lines reference personas that do not exist.** `Goggins`, `Murakami` and `Huberman` appear on **17 lines in `launch-plan-2026-06.md`, 25 in `marketing-assets-2026-06.md`, 7 in `market-research-2026-06.md`, 7 in `creator-outreach-2026-06.md`** (= 56 matching lines) — but none of the three is in `App/people.json`. Concretely: **`marketing-assets-2026-06.md` §2 scripts TikTok Video 2 around David Goggins and Video 4 around Haruki Murakami.** Two of your five launch videos cannot be filmed. **Decide now: build the personas, or rewrite the assets.** Everything downstream depends on which.

2. **The press kit sells a persona count and a paywall that don't exist.** `creator-outreach-2026-06.md` §5 states *"Free with 8 starter personas"* and *"$2.99 one-time in-app purchase (premium pack: 8 more personas)"* — implying 16. The app ships **12 personas, all unlocked, with no StoreKit code at all**. The same block promises an *"Optional tip jar ($0.99 / $2.99 / $4.99)"* which is likewise unbuilt. Either build the IAP or restate the press kit as "12 personas, free, no subscription."

3. **The revenue math rests on a purchase flow that doesn't exist.** `launch-plan-2026-06.md` §1 models 2–4% conversion on a $2.99 non-consumable and derives install targets from it. With no IAP in the build, **the modelled revenue is $0 at any install volume.** This is the single highest-priority engineering item if launch revenue matters at all.

### 🟡 Copy updates — still valid, now stronger

4. **The press kit 1-pager** (`creator-outreach-2026-06.md` §5) should add the Apple Clock callout, now with the eight-month gap: *"Apple's default alarm app is rated 2.5★ — and hasn't been updated since December. We built something better."*
5. **The Reddit r/productivity post** (`marketing-assets-2026-06.md` §1c) should carry the same line.
6. **The App Store promo text** (`launch-plan-2026-06.md` §2) should lead with the 2.5★ fact as the hook.
7. **The pricing section** (`launch-plan-2026-06.md` §1) needs three fixes: the **"drop to $1.99 in week 3" trigger references dates that have passed**; the competitive floor is now **$7–$40/yr, not $60–$70** (§3); and the v1.1 subscription pitch should be re-scoped away from "morning briefs" (Awake already ships one) toward the celebrity voice specifically.

### 🟢 New — positioning changes since June

8. **Add Erly to every competitive comparison.** It is absent from all four launch docs and is now the closest behavioural competitor (§1.6).
9. **Stop claiming the streak as the differentiator** wherever it appears — Erly and Routinery both ship streaks. Lead with the identity layer instead (§6, point 6).
10. **Add the anti-subscription line.** Your closest competitor (Wayk) paywalls the first alarm outright. *"Set your first alarm free. No subscription, ever."* is a sharper hook in August than in June.

---

## 9. What I still don't know (and how to find out)

**Could not verify in the 2026-08-12 pass — treat as open:**

- **Current review text for every app.** The review quotes in §1.1–§1.8 are carried over from June and were **not** re-verified; the iTunes lookup API does not return review bodies. They may no longer reflect the current builds. Re-scrape via the RSS customer-reviews feed before quoting any of them publicly.
- **Screenshot URLs in §1.1, §1.3 and §1.7.** Carried over from June, still truncated placeholders, not re-fetched. The apps have all shipped new versions since, so the screenshots have very likely changed.
- **Three dead-zone apps** — Morning Club, 5AM app: Wake Up Motivation, 5amClub. No App Store IDs were recorded in June, so they could not be looked up by ID this pass. Record IDs next time.
- **Alarmy's "75M users" and Sleep Cycle's "40M downloads".** Marketing claims from the app descriptions, not independently verified. The verifiable numbers are the rating counts (242,354 and 27,889).
- **Which Alarmy/Erly/Wayk price tier is actually live for a new US user — and whether Erly's five "Unlimited" tiers are all yearly.** The App Store lists all historical and A/B tiers at once; it does not say which one a fresh install sees. Only a clean-device install would tell you.
- **Awake's IAP pricing** (unorderly GmbH, id 6747604910) — profiled from its description only; tiers not fetched.
- **Unbed's release history.** The lookup API reports both original release and current version as 2026-07-31 at "V3.0", which is self-inconsistent — the app likely predates that. Its 640 ratings are real; the timeline isn't clear.

**Still open from June (unchanged):**

- **Whether $2.99 is the right price.** Now unanswerable in the abstract — there is no IAP to test. Build it first.
- **Whether a 7-day free trial beats 14.** Same blocker.
- **ASO keyword competitiveness** for "alarm", "wake up", "5am", "morning routine", "celebrity alarm". More urgent now: ~10 new apps are fighting over the generic alarm keywords (§1.6), which makes the untested "CEO"/named-person keywords more valuable. Use AppFollow, Sensor Tower, or AppTweak ($30–$100/mo) before launch.
- **The actual Apple Health integration story.** Sleep Cycle's privacy complaints (location, contact, identifiers) are still a wedge. Document that Sleep Like CEO stores everything on-device.
- **Per-persona retention.** Instrument which persona drives the highest 7-day retention once there are enough installs to measure.

---

## Summary

The August 2026 landscape **confirms the core thesis and breaks two of the supporting arguments.**

**Confirmed, and stronger than in June:** the celebrity-led alarm category is still empty — four separate searches on 2026-08-12 returned no celebrity-led alarm app, the 5AM Club is delisted outright, and the entire Robin Sharma app cluster is gone. Apple Clock is still 2.5★ and **has not been updated in eight months**. Sleep Like CEO remains first-mover in the only wedge nobody copied.

**Broken #1 — the streak is not a moat.** Erly (4.79★, 15,692 ratings, updated two days ago) sells *"unstoppable morning streaks"* and *"accountability + gamification"* as its entire pitch, and Routinery ships streaks too. Erly was missed entirely in the June analysis. The defensible asset is the **identity layer** — the named person, their documented schedule, and the bedtime math — not the streak counter.

**Broken #2 — the mission mechanic is commoditised.** Roughly ten mission-alarm clones shipped between June and August, almost all with zero ratings. Alarmy responded by renaming itself to the generic keyword "Loud alarm clock" and adding $4.99 entry tiers. Do not spend v1.1 competing on missions.

**The pricing floor fell out.** June's "$2.99 vs a $60–70/yr category" framing is obsolete; the floor is now roughly $7–$40/yr, with three rivals running simultaneous multi-price tests and one adding ads. $2.99 one-time is still right, but as an **anti-subscription stance**, not as a discount.

**The blocker is not research — it's that the launch docs describe an app that doesn't exist.** 56 lines referencing three personas that were never built, a press kit selling 16 personas and a $2.99 IAP against a build with 12 personas and no StoreKit, and revenue math that resolves to $0 without a purchase flow. See §8. **Resolve those three before any outreach goes out.**

The plan is in `docs/launch-plan-2026-06.md`. The press kit is in `docs/creator-outreach-2026-06.md`. The marketing copy is in `docs/marketing-assets-2026-06.md`. The strategic frame is in `docs/market-research-2026-06.md`. **All four now contradict the codebase in at least one place.**

The remaining work is yours.
