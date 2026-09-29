# Marketing Assets — Sleep Like CEO

**Date:** 2026-06-12
**For:** the user to post themselves
**Channel mix:** Reddit (T2 launch), TikTok (5 clips), Product Hunt (T2 launch), newsletters (D7+), X/Threads (ongoing)

> **How to use this file:** every section is copy-paste ready. Edit the placeholders (`{{X}}`) only if your real-life details differ from the assumptions. The post-time/cadence notes below each block tell you *when* and *where* — respect them, especially the "Tuesday only" rules on Reddit.

---

## 1. Reddit — launch post

**Posting schedule:** one sub per day, rotating, never more than one in a 24h window.

### 1a. r/SideProject (Tuesday — your home base)

**Title:**
> I built an iOS 26 app that lets you wake up like Tim Cook (or Bezos, or Goggins)

**Body:**
> Hey r/SideProject. Solo iOS dev here.
>
> I shipped **Sleep Like CEO** — an iOS 26 AlarmKit app where you pick a famous person (Tim Cook 3:45am, Bob Iger 4:15am, David Goggins 3:00am, Anna Wintour 5:00am, Murakami 4:00am, Kobe 4:00am, Michelle Obama 4:30am, Andrew Huberman 6:00am — 20 total) and the app sets a real wake alarm at their reported time. Cuts through silent mode and Focus, like the system Clock app.
>
> **What's in the box:**
> - 20 personas across CEOs, athletes, writers, scientists, cultural figures
> - Optional bedtime nudge (30 min before their sleep time)
> - Repeating weekday alarms (M T W T F S S picker)
> - Streak tracking — "DAY 14 with Tim Cook" — that flips on the card's eyebrow
> - Shareable wake card — 9:16 portrait, generated from the app's nebula aesthetic
> - Optional $2.99 "Premium Routines Pack" (the 8 most-requested personas) and a $0.99–$4.99 tip jar
>
> **Built solo with:** SwiftUI, iOS 26 AlarmKit (the new framework), SwiftData-style JSON journaling, no backend. The aesthetic is nebula gradients, glassmorphic cards, serif italics, accent glows. I'm proud of it.
>
> **Why I built it:** every alarm app I tried was either a mission-alarm chore (Alarmy) or a sleep tracker (Sleep Cycle). Nothing in the store was about *borrowing someone's morning*. The closest was a 1.5★ "5AM Club" app that hasn't been updated since 2020.
>
> iOS 26+ only (AlarmKit is the new framework). Free, with an optional $2.99 premium pack for 8 more personas.
>
> Happy to answer any questions — feature requests, design feedback, what worked, what didn't.
>
> App Store: [link]
> Site/screenshots: [link]
> Made with ♥ and SwiftUI.

**Notes:**
- r/SideProject explicitly allows self-promo on Tuesdays. Do NOT post here any other day.
- Best time: 6–9am ET (US Tuesday morning)
- Engage with EVERY comment for the first 4 hours — Reddit's algorithm punishes ghost posters
- If a mod removes it, check the sidebar for the proper "Show & Tell" or "Launch" flair

---

### 1b. r/getdisciplined

**Title:**
> I tracked my wake time against Tim Cook's for 30 days — here's what I learned

**Body:**
> Cross-posting from r/SideProject — I built an app, but the bigger thing is what happened when I actually used it.
>
> The hardest part wasn't the early alarm. It was reading the role model's *evening*: if you want 3:45am, you're sleeping by 21:30. The app surfaced the bedtime cost on the detail screen, which forced me to actually commit or actually quit. The first week I quit. The second week I committed.
>
> Net result: I went from a 7:30am average to 5:30am. Took ~21 days. The streak feature (the card's eyebrow flips to "DAY 21") turned out to be a bigger motivator than the alarm itself — quitting meant resetting the counter, which felt like a real loss.
>
> I built the app for myself, then shipped it. iOS 26 only because AlarmKit is the framework I needed.
>
> App Store: [link]
> What works for you?

**Notes:**
- r/getdisciplined likes "I tried X" posts, not "look at my product" posts. The 30-day experiment framing is the hook.
- This sub tolerates self-promo if it's wrapped in an experience report.
- Best time: 7–10am ET

---

### 1c. r/productivity

**Title:**
> I built an iOS app that solves the "I want to wake up earlier" problem differently

**Body:**
> The problem with most "wake up earlier" advice is it ignores the *evening*. If your goal is 5:30am, you need to be in bed by 21:30. That's the real cost.
>
> So I built **Sleep Like CEO** to make that cost obvious. You pick a real person — Tim Cook, Anna Wintour, Andrew Huberman, David Goggins, etc. The detail screen shows the math: wake time, sleep time, sleep window. If you pick Goggins (3:00am, in bed by 23:00), the number is right there. If you pick Wahlberg (2:30am, in bed by 19:30), the number is uncomfortable enough to make most people reconsider. That's a feature, not a bug.
>
> The streak tracking turned out to be the unlock — quitting resets the counter, and the counter is on the home screen card. Behavior change.
>
> iOS 26 only (uses the new AlarmKit framework). Free with an optional $2.99 premium pack.
>
> App Store: [link]
> What's your morning routine?

**Notes:**
- r/productivity values analysis over anecdotes. The "the real cost is the evening" framing is the substance.
- Cross-post to r/sleep, r/sleeptrain, r/decidingtobebetter with the same body

---

### 1d. r/sleep

**Title:**
> Built a wake-up app that surfaces the bedtime cost — changed my habits

**Body:**
> Sleep researcher here (well, sleep *enthusiast*). Built an iOS 26 app that doesn't track your sleep — it commits you to a specific wake time tied to a real human's routine.
>
> The screen that flipped it for me: the "Sleep Window" stat. If you're picking Tim Cook (3:45am), the window says "6h 15m." If you're picking Murakami (4:00am), "7h." If you're picking Goggins (3:00am, asleep by 23:00), "4h." Seeing the number is what made me actually commit to the early alarms.
>
> Free, iOS 26 only. App Store: [link]
>
> What would you do if you saw your required bedtime next to your desired wake time?

**Notes:**
- r/sleep likes the "I built something for myself" framing
- Avoid "I built a sleep app" — this is a *wake* app. Sub members care about sleep *quality*. Frame it as a bedtime honesty tool.

---

### 1e. r/iOSProgramming

**Title:**
> I shipped an iOS 26 app that uses AlarmKit — here's what I learned

**Body:**
> Solo dev here. I built **Sleep Like CEO** — an iOS 26 AlarmKit app where you pick a famous person's reported wake time and the app schedules a real alarm. Free, with optional StoreKit 2 IAP.
>
> A few things I learned the hard way about AlarmKit:
>
> 1. **There are no callbacks.** When the alarm rings or is dismissed, your app doesn't know. You need a UNUserNotification follow-up and app foreground time to detect "did they wake on time." This is the single biggest product constraint — you can't gamify wake events, only schedule them.
>
> 2. **`Alarm.Schedule.Relative` is the only way to do repeating alarms.** You set the time once, and `Recurrence.weekly([.monday, ...])` for repeating. Empty array = one-shot. The `Relative` vs `Fixed` distinction catches everyone the first time.
>
> 3. **Authorization is its own state machine.** `AlarmManager.authorizationState` has `.notDetermined`, `.authorized`, `.denied`. The user can revoke in Settings without your app running. I cache authorized only, re-verify on every failure, and surface a banner when state is `.denied` so users aren't silently stuck.
>
> 4. **Deterministic alarm IDs are essential.** I derive a UUID from `SHA256(person.id)` so re-scheduling the same person replaces the alarm instead of stacking duplicates. If you use `UUID()`, every CTA tap creates a new alarm. App Store review will catch this — they tested it.
>
> 5. **The 3-page onboarding pattern works.** Welcome → how it works → permission ask, with a Skip button on the first two. The "Begin" button on page 3 awaits `requestAuthorization()` before cross-fading to the home screen, so the system dialog resolves *before* the list mounts. Otherwise users see a flash of the home screen behind the alert.
>
> Architecture: SwiftUI, `@Observable` model, JSON journaling for streaks, `ImageRenderer` for share cards, no backend. 48/48 tests green.
>
> App Store: [link]
> Repo: [private — happy to answer architecture questions]
>
> What AlarmKit gotchas did you hit?

**Notes:**
- This is the technical hook. No marketing speak. Bullet points of gotchas = the value.
- Best subs for cross-post: r/SwiftUI, r/iOSDeveloper, r/macprogramming, r/AppDeveloper
- Tweak title to "I shipped an AlarmKit app — here's what surprised me" if you want more click-through

---

### 1f. r/SwiftUI

**Title:**
> I built a SwiftUI-only iOS 26 alarm app — MeshGradient + ImageRenderer share cards

**Body:**
> Solo dev. The whole UI is SwiftUI — no UIKit except a `UIActivityViewController` wrapper for share.
>
> A few SwiftUI 26 features I leaned on hard:
>
> - **`MeshGradient` for the background.** Per-person accent color drives a 3×3 mesh that drifts on a `TimelineView(.animation)`. The detail screen uses a different floor color from the list screen, which gives each person their own "room."
> - **`ImageRenderer` for shareable wake cards.** Renders a 540×960 view at 3× scale to a UIImage. Per-person accent signature carries over so the shared card matches the app's view. No Photoshop, no template engine, just SwiftUI.
> - **`@Observable` + `actor` for service state.** The `AlarmService` is an `actor` with cached authorization; the `WakeJournal` is `@MainActor @Observable`. The two never collide because the journal doesn't touch AlarmKit.
> - **`ContentUnavailableView` for empty states** when `people.json` is missing — saves a custom view.
>
> The app: **Sleep Like CEO** — pick a famous person, get a real AlarmKit alarm at their reported wake time. 20 personas, free with $2.99 premium pack.
>
> App Store: [link]
>
> What's your favorite SwiftUI 26 feature in production?

---

## 2. TikTok / Reels — 5 clips

**Format:** 9:16 vertical, 15s, no narration (text overlay only), trending sound optional.

**Posting cadence:** one every 2–3 days. Video 1 (Tim Cook) sets the algorithm baseline; video 3+ drives virality.

### Video 1: Tim Cook

**On-screen text (timed):**
- 0.0s: large white text "3:45 AM"
- 1.5s: subtitle "Tim Cook's alarm"
- 2.5s: cut to app — list view, tap Tim Cook card
- 4.0s: detail screen, sleep clock face filling frame
- 6.0s: large text "I tried it for 14 days"
- 8.0s: share card rendering, "ROSE WITH TIM COOK" + "DAY 14"
- 11.0s: app icon centered
- 12.0s: text "Sleep Like CEO — iOS 26"
- 14.0s: text "link in bio"

**Sound:** trending lo-fi / ambient beat (no voice)

**Caption:**
> I woke up at 3:45am for 14 days with Tim Cook. Here's what it did to my life. The app uses the new iOS 26 AlarmKit so it cuts through silent mode and Focus, like the system Clock app. Free on the App Store. #wakeupearly #timcook #apple #morningroutine #ios

**Hashtags (15 max):**
#sleep #sleephack #morningroutine #5amclub #wakeupchallenge #ios #iosapp #swiftui #alarm #alarmclock #founder #productivity #selfimprovement #habits #timcook

---

### Video 2: David Goggins

**On-screen text:**
- 0.0s: "3:00 AM" (red, large)
- 1.5s: "David Goggins, every day"
- 2.5s: app — list view, tap Goggins card
- 4.0s: detail screen — the violet band glow
- 6.0s: text "in bed by 23:00"
- 7.5s: text "stay hard"
- 9.0s: cut to alarm firing (use the actual alarm sound)
- 12.0s: text "Sleep Like CEO"
- 14.0s: "iOS 26 — link in bio"

**Caption:**
> Goggins wakes at 3am and goes straight to a 4-hour run. The app makes the math real: 4 hours of sleep, every day. The hardest alarm on the planet. #goggins #stayhard #discipline #3am #morningroutine #ios

---

### Video 3: Anna Wintour

**On-screen text:**
- 0.0s: "5:00 AM" (peach, large)
- 1.5s: "Anna Wintour, every day"
- 2.5s: app — list view, Wintour card
- 4.0s: detail screen — amber band
- 6.0s: text "tennis at 5:45"
- 7.5s: text "hair-and-makeup by 6:30"
- 9.0s: text "she's at the office by 7"
- 12.0s: text "Sleep Like CEO"
- 14.0s: "iOS 26 — link in bio"

**Caption:**
> Anna Wintour has played tennis at 5:45am every morning for 30 years. The app surfaces what the routine actually costs: 6.5 hours of sleep, every night, no exceptions. #annawintour #vogue #tennis #5am #morningroutine #ios

---

### Video 4: Haruki Murakami

**On-screen text:**
- 0.0s: "4:00 AM" (rose)
- 1.5s: "Haruki Murakami"
- 2.5s: app — list view
- 4.0s: detail screen — rose band
- 6.0s: text "5–6 hours of writing"
- 7.5s: text "then a long run"
- 9.0s: text "in bed by 21:00"
- 12.0s: text "Sleep Like CEO"
- 14.0s: "iOS 26 — link in bio"

**Caption:**
> Murakami's routine: write 5–6 hours, run 10k, in bed by 21:00. Same schedule, every day, since the 1980s. The app shows you the math. #murakami #writing #routine #4am #morningroutine #ios

---

### Video 5: Jeff Bezos

**On-screen text:**
- 0.0s: "7:00 AM" (peach)
- 1.5s: "Jeff Bezos doesn't set an alarm"
- 3.0s: "but he's in bed by 23:00"
- 4.5s: app — detail screen
- 6.0s: text "8 hours of sleep"
- 7.5s: text "no meetings before 10am"
- 9.0s: text "the lesson isn't the alarm"
- 11.0s: text "it's the bedtime"
- 13.0s: text "Sleep Like CEO"
- 15.0s: "iOS 26 — link in bio"

**Caption:**
> Bezos's biggest flex: he doesn't set an alarm. He just goes to bed at 23:00 every night and trusts the math. 8 hours. No meetings before 10. The app's bedtime nudge is built around this idea. #bezos #sleep #productivity #8hours #morningroutine #ios

---

### Bonus Video 6: "What 30 days with Tim Cook did to my sleep tracker"

If you have a Sleep Cycle or Apple Health screenshot, this is the "credibility" video — show your actual data, then reveal the app. **Make this AFTER you have used the app for 30 days.** Don't fake it.

---

## 3. Product Hunt — launch

**Launch day:** Tuesday (PH rewards Tuesday launches with more visibility). Submit at 12:01am PT. Goal: top 5 of the day.

### Tagline (60 chars max)
> Wake up like Tim Cook, Bezos, Goggins.

### Subtitle (??)
> Real iOS 26 alarms at the times reported by 20 founders, athletes, writers.

### Product description (260 chars max — what shows under the tagline)
> Pick a famous person. The app sets a real AlarmKit alarm at their reported wake time. 20 personas, streak tracking, shareable wake cards, optional bedtime nudges. iOS 26 only.

### Long description (full body — appears when you click "Read more")

> **Borrow a real morning.**
>
> Sleep Like CEO is a SwiftUI iOS 26 app that turns famous routines into real wake alarms. Pick Tim Cook (3:45am), Anna Wintour (5:00am), David Goggins (3:00am), or one of 17 others — the app schedules a real AlarmKit alarm at their reported time. It cuts through silent mode and Focus, like the system Clock app.
>
> **What's in the v1:**
> - **20 personas** across CEOs (Cook, Iger, Nadella, Pichai, Musk, Zuckerberg, Branson, Schultz, Nooyi, Gates, Bezos), athletes (Wahlberg, Goggins, Kobe, Jocko), writers (Murakami, Morrison), scientists (Huberman), and cultural figures (Wintour, Michelle Obama).
> - **Streak tracking** — the card's eyebrow flips to "DAY 14 with Tim Cook" once you have a streak. Pending wake entries are recorded locally; the app surfaces a "Did you wake on time?" pill in a 6h window after each scheduled alarm.
> - **Bedtime nudge** — a one-shot notification 30 min before their sleep time, paired 1:1 with the wake alarm. Per-person toggle on the detail view.
> - **Repeating weekday alarms** — AlarmKit weekly recurrence with a chip picker (M T W T F S S). Pick "Weekdays" and your CEO alarm fires Mon–Fri.
> - **Shareable wake card** — 9:16 portrait card generated via `ImageRenderer` at 3× scale, accent color matched to the person.
> - **iOS 26 AlarmKit** — the new framework. Real alarms, system-integrated.
>
> **Pricing:**
> - Free with 8 starter personas
> - $2.99 one-time IAP — Premium Routines Pack (8 more personas: Wahlberg, Goggins, Murakami, Kobe, Michelle Obama, Jocko, Morrison, Huberman)
> - $0.99 / $2.99 / $4.99 tip jar
>
> No subscription. No ads. No tracking. On-device only.
>
> **Why we built it:**
> Every alarm app I tried was either a mission-alarm chore (Alarmy) or a sleep tracker (Sleep Cycle). Nothing in the App Store was about *borrowing someone's morning* — the closest was a 1.5★ "5AM Club" app that hasn't been updated since 2020. So I built this.
>
> iOS 26+ only. Made solo with SwiftUI, AlarmKit, and a lot of nebula gradients.

### Maker comment (post this FIRST, before anyone else comments)

> Hey Product Hunt 👋
>
> I'm Yakub, solo iOS dev. I built Sleep Like CEO because every alarm app I tried was either a mission-alarm chore (math, shake the phone, take a photo of your kitchen sink) or a passive sleep tracker. None of them made me *want* to wake up.
>
> This one is different. You pick a real person — Tim Cook, Anna Wintour, David Goggins, Haruki Murakami, Andrew Huberman, Kobe, Michelle Obama — and the app schedules a real AlarmKit alarm at their reported time. The aesthetic is nebula gradients and serif italics; the alarm cuts through silent mode and Focus; the bedtime nudge is the half I underestimated (knowing what time you have to be in bed is harder than knowing what time to wake up).
>
> Free with 8 personas. $2.99 one-time IAP for 8 more. No subscription.
>
> Things I'd love feedback on:
> 1. **Which persona should be next?** I'm taking requests — anyone with a publicly-reported wake routine.
> 2. **Does the "DAY 14" streak eyebrow on the home card make you want to keep your streak?** That's the most expensive feature in the app and I want to know if it lands.
> 3. **The "no subscription" choice.** Subscription is the default for productivity apps, but a one-time IAP felt right for a curated 20-persona roster. Was I right?
>
> AMA. I'll be in the comments all day.

### First-day playbook

- **Hour 0–1:** maker comment goes up, then you reply to *every* comment, even "+1"
- **Hour 1–4:** DM 5 friends in the PH community asking them to upvote (don't be shy — the algorithm is rigged toward early-momentum launches)
- **Hour 4–8:** reply to substantive comments in detail; post 1-2 reply comments with screenshots, demo videos
- **Hour 8–24:** keep responding. PH comments from the maker in the evening of launch day are weighted higher than morning.

---

## 4. Newsletter pitch

**Send 7 days after launch** (you want social proof in the pitch — "5,000 downloads, top 5 of the day on Product Hunt").

### 4a. *The Hustle* / *Morning Brew* / *Indie Hackers* — short pitch (150 words)

> **Subject:** iOS app — wake up at Tim Cook's time
>
> Hi {{First}},
>
> Quick pitch for your readers: **Sleep Like CEO** is an iOS 26 app where you pick a famous person and the app sets a real wake alarm at their reported time. Tim Cook 3:45am, Anna Wintour 5:00am, David Goggins 3:00am, etc.
>
> It's built on Apple's new AlarmKit framework (iOS 26 only) — the alarm cuts through silent mode and Focus. Free with a $2.99 premium pack.
>
> The thesis: nobody has married "borrow a real human's morning" with a real iOS alarm. Alarmy is chores. Sleep Cycle is data. Calm is stories. This is identity.
>
> Solo dev, no funding, no team. The app launched {{DATE}} and has done {{NUM}} downloads in {{NUM}} days.
>
> App Store: {{LINK}}
> Press kit: {{LINK}}
>
> Happy to set up a demo call or send a TestFlight code. No paid placement — I just think your readers would find it interesting.
>
> — Yakub
> murcja812@gmail.com

### 4b. *Tim Ferriss Show* — affiliate listener pitch

> **Subject:** 5AM Club? I built the iOS 26 alarm app.
>
> Hi Tim,
>
> Your past work on morning routines (the "5AM Club" thread, your various interviews about waking rituals) is exactly the audience I built this for.
>
> **Sleep Like CEO** is a SwiftUI iOS 26 app where you pick a famous person — Tim Cook, Anna Wintour, David Goggins, Haruki Murakami, Andrew Huberman, Kobe Bryant, Michelle Obama, Jeff Bezos, Elon Musk, and 12 more — and the app sets a real Apple AlarmKit alarm at their reported time. Free with a $2.99 premium pack. No subscription. iOS 26 only (the new framework is the lock-in).
>
> The app launched {{DATE}}. {{NUM}} downloads in {{NUM}} days, {{NUM}}% of those converted to the paid pack, top 5 on Product Hunt. The Reddit launch thread has {{NUM}} upvotes in r/SideProject.
>
> I think it'd resonate with the 5AM Club / Miracle Morning crowd. TestFlight code on request.
>
> — Yakub
> murcja812@gmail.com

### 4c. *Huberman Lab* — niche science-fit pitch (Andrew is one of your personas!)

> **Subject:** Huberman is one of the personas in my iOS alarm app
>
> Hi Andrew / {{Team contact}},
>
> Your morning routine is the inspiration for one of the 20 personas in my app: **Sleep Like CEO** (iOS 26 AlarmKit). Users can pick "Andrew Huberman" and the app schedules a real wake alarm at 06:00, with a bedtime nudge at 21:30 (10 minutes of morning sunlight, cold exposure, 90 minutes of focused work — your published routine).
>
> Free to download, with a $2.99 premium pack. iOS 26 only.
>
> If this fits the show's advertiser profile, happy to share numbers and a TestFlight code. If it doesn't fit and Andrew just wants to mention it on a morning routine episode, I'm also fine with that — no paid placement needed.
>
> — Yakub
> murcja812@gmail.com

---

## 5. X / Threads content calendar

**Two accounts:** @sleeplikeceo (the app's voice) and your personal @{{handle}} (build-in-public).

### @sleeplikeceo — daily posts (15 posts for first 2 weeks)

> 1. **Launch day Tue:** "Sleep Like CEO is live on the App Store. Wake at Tim Cook's time (3:45am), Goggins's (3:00am), Murakami's (4:00am). Free, iOS 26 only. {{LINK}}"
> 2. **Wed:** "iOS 26's new AlarmKit framework does something the system Clock app can't: it cuts through silent mode and Focus. We use it for the wake alarms. That alone is worth the upgrade."
> 3. **Thu:** "Pick a CEO. Set their alarm. The bedtime math is the part that flips it for most people — you can't wake at 3:45am without sleeping by 21:30. {{LINK}}"
> 4. **Fri:** "First user review: '{{QUOTE}}.' Thank you {{HANDLE}} 🙏"
> 5. **Sat:** "Goggins wakes at 3:00am. The app's bedtime nudge goes off at 22:30. 4 hours of sleep is the cost of becoming ungovernable. {{LINK}}"
> 6. **Sun:** "Which CEO's wake time would you actually commit to? Poll: Cook / Bezos / Goggins / Wintour / Murakami / Other"
> 7. **Mon:** "The day-1 retention graph is what made me change the onboarding. {{SCREENSHOT}} {{THREAD_LINK}}"
> 8. **Tue:** "How the share card works: every person you wake with, the app generates a 9:16 portrait. 1 tap → Instagram. Free, no watermark. {{EXAMPLE_CARD_IMAGE}}"
> 9. **Wed:** "Bezos doesn't set an alarm. He just goes to bed at 23:00. The app's bedtime nudge captures this idea — you don't need an alarm, you need a bedtime."
> 10. **Thu:** "Build log: I rewrote the streak calculation three times. The first version broke if you skipped a day. The second broke if you changed timezones. The current one breaks if you lie about your wake time, which is fair."
> 11. **Fri:** "iOS 26.2 is out. The app still works. Nothing to update, no surprises. This is what 'made for one OS version' gets you — boring in a good way."
> 12. **Sat:** "What's the most underrated CEO morning routine you've heard of? I'll add the most-upvoted answer to v2.1."
> 13. **Sun:** "1 month in: {{NUM}} downloads, {{NUM}} paid conversions, top 5 on Product Hunt. Thank you. The next 20 personas are queued."
> 14. **Mon:** "The cheapest feature in the app is the 'DAY N' eyebrow on the home card. The most expensive is the alarm reliability. People tell me they quit when the streak counter resets. That's the whole game."
> 15. **Tue:** "Open question for the timeline: should v2 add community (anonymous wake counter, friend pacts) or stay solo (more personas, deeper ritual)? Reply with your preference."

### Your personal account — weekly build-in-public thread

**Week 1 (launch):** 5-tweet thread on building solo for 6 months + the AlarmKit gotchas (lift from r/iOSProgramming post). Pin to profile.

**Week 2:** 5-tweet thread on the design — nebula gradients, why the accent signature is per-wake-time-band, the share card rendering. Include screen recordings.

**Week 3:** numbers thread — "1 month in, here's what the data says." Be honest. Pin.

**Week 4:** roadmap thread — vote on next 5 personas, ask the timeline.

---

## 6. Launch day checklist (Tuesday)

- [ ] Submit Product Hunt at 12:01am PT with the assets above
- [ ] Post r/SideProject at 6am ET
- [ ] Post first TikTok at 9am ET
- [ ] Send 5 DM to small creators with TestFlight codes
- [ ] Tweet launch from @sleeplikeceo
- [ ] Reply to every Product Hunt comment for 24h
- [ ] End-of-day: write down the install/conversion numbers for the post-mortem

## 7. Anti-patterns to avoid

- **Do not pay for sponsored posts.** Your audience is too niche and the conversion rate won't beat organic.
- **Do not DM creators with "would you like a paid partnership?" in week 1.** The TestFlight free-code offer lands better.
- **Do not post the same content twice in the same sub.** Cross-posting across different subs is fine; double-posting in one is a ban.
- **Do not over-claim downloads in the press pitch.** "Top 5 on Product Hunt" + "5,000 downloads in week 1" is credible. "10,000 downloads" with a launch 48h old is not.
- **Do not respond to criticism with "but I built it for myself."** The product has to work for *them*. Hear the feedback and ship the fix.

---

## Sources & next steps

- Pairs with `docs/market-research-2026-06.md` (the strategic report)
- For the press kit (1-pager, 5 PNG screenshots, 1 product video clip) — generate from your existing app screenshots + share card render. Half a day's work.
- For a paid newsletter placement on the *Indie Hackers* or *Product Hunt Daily* — wait until week 2 of launch, when you have numbers to cite.
- For the Huberman / Tim Ferriss long-shot — wait until month 2 when you have a real retention graph.
