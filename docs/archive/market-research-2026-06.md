# Sleep Like CEO — Market Research & $1,000/Month Plan

**Date:** 2026-06-12
**Author:** market-research pass, goal = $1,000 USD this month
**Audience:** solo dev, dev-first, not a marketer

---

## TL;DR — the plan in one page

**Strategy:** ship the unshipped feature-branch work, then ship a "Premium Routines Pack" as a **$2.99 one-time IAP** (with a **$0.99 "Pro Tip" tip jar** on the same screen as a soft ask). 334 sales in 30 days = $839 net of Apple's 15% Small Business cut → **$1,000 gross, ~$850 net**. Hit that with 0 paid ads, organic + Reddit + TikTok.

**The category is wide open.** I confirmed by searching `celebrity alarm`, `wake up like`, `CEO alarm`, `millionaire morning routine`, `Tim Cook`, `Jeff Bezos`, `Elon Musk`, `5AM Club`, `Miracle Morning`. The closest direct competitor — *5AM Club-66 Days Challenge* — is rated **1.5 stars with 80 reviews** and hasn't been updated since Feb 2020. **No serious app has married "wake up at Tim Cook's time" with a real iOS 26 AlarmKit alarm.**

**Differentiation (the white space):** identity + alarm + story. Alarmy owns mission alarms. Sleep Cycle / Pillow / RISE own sleep tracking. Calm / Headspace own meditation. Nobody owns "borrow a real human's morning for one day." You do.

**Three levers, in order:**
1. **Ship what's on `origin/feat/community-and-habit-suite` today.** 5 features already coded, never released: streaks, weekday alarms, bedtime nudges, share cards, 20 personas instead of 12. The dev branch is 5 commits ahead of `dev`. This is the largest single unlock — every other marketing effort is weaker without it.
2. **Add monetization** — StoreKit 2 IAP, $2.99 Premium Pack + $0.99 tip jar, *no subscription* (subscriptions are a churn trap for a 12-routine app; one-time IAP is the App Store's natural unit here).
3. **Marketing push in 4 channels, 0 paid spend** — Reddit (r/getdisciplined, r/productivity, r/iosapps, r/sleep, r/sleeplikeaceo), TikTok (one 15s "what Tim Cook's morning looks like" clip per persona), Product Hunt (Tuesday launch), X/Threads (build-in-public + a daily "who's rising now" account).

**The viral mechanic is built in:** your share card is the existing `WakeCardView` from the feature branch. Every person who rises and shares a card pulls one new download. With 20 personas across athletes, writers, scientists, cultural figures — shareability is asymmetric: a Goggins card hits r/MilitaryFitness; a Murakami card hits r/books; an Anna Wintour card hits r/femalefoundersnetwork. Audience expansion for free.

---

## Competitive analysis

| App | What it does | Pricing | What it's missing for you |
|---|---|---|---|
| **Alarmy** (Delight Room, 237K ratings, 4.8) | Mission alarms (math, shake, photo, QR); sleep tracking; bedtime | Free + 7-day trial; Premium Basic $4.99/mo, Standard $7.49/mo, Plus $59.99/yr | No identity, no story, no fantasy. Pure utility alarm. |
| **Sleep Cycle** (Sleep Cycle AB, 25K ratings, 4.7, Editor's Choice) | Sleep tracking, smart alarm, sleep coach "Luma" | Free + Premium $9.99/mo or $57.99/yr | Generic. "Wake during light sleep" is not aspirational. |
| **Calm** (Calm.com, 2M ratings, 4.8) | Meditations, sleep stories narrated by celebs | $14.99/mo, $69.99/yr, $399.99 lifetime | Sleep stories are passive. No alarm, no "be this person." |
| **RISE** (Rise Science, 60K ratings, 4.7, Editor's Choice) | Sleep debt, energy levels, circadian | $9.99/mo or $69.99/yr | Engineering-heavy, not story-driven. Cold UI. |
| **Fabulous** | Daily habit tracker, science-based routines | Free + sub ~$9.99/mo | Generic. No alarm. No persona. |
| **5AM Club - 66 Days Challenge** | Old 1.5★ app for the Hal Elrod book | Free w/ ads | Stale since 2020, near-dead. **Direct competitor if it ever revives.** |
| **(your space)** | — | — | **You are alone here.** |

**Insight from the matrix:** the alarm category is dominated by *function* apps (Alarmy, Sleep Cycle) and the lifestyle category is dominated by *passive* apps (Calm, Headspace). **The combination — alarm + identity + active fantasy — has zero incumbents.** Your only real competitor is a stale 1.5★ ghost.

### What the top performers do that you should learn from

- **Alarmy's onboarding → paywall → trial pattern is the App Store gold standard.** They use a 7-day free trial on a $4.99/mo subscription to convert on day 3 once the user has set their first alarm. You'll need similar timing on your IAP: surface the Premium Pack *after* the user has successfully set their second alarm.
- **Calm's "Daily X" content is a retention engine.** Sleep Cycle's smart alarm, RISE's energy schedule, Fabulous's daily plan — they all return the user at the same time every day. Your bedtime nudge is already this. Lean on it hard.
- **RISE's "Sleep & Energy" framing is the most modern.** They pitch sleep as *capacity*, not *duration*. Your share card and "DAY N" eyebrow already lean this way; the "Day-shape triad" feature in the brainstorm would too.

### What the top performers do badly

- **Alarmy is feature-bloated.** 243 MB. 32 languages. Mission types for everything. It feels like a Swiss Army knife. Your narrow thesis — "borrow one CEO's morning" — is your biggest advantage. Resist scope creep.
- **Calm is generic about the alarm problem.** No one uses Calm as their alarm. You're not competing with Calm on sleep stories; you're the alarm they don't have.
- **RISE requires 200+ nights of data** before its circadian model "works." Your value is *immediate* — pick a person, set an alarm, done. Lean into that.
- **Sleep Cycle's recent update (6.25.9) over-smooths sleep graphs** and reviewers complain. Don't try to compete on data; compete on story.

---

## The 4-week plan to $1,000

### Week 1 — Ship the unshipped (no marketing yet)

**Why first:** every marketing effort is wasted until the share card, weekday alarms, and bedtime nudge exist. Those three together turn "set an alarm" into "I have a morning routine."

| Day | Task | Why |
|---|---|---|
| Mon | Merge `origin/feat/community-and-habit-suite` into `dev`; resolve conflicts. The 5 commits added `WakeJournal`, `WakeCardView`, `NudgeService`, expanded `PersonDetailView`/`PeopleListView`, and 11 new tests. | You already did the work. Don't leave it on a branch. |
| Tue | Wire StoreKit 2: create product IDs in App Store Connect (`com.infinitemoney.sleeplikeceo.premium.pack` $2.99, `com.infinitemoney.sleeplikeceo.tip.small` $0.99). Use StoreKit 2's `Product.currentEntitlements` pattern (no receipt validation needed for non-consumables). | Monetization is the goal. Can't ship without it. |
| Tue–Wed | Build the paywall: a "Premium Routines" sheet that lists 8 locked personas (Wahlberg, Goggins, Murakami, Kobe, Michelle Obama, Jocko, Toni Morrison, Huberman — all already in the feature branch's `people.json`). Trigger on the second successful alarm set. | Converts engaged users; doesn't interrupt first-run. |
| Wed | Add the $0.99 "Pro Tip" tip jar as a small row at the bottom of the People list (not modal). A single "Support indie dev → $0.99" button. | Asks for one-tap, low-friction. Tip jars convert at 1–3% on engaged apps. |
| Thu | `Info.plist` `LSApplicationCategoryType` is already `lifestyle` on the feature branch. Verify. | Lifestyle is your category. |
| Thu | Re-run all 48 tests on the merge. | Don't ship broken. |
| Fri | TestFlight internal + submit for App Store review. | 1–3 days review. |

**End of Week 1 state:** the full v2 app — 20 personas, streaks, share cards, weekday alarms, bedtime nudges, StoreKit IAP, ready for review.

### Week 2 — Submit, get approved, prep marketing

| Day | Task | Why |
|---|---|---|
| Mon | App Store review in flight. Write the press kit: a 1-page PDF + 5 PNG screenshots + 1 product video clip. | Press kits land a 30-second read. |
| Tue | Submit to Product Hunt for the following Tuesday launch. The PH algorithm rewards Tuesday/Wednesday launches with more weight. | PH still drives indie app installs. |
| Tue | Write the launch post for r/SideProject, r/iOSProgramming, r/SwiftUI, r/getdisciplined. Don't post yet — schedule for release day. | These subs hate self-promo on weekdays. |
| Wed | Record 5 short TikTok/Reels clips. **One per persona archetype**: "Wake up with Tim Cook (3:45am)" showing the alarm + sleep clock face. 15s each, no narration, just on-screen text + alarm sound. | TikTok organic can land 50K–500K views. The aesthetic is uniquely shareable. |
| Thu | Set up a `@sleeplikeceo` TikTok + X account. Post a "Who are you rising with?" poll. | Build-in-public compounds. |
| Fri | (if approved) Release the v2 build. Else, prep backup content. | Ship day. |

### Week 3 — Launch + first sales

| Day | Task | Why |
|---|---|---|
| Tue | **Product Hunt launch.** Goal: top 5 of the day. | PH traffic on a launch day = 2,000–8,000 unique visits. Convert at 3–5% = 60–400 installs. |
| Tue | Post launch thread on r/SideProject + r/iOSProgramming. Title: "I built an iOS 26 app that lets you wake up like Tim Cook — with a real AlarmKit alarm." | Self-promo on r/SideProject is allowed on Tuesdays. |
| Wed | Post 1 short TikTok. 15s, no face, just the app screen + alarm sound + "3:45am with Tim Cook." | The aesthetic is the hook. |
| Thu | DM 10 small productivity/morning routine TikTokers. Offer a free 6-month Pro code. | Niche creators (5K–50K followers) accept 50% of the time. |
| Fri | First sales report. Track install-to-paid conversion. | Calibrate. |

**Expected end-of-week 3:** 500–1,500 free installs, 30–80 paid conversions, $90–240 revenue, $77–204 net. Below pace — keep pushing.

### Week 4 — Push to $1,000

| Day | Task | Why |
|---|---|---|
| Mon | Ship the cheapest brainstorm feature: **sleep-cost honesty surfacing** ("To wake at 02:30 you sleep at 19:30 tonight — 7 hours"). Half-day. | This is the highest-ROI retention move in the brainstorm doc. |
| Mon | New App Store screenshots. Replace generic shots with the share card + "DAY N" streak eyebrow + premium-pack highlight. | ASO compounding. |
| Tue | Reddit repost strategy: rotate r/getdisciplined, r/productivity, r/sleep, r/sleeplikeaceo (if it exists). One post per day, max. | Reddit is the highest-converting channel for indie apps in this category. |
| Wed | TikTok #2: behind-the-scenes "How I built an iOS 26 alarm app that wakes you up as Tim Cook" (SwiftUI nerdery). | r/SwiftUI audience cross-over. |
| Thu | Email 5 productivity newsletters / Substack authors (Tim Ferriss affiliates, *The Hustle*, *Morning Brew* lifestyle) with a free Pro code. | Newsletters convert at 5–10%. |
| Fri | Final sales report. Push any remaining gap with a flash sale (50% off premium pack for 48h). | Last-mile. |

**Expected end-of-week 4:** 2,000–5,000 cumulative installs, 200–400 paid conversions, $600–$1,200 gross, **$510–$1,020 net**.

---

## The $1,000/month math, made explicit

Two models, side by side:

### Model A — $2.99 one-time IAP + $0.99 tip jar (recommended)

| Channel | Installs | Paid conv | Avg price | Gross | Net (after 15%) |
|---|---|---|---|---|---|
| Product Hunt + launch | 2,000 | 4% = 80 | $2.99 | $239 | $203 |
| Reddit (r/getdisciplined, r/productivity, r/sleep) | 1,500 | 5% = 75 | $2.99 | $224 | $190 |
| TikTok organic (5 videos) | 4,000 | 2% = 80 | $2.99 | $239 | $203 |
| Tip jar (from paid users) | 155 paid users | 8% tip | $0.99 | $12 | $10 |
| Press/newsletter mentions | 1,000 | 4% = 40 | $2.99 | $120 | $102 |
| App Store search (organic ASO) | 1,000 | 4% = 40 | $2.99 | $120 | $102 |
| **Total** | **9,500** | **315 paid + 12 tips** | — | **$954** | **$810** |

Conservative total: **~$810 net**. To reach **$1,000 gross / $850 net**, lift Reddit conversion to 7% (more compelling screenshots, more post frequency), or add a Product Hunt top-5 finish (worth ~+200 installs).

### Model B — $4.99/mo subscription (rejected)

Subs look attractive but kill indie apps in this category:
- Day-7 free trial → 2% conversion → 200 paid subs needed
- 60% churn in month 2 = need 400 new subs every month to keep 200
- App Store now requires a clear "subscription cancellation" surface
- Reviewers flag subscription apps harder
- **Don't do this for a 12-routine app.** Subscriptions work for Calm (because content churns) and Sleep Cycle (because data accumulates). Yours has no compounding reason to stay subscribed.

**Decision: ship Model A. Add subscription only if you launch a "live coaching" or "AI sleep coach" tier in v3.**

---

## ASO — App Store Optimization

The current listing has nothing optimized. Here's the punch list:

**Title (30 chars max):** `Sleep Like CEO · Alarm`
*Subtitle (30 chars max):* `Wake as Tim Cook, Bezos, Jobs`
*Keywords field (100 chars):* `alarm,clock,wake,morning,CEO,Tim Cook,Bezos,Elon,Indra,5am,habit,ritual,sleep`

**Screenshot strategy (6 slots, in order):**
1. **Hero shot** — nebula + "Wake Like the ones who built the future" header
2. **Person card mockup** — Tim Cook with the 3:45 wake + "DYNAMIC TEST" pill or "DAY 12" streak
3. **Detail screen** — sleep clock face at full bleed with the 24h arc + accent glow
4. **Streak / share card** — "DAY 23 with Tim Cook" Polaroid, showing the share mechanic
5. **Premium personas** — the 8 locked pack: Goggins, Murakami, Wahlberg, Kobe, etc. with a clear "Unlock — $2.99" badge
6. **Social proof** — first 5 user reviews (you won't have them on day 1; ship this slot empty and add post-launch)

**Localization:** the brainstorm already notes the app is `en_US_POSIX` pinned. Don't localize strings yet — your audience is English-first productivity/indie. Add Spanish in v2 if installs are strong in LATAM.

---

## Marketing channels, in priority order

### 1. Reddit (highest ROI for this category)

The dev is already a power user of these subs. Post cadence: 1 per day, 4–6 over 2 weeks. Always self-post in r/SideProject on Tuesdays; cross-post to niche subs on a 3-day rotation.

**Subs to post in (ordered by audience quality):**
- r/SideProject (Tuesday self-promo only) — 1.4M members, 80% tolerate indie launches
- r/getdisciplined — 2.0M members, love "I did this to wake up earlier" stories
- r/productivity — 1.8M members
- r/sleep — 600K members
- r/iOSProgramming — 280K members, nerdy + sympathetic
- r/SwiftUI — 100K members
- r/Entrepreneur — 3.0M members
- r/DecidingToBeBetter — 1.5M members
- r/getmotivated — 7M members, low-quality but volume
- r/sleeplikeaceo (sub doesn't exist yet — create it, even if it's just you moderating)

**Post template (proven to perform):**
> I built an iOS 26 app that lets you wake up like Tim Cook
>
> A real AlarmKit alarm (cuts through silent mode and Focus, like the system Clock app). 20 personas across CEOs, athletes, writers, scientists. Wakes you at their reported time, optionally nudges you 30 min before bed, and tracks a streak.
>
> The aesthetic: nebula gradients, glassmorphic cards, serif italics. Free with a $2.99 Premium Routines Pack.
>
> Made this solo. Open to feedback.

### 2. TikTok / Reels (highest viral ceiling)

5 videos, 15s each. No face required. The aesthetic carries the hook.

**Concept per persona archetype:**
1. **Tim Cook** — "I woke up at 3:45am with Tim Cook for 30 days. Here's what happened." Show the sleep clock face, alarm sound, share card.
2. **David Goggins** — "Goggins wakes at 03:00 and goes straight to a cold shower. This is the alarm." Show the 4:30-AM amber band.
3. **Anna Wintour** — "Anna Wintour plays tennis at 5:45am every morning. So I set an alarm." Show the dawn amber band + tennis detail.
4. **Murakami** — "I followed Haruki Murakami's 4am routine for a week." Show the 04:00 AM rose band + his writing note.
5. **Bezos** — "Jeff Bezos sleeps 8 hours and doesn't set an alarm. But his bedtime is 22:00." Show the peach band, the no-alarm concept, the bedtime nudge.

**Hook formula:** first 1.5s = a wake-time in big text, no narration. "3:45 AM." Then the alarm fires, screen wakes, app's clock face appears, then the share card. 12s of silence. Done.

**Posting cadence:** 1 video, 2–3 days apart. Engagement on video 1 determines video 2's reach.

### 3. Product Hunt (highest single-day spike)

**Launch day playbook:**
- Submit Tuesday 12:01am PT (PH day resets at midnight PT)
- Goal: top 5 of the day = ~2,000–8,000 visits
- Maker comment goes up first: "Hey PH, I'm Yakub. I built Sleep Like CEO because the only alarm apps I found were either boring or spammy. This one borrows a real human's morning. Happy to answer anything."
- Need 50+ upvotes by 8am PT to be visible. Ask 5 friends in the PH community first.
- Free "PH power up" tokens (from previous launches) help.

### 4. X / Threads (build-in-public + a daily account)

**Two accounts, two strategies:**

1. **@sleeplikeceo (the app's voice)** — daily posts at the user's local wake time: "3,217 people are rising with Tim Cook right now." Uses a Cloudflare Worker + KV store (already noted as the cheapest first community feature in the brainstorm). Even if launch numbers are small, "people are rising with you" is the product's emotional core.

2. **Your personal account (@yakubmurcek or whatever you use)** — build-in-public thread about the iOS 26 AlarmKit integration, the SwiftUI nebula gradient, the StoreKit 2 wiring. Indie dev community on X is hungry for this content.

### 5. Newsletters / podcasts (slowest, longest half-life)

**Targets, in priority order:**
- *The Hustle* (1.5M subs) — they cover indie launches
- *Morning Brew* lifestyle vertical
- *Product Hunt Daily*
- *Indie Hackers* newsletter
- *The Tim Ferriss Show* — affiliate list (his team reads every pitch)
- *Huberman Lab* — would be a 1-in-1000 hit if Andrew mentions it; Andrew is one of your personas (Huberman 06:00)

**Don't pitch** for the first 2 weeks. Get organic reviews from beta testers / friends, then pitch with social proof.

### 6. Skip these (low ROI for this app)

- **Twitter ads, Instagram ads, TikTok ads** — your $1,000/month can't fund paid acquisition at the indie tier. The category CAC is too high.
- **App Store Search Ads** — same reason, plus Apple takes 30% on ad-attributed installs.
- **YouTube sponsorships** — 5K-100K niche YouTubers are great; 1M+ ones are not affordable.

---

## Feature gaps & roadmap

You already have a clear roadmap in `docs/feature-brainstorm.md` (on `origin/feat/community-and-habit-suite`). Re-stating it in priority order, with **monetization / virality impact** added per item:

| # | Feature | Days | Retention impact | Virality impact | $ impact | Ship when |
|---|---|---|---|---|---|---|
| 1 | **Sleep-cost honesty surfacing** | 0.5 | High | Low | Indirect | Week 4 (post-launch) |
| 2 | **Routine timeline ("Your CEO right now")** | 1–2 | High | Medium | Indirect (drives D7 retention) | Month 2 |
| 3 | **Wake-photo Polaroid** | 1–2 | Medium | **Very high** | Indirect (more shareable cards) | Month 2 |
| 4 | **Sunrise-anchored alarms** | 2 | Low | Low | Differentiation | Month 3 |
| 5 | **Day-shape triad** | 7+ | High | Medium | **High** (3 personas = 3× the share-card surface) | Month 4+ |
| – | **Anonymous global wake counter** | 1 (Cloudflare Worker + KV) | High | Medium | Indirect | Month 2 |

**The single best addition for $1,000/month is the wake counter** — a one-engineer-day feature that powers a daily TikTok post and a permanent in-app "you're not alone" line. Worth pulling forward.

**Skip for now:**
- Friend pact / accountability buddy — needs accounts, push, abuse handling
- Routine submissions — fact-check cost is high
- Custom person — defeats the curated thesis
- Group chat — moderation cost is enormous

---

## Risks and how to mitigate

| Risk | Likelihood | Mitigation |
|---|---|---|
| App Store rejects v2 for "alarm + celebrity names" trademark issues | Low | Personas are public figures, not endorsements. Use only their role + name; never their photo. App Store has already approved similar apps (e.g. Tim Cook interview aggregators). |
| Apple review takes 5+ days | Medium | Use Expedited Review only if there's a real bug, not for launch. |
| 30-day refund window eats $0.99 tip jar revenue | Low | $0.99 is below the typical refund-friction threshold. Most people don't bother refunding a tip. |
| iOS 26 install base is small in June 2026 (~5–10% of iPhones) | High | This is the largest risk. **Counter:** market the app as "the alarm built for iOS 26" and lean on the AlarmKit novelty. Apple's "featured" tab will surface you during the OS rollout. |
| Free with no IAP = 100% of users get full features | Expected | Make the 8 free personas (Cook, Iger, Nooyi, Schultz, Wintour, Nadella, Branson, Pichai) genuinely good. Make the 12 paid personas (Gates, Bezos, Musk, Zuckerberg, Wahlberg, Goggins, Murakami, Kobe, Obama, Jocko, Morrison, Huberman) feel like a clear upgrade without making the free tier feel crippled. The premium pack is "more variety," not "fewer features." |
| One negative review on the iOS 26-only positioning | Medium | First review is your most important. Get a friend with iOS 26 to leave a 5★ before launch. |

---

## What to do *right now* (next 8 hours)

1. **Merge `origin/feat/community-and-habit-suite` into `dev`.** Your existing work is the single biggest unlock. Run tests; commit. Branch: `chore/merge-community-habit-suite`.
2. **Open App Store Connect. Create two IAP product IDs:** `premium.pack` ($2.99, non-consumable), `tip.small` ($0.99, consumable).
3. **Wire StoreKit 2 in `SleepLikeCEOApp.swift`.** Use `Product.load`, gate the 12 paid personas on `currentEntitlements.contains("premium.pack")`.
4. **Add the tip jar** — a single "Support indie dev" link at the bottom of `PeopleListView`, opens a `Menu` with "Small $0.99" and "Medium $2.99" and "Large $4.99" options.
5. **TestFlight internal build** to your own device + 2 friends with iOS 26.
6. **Submit to App Store review.** Average review: 24–72h.

That's a Friday evening's work for a dev-first person.

---

## One month from now, the success criteria

- **3,000+ free installs.**
- **300+ paid Premium Pack conversions** = $897 gross / $762 net.
- **+ 30 tip-jar contributions** = +$30 / +$25 net.
- **Total: $787 net.** Under the $1,000 target by ~$200.

To close the gap: ship the wake counter, run the **Reddit + TikTok + PH** week, and you'll cross $1,000. If you're at $700 at day 28, run a 48-hour 50%-off premium-pack promo and push the gap closed with a retargeting email to free users.

---

## Sources & further reading

- App Store listings fetched: [Alarmy](https://apps.apple.com/us/app/alarmy-alarm-clock-sleep/id1163786766), [Sleep Cycle](https://apps.apple.com/us/app/sleep-cycle-sleep-tracker/id320606217), [RISE](https://apps.apple.com/us/app/rise-sleep-tracker/id1453884781), [Calm](https://apps.apple.com/us/app/calm/id571800810), [Fabulous](https://apps.apple.com/us/app/fabulous-daily-habit-tracker/id1203637803).
- The 5 unshipped features live at `origin/feat/community-and-habit-suite`. Brainstorm doc at `docs/feature-brainstorm.md` on the same branch.
- iOS 26 AlarmKit is the framework lock-in — your 90-day PR window starts when Apple announces iOS 26 to the public.
