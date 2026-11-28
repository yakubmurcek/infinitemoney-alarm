# Marketing Assets: Sleep Like CEO

Updated 2026-09-30 for 1.0 (in App Review). Facts checked against the code and App Store Connect.

**What this file is:** the copy. Every block is meant to be pasted as is once the campaign link is filled in.
**What it is not:** the schedule. When to post what, and in which order, lives in
[`docs/execute-this.md`](execute-this.md). Nothing here goes out before Day 0 (the day Apple
approves the app); the App Store link 404s until then.

**Facts every post relies on (do not add anything beyond these):**

- Free. No in-app purchase, no ads, no account, no tracking, works offline. iPhone, iOS 26+.
- 10 people, sorted by wake time (reported, from public interviews; source shown in the app):

| Person | Wakes | Bed | Night | Source |
|---|---|---|---|---|
| Bob Iger | 04:15 | 22:30 | 5h 45m | Vogue, 2018; In Good Company podcast, 2024 |
| Howard Schultz | 04:30 | 22:00 | 6h 30m | Bloomberg Businessweek, 2012 |
| Anna Wintour | 05:00 | 22:15 | 6h 45m | The New Yorker Radio Hour, 2025 |
| Richard Branson | 05:00 | 23:00 | 6h | Virgin.com, 2017 |
| Jeff Bezos | 06:00 | 21:30 | 8h 30m | New York Times, 2026; Vogue, 2023; Economic Club of Washington, 2018 |
| Satya Nadella | 07:00 | 23:00 | 8h | ABC News, 2015; Men's Journal, 2021 |
| Sundar Pichai | 07:00 | 00:00 | 7h | WSJ. Magazine, 2022 |
| Mark Zuckerberg | 07:00 | 23:00 | 8h | This Past Weekend, 2025; Forbes, 2023 |
| Bill Gates | 07:00 | 00:00 | 7h | Seattle Times, 1990 (habit only, no clock time on record) |
| Elon Musk | 09:00 | 03:00 | 6h | Full Send Podcast, 2022 |

**Fact-check 2026-11-28:** the table above matches `App/people.json` after the source check (URLs and open
points: `docs/growth/slideshows/README.md`, "App roster"). The findings and every draft below were written from
the old table (Iger to Zuckerberg 04:15 to 08:00, Nadella 05:30, Branson 05:45, Wintour's 5:45 tennis, Gates /
Bezos / Musk at 07:00, "Bezos doesn't set an alarm", "nobody under 6 hours", "in bed by 22:00") and are wrong
until rewritten. Do not post them as they are.

- Findings you can lead with (all from the table above, computed 2026-09-30):
  - Earliest to latest riser: Iger 04:15, Zuckerberg 08:00. 3 hours 45 minutes apart.
  - 5 of the 10 are up before 6:00.
  - Nobody on the list sleeps less than 6 hours. The average night is about 7 hours.
  - Iger (04:15), Schultz (04:30) and Nadella (05:30) are all in bed by 22:00.
  - Gates, Bezos and Musk all wake at 07:00. Their bedtimes are 00:00, 23:00 and 01:00.
  - Bezos reportedly doesn't set an alarm at all.
- What the app does: onboarding, list with search, a person screen (RISES AT dial, SLEEP / WAKE /
  WINDOW, a line on how they start the day, its source), "Wake at HH:MM" sets a real alarm that
  rings through silent mode and Focus, "Repeat every day" toggle, countdown ("Rings in 19h 41m"),
  Remove.
- What it does NOT do (never mention as a feature): streaks, journaling, bedtime nudge, weekday
  picker, share card, widgets, premium pack, tip jar.
- Tim Cook and Indra Nooyi are not in 1.0. Don't mention them in public copy until 1.0.1 is live.

**Links:**

- App Store: `https://apps.apple.com/app/id6817108927`
- Site (support and privacy): `https://sleeplikeceo.vercel.app`
- Contact: `murcja812@gmail.com`
- Per-channel campaign links: every `{{CAMPAIGN_LINK:<name>}}` below is one of these. Use only the
  link App Store Connect > App Analytics > Campaigns generates (it includes pt=, your provider
  token); a bare ?ct= is not tracked. Names are listed in execute-this.md.

---

## 1. Reddit — launch post

One post per sub, never the same text in two subs, never two subs on the same day. Read each
sub's rules page before posting; only r/iOSProgramming and r/SwiftUI rules were checked (on
2026-09-12, noted below), the others were not. Reply to every comment.

### 1a. r/SideProject

**Title:**
> I put the reported wake times of 10 CEOs and founders in one list. Earliest is 4:15, latest is 8:00. Then I made each one a real alarm.

**Body:**
> Bob Iger reportedly gets up at 4:15. Mark Zuckerberg at 8:00. That's almost 4 hours between two people who run giant companies.
>
> I collected the wake and bed times that 10 well-known CEOs and founders have given in interviews (Iger, Schultz, Wintour, Nadella, Branson, Pichai, Gates, Bezos, Musk, Zuckerberg), with the source for each one. A few things that surprised me:
>
> - 5 of the 10 are up before 6:00.
> - Nobody on the list sleeps less than 6 hours. The early ones just go to bed early. Iger, Schultz and Nadella are all in bed by 22:00.
> - Gates, Bezos and Musk all wake at 7:00, but Musk goes to bed at 1:00, so he gets 2 hours less than Bezos.
>
> I turned it into a small iPhone app, Sleep Like CEO. You pick a person, see their night (bedtime, wake time, hours of sleep, a line on how they start the day), and tap once to set a real alarm at their wake time. It uses Apple's AlarmKit, so it rings through silent mode and Focus like the Clock app. There's a "Repeat every day" toggle if you want to keep it.
>
> Free, no ads, no account, no tracking. iOS 26+ only because AlarmKit needs it.
>
> The times are estimates from public interviews, not verified schedules. If you know a better source for any of them, tell me and I'll fix it.
>
> {{CAMPAIGN_LINK:reddit-sideproject}}
>
> Whose schedule would you actually try?

---

### 1b. r/getdisciplined

Finding-first post. No personal claims in it, so it's postable as is.

**Title:**
> The CEOs who get up at 4am still sleep 6+ hours. They're in bed by 10.

**Body:**
> I went through the wake and bed times that 10 well-known CEOs and founders have given in interviews. The pattern wasn't what I expected.
>
> Bob Iger: up at 4:15, in bed at 22:00. Howard Schultz: up at 4:30, in bed at 22:00. Satya Nadella: up at 5:30, in bed at 22:00. Nobody on the list gets less than 6 hours, and the average is about 7.
>
> So the early start isn't willpower at 4am. It's a decision made the evening before. If you set a 5:00 alarm and still go to bed at midnight, you're not copying their routine, you're copying half of it.
>
> The late risers shift the whole night: Bezos and Zuckerberg get 8 hours, Musk goes to bed at 1:00 and gets 6.
>
> I built a small free iPhone app around this (it shows the bedtime next to the wake time and sets the alarm): {{CAMPAIGN_LINK:reddit-getdisciplined}}
>
> iPhone, iOS 26+, free, no account, no tracking.
>
> Honest question: when you tried waking earlier, was it the morning that broke, or the evening?

**TEMPLATE, only if it's true.** Fill with what you actually did. Do not post with invented days,
times or results.

> **Title:** I tried {{PERSON}}'s wake time ({{TIME}}) for {{N}} days. Here's what actually happened.
>
> **Body:** {{What you set, what happened each week, where it broke, what the bedtime did to your evenings. Real numbers only.}} I used an app I built for this: {{CAMPAIGN_LINK:reddit-getdisciplined}} iPhone, iOS 26+, free, no account, no tracking.

---

### 1c. r/productivity

**Title:**
> Every "wake up earlier" plan skips the part that decides it: the bedtime

**Body:**
> If your goal is 5:00 and you need 7 hours, you're in bed at 22:00. That's the real cost, and it's paid in the evening, not the morning.
>
> I looked at the reported schedules of 10 CEOs and founders to see how they pay it:
>
> - Anna Wintour: up at 5:00, tennis at 5:45, in bed at 22:15.
> - Satya Nadella: up at 5:30, in bed at 22:00.
> - Sundar Pichai: up at 6:30, reads physical newspapers with tea, in bed at 23:00.
> - Jeff Bezos: up at 7:00, no important meetings before 10, in bed at 23:00, 8 hours.
>
> None of them get under 6 hours. The early ones just stop earlier.
>
> I made a free iPhone app that puts the bedtime, the wake time and the hours of sleep on one screen for each person, then sets a real alarm at their wake time. No ads: {{CAMPAIGN_LINK:reddit-productivity}}
>
> iPhone, iOS 26+, free, no account, no tracking.
>
> What time do you actually have to be in bed for the wake time you want?

---

### 1d. r/sleep

Frame it as a question about sleep, not a product post. Read the rules first; if the sub bans
app links, post without the link.

**Title:**
> I looked at the reported sleep of 10 CEOs and founders. Nobody under 6 hours, and the 4am risers are in bed by 10.

**Body:**
> These are the times they've given in interviews, so estimates, not tracked data:
>
> - Bob Iger: 22:00 to 4:15 (6h 15m)
> - Howard Schultz: 22:00 to 4:30 (6h 30m)
> - Anna Wintour: 22:15 to 5:00 (6h 45m)
> - Satya Nadella: 22:00 to 5:30 (7h 30m)
> - Jeff Bezos: 23:00 to 7:00 (8h)
> - Elon Musk: 1:00 to 7:00 (6h, the shortest on the list)
> - Mark Zuckerberg: 0:00 to 8:00 (8h)
>
> The average is about 7 hours. What changes between them isn't how much they sleep, it's when.
>
> Does that match what you've found: that a consistent bedtime matters more than the alarm?
>
> (I put these in a free iPhone app that shows each night and sets the alarm, if anyone wants to browse them: {{CAMPAIGN_LINK:reddit-sleep}}. iPhone, iOS 26+, free, no account, no tracking.)

---

### 1e. r/iOSProgramming

Rules as read on 2026-09-12 (re-check before posting): app showcase posts are Saturday only, once
per year per app, and previous activity in the sub is expected. This post is one technical finding,
not an app showcase, and the app is one line at the end. Don't turn it into a list of lessons.

**Title:**
> AlarmKit permission prompt never appears on the iOS 27 simulator. It resolves straight to denied.

**Body:**
> Verified on 2026-09-17 with Xcode 27.0: on the iOS 27 simulator, `AlarmManager.shared.requestAuthorization()` never shows the system prompt and comes back `.denied`; a cabled iPhone on iOS 27 shows it.
>
> So if your onboarding seems to skip the alarm permission prompt on the simulator, check on a device before you debug the flow.
>
> Separately, I treat `.notDetermined` after the request as unknown, not denied.
>
> Has anyone found a way to get the prompt on the simulator, or is there a known issue for it?
>
> (Found while building an alarm app, Sleep Like CEO: {{CAMPAIGN_LINK:reddit-iosprogramming}}. iPhone, iOS 26+, free, no account, no tracking.)

**If someone asks how re-scheduling works (paste as a reply, not in the post):**

> Each person gets a stable alarm ID: I take a SHA256 of the person's id and stamp the first 16 bytes into a UUID. So setting the same person again replaces their alarm instead of stacking a second one. The service is an `actor AlarmService` wrapping `AlarmManager`, and the cancel plus re-schedule runs as one uncancelled unit so a cancelled task can't leave you with zero alarms. The schedule is `Alarm.Schedule.Relative`; "Repeat every day" is weekly recurrence with all seven days.

---

### 1f. r/SwiftUI

Rules as read on 2026-09-12 (re-check before posting): app promotion only with source code, and
selling code is not allowed. The app is closed source, so this is a design post with the code
right in it, and **no App Store link**. Never mention the Starter Kit in this sub.

**Title:**
> A slowly drifting night sky with a 3x3 MeshGradient and TimelineView (code inside)

**Body:**
> The background in my alarm app is a 3x3 `MeshGradient` whose inner points drift a few percent on slow sine and cosine waves. It never looks like a loop because every point has its own period.
>
> ```swift
> TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
>     let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
>     MeshGradient(width: 3, height: 3, points: meshPoints(t: t), colors: [
>         .nebulaVoid, .nebulaDeep, .nebulaVoid,
>         .nebulaDeep, .nebulaPlum, .nebulaDeep,
>         .nebulaCoal, .nebulaPlum, .nebulaCoal
>     ])
> }
>
> // Corners stay pinned; edge points and the centre drift, each on its own period.
> func meshPoints(t: TimeInterval) -> [SIMD2<Float>] {
>     let drift1 = Float(sin(t / 14.0) * 0.025)
>     let drift2 = Float(cos(t / 17.0) * 0.015)
>     let drift3 = Float(cos(t / 18.0) * 0.015)
>     let drift4 = Float(sin(t / 13.0) * 0.025)
>     let drift5 = Float(cos(t / 16.0) * 0.015)
>     let drift6 = Float(sin(t / 19.0) * 0.025)
>     let drift7 = Float(sin(t / 15.0) * 0.025)
>     let drift8 = Float(cos(t / 20.0) * 0.015)
>     let driftCx = Float(sin(t / 21.0) * 0.018)
>     let driftCy = Float(cos(t / 23.0) * 0.018)
>     return [
>         .init(0, 0), .init(0.5 + drift1, 0 + drift2), .init(1, 0),
>         .init(0 + drift3, 0.5 + drift4), .init(0.5 + driftCx, 0.5 + driftCy), .init(1 + drift5, 0.5 + drift6),
>         .init(0, 1), .init(0.5 + drift7, 1 + drift8), .init(1, 1)
>     ]
> }
> ```
>
> Two details that mattered:
>
> - `paused: reduceMotion` plus `t = 0` means Reduce Motion gets a still sky, not a stutter.
> - On the detail screen the bottom-centre colour follows the wake hour (three bands), so an early riser's screen is tinted differently from a late one.
>
> Has anyone measured the battery cost of a full-screen `TimelineView(.animation)` like this? I left `minimumInterval` at nil and I'm not sure that's wise.

---

## 2. TikTok / Reels — 5 clips

**Format:** 9:16 vertical, about 15s, no voice, text overlay only, screen recording of the real app.
Only film what the app actually shows (list, person screen, "Wake at" button, "Repeat every day",
countdown). Post from your personal TikTok / Instagram. No new brand account (execute-this.md rule 2).
The same file works as an Instagram Reel. Bio link: `{{CAMPAIGN_LINK:tiktok-<n>}}` (n = clip
number; on Instagram `reels-<n>`), swapped when you post the next clip.

Hashtags for all five (pick up to 8): `#morningroutine #wakeupearly #5am #ceo #productivity #sleep #habits #iphone`

### Video 1: The spread

**On-screen text (timed):**
- 0.0s: "4:15 AM" (large)
- 1.5s: "Bob Iger, Disney"
- 3.0s: "8:00 AM"
- 4.5s: "Mark Zuckerberg, Meta"
- 6.0s: "almost 4 hours apart"
- 7.5s: app: slow scroll of the list from Iger down to Zuckerberg
- 11.0s: "which one are you?"
- 13.0s: "Sleep Like CEO, free on iPhone"

**Caption:**
> Same job, almost 4 hours apart. Iger reportedly gets up at 4:15, Zuckerberg at 8:00. 10 CEOs and founders, sorted by wake time. Link in bio. iPhone, iOS 26+, free, no account, no tracking.

### Video 2: Bob Iger, 4:15

**On-screen text:**
- 0.0s: "4:15 AM"
- 1.5s: "Bob Iger's alarm"
- 2.5s: app: tap Bob Iger in the list
- 4.0s: person screen, the RISES AT dial
- 6.0s: "in bed by 22:00"
- 7.5s: "workout, music, news, an hour to think"
- 9.5s: tap "Wake at 04:15", countdown appears
- 12.0s: "Sleep Like CEO, free on iPhone"

**Caption:**
> Bob Iger reportedly gets up at 4:15 and spends the first hour on a workout, music, news and time to think before the calls start. The catch: he's in bed by 22:00. One tap sets his alarm. Link in bio. iPhone, iOS 26+, free, no account, no tracking.

### Video 3: Anna Wintour, 5:00

**On-screen text:**
- 0.0s: "5:00 AM"
- 1.5s: "Anna Wintour"
- 2.5s: app: search "Wintour", open her screen
- 4.0s: SLEEP / WAKE / WINDOW: 22:15 / 05:00 / 6h 45m
- 6.5s: "tennis at 5:45"
- 8.0s: "with a coach"
- 9.5s: toggle "Repeat every day"
- 12.0s: "Sleep Like CEO, free on iPhone"

**Caption:**
> Anna Wintour reportedly plays tennis at 5:45 with a coach before hair and makeup. Bedtime 22:15, about 6h 45m of sleep. Link in bio. iPhone, iOS 26+, free, no account, no tracking.

### Video 4: Mark Zuckerberg, 8:00

**On-screen text:**
- 0.0s: "8:00 AM"
- 1.5s: "the latest riser on the list"
- 3.0s: "Mark Zuckerberg"
- 4.0s: app: scroll to the bottom of the list, open him
- 5.5s: "8 hours of sleep"
- 7.0s: "checks Facebook, Messenger, WhatsApp first"
- 9.0s: "same gray T-shirt"
- 11.0s: "late start, full night"
- 13.0s: "Sleep Like CEO, free on iPhone"

**Caption:**
> The latest riser of the 10 CEOs and founders in the app: Zuckerberg, 8:00, after a full 8 hours. Not everyone at the top is a 4am person. Link in bio. iPhone, iOS 26+, free, no account, no tracking.

### Video 5: Three billionaires, one alarm

**On-screen text:**
- 0.0s: "7:00 AM"
- 1.5s: "Bill Gates, Jeff Bezos, Elon Musk"
- 3.0s: "same wake time"
- 4.5s: app: Gates screen, "bed 00:00"
- 6.0s: Bezos screen, "bed 23:00"
- 7.5s: Musk screen, "bed 01:00"
- 9.0s: "8 hours vs 6 hours"
- 10.5s: "the bedtime is the difference"
- 13.0s: "Sleep Like CEO, free on iPhone"

**Caption:**
> Gates, Bezos and Musk all reportedly wake at 7:00. Bezos gets 8 hours, Musk gets 6. Bezos also says he doesn't set an alarm. Link in bio. iPhone, iOS 26+, free, no account, no tracking.

---

## 3. Product Hunt — launch

Only after Day 0 (the listing must be live). Timing is in `docs/execute-this.md`. Don't ask anyone
for upvotes; ask them to try it and comment.

### Tagline (60 chars max)
> Set your alarm to a famous CEO's wake time

### Pricing
> Free

### Short description (260 chars max)
> Bob Iger gets up at 4:15, Zuckerberg at 8:00. Pick one of 10 well-known CEOs and founders, see their reported bedtime, wake time and hours of sleep, and set a real alarm at their wake time in one tap. Free, no account, no ads. iPhone, iOS 26+.

### Long description

> **Borrow someone's morning.**
>
> Sleep Like CEO collects the wake and bed times that 10 well-known CEOs and founders have given in interviews: Bob Iger, Howard Schultz, Anna Wintour, Satya Nadella, Richard Branson, Sundar Pichai, Bill Gates, Jeff Bezos, Elon Musk and Mark Zuckerberg. Each one comes with its source.
>
> **What it does:**
> - A list sorted by wake time, from Iger at 4:15 to Zuckerberg at 8:00, with search.
> - A screen per person: their wake time on a dial, bedtime, wake time and hours of sleep, and a line on how they start the day.
> - One tap sets a real alarm at their wake time. It uses Apple's AlarmKit, so it rings through silent mode and Focus like the Clock app.
> - "Repeat every day" if you want to keep the schedule, and a countdown to the next ring.
>
> **Private:** no account, no ads, no tracking, no network requests. Works offline.
>
> Free. iPhone, iOS 26 or later. The times are estimates from public interviews; the app isn't affiliated with anyone in it.

### Maker comment (post first)

> Hi Product Hunt, I'm Yakub, I built this on my own.
>
> {{WHY_YOU_BUILT_IT: one or two true sentences in your own words, e.g. what you were trying to do with your own mornings. Leave out anything you didn't actually do.}}
>
> What surprised me while collecting the data: nobody on the list sleeps less than 6 hours. The 4am people (Iger, Schultz) are just in bed by 22:00. And Gates, Bezos and Musk all wake at 7:00 but go to bed two hours apart.
>
> It's free, with no account and no tracking.
>
> Two things I'd like your take on:
> 1. Who should be next? Anyone with a wake time they've stated publicly, ideally with a source.
> 2. Is the bedtime on the person screen the most useful number, or is it the wake time you care about?

### First-day playbook

- Post the maker comment first, then reply to every comment, even short ones.
- Tell people you know that it's live and ask for honest feedback in the comments, not upvotes.
- Answer questions with screenshots from the app where it helps.
- Keep replying through the evening.

---

## 4. Newsletter pitch

Send only once the app is live. Real numbers are optional; if you have none, leave the line out.
Who to send to is in
`docs/creator-outreach.md` section 3; when is in `docs/execute-this.md`.

### 4a. Indie Hackers / The Hustle / Morning Brew / similar: short pitch

> **Subject:** Iger gets up at 4:15, Zuckerberg at 8:00
>
> Hi {{FIRST_NAME}},
>
> A small data point your readers might like: of 10 well-known CEOs and founders who've shared their schedules in interviews, the earliest (Bob Iger, 4:15) and the latest (Mark Zuckerberg, 8:00) are almost 4 hours apart. None of them sleeps under 6 hours; the early risers are simply in bed by 22:00.
>
> I put the 10 schedules, with sources, into a free iPhone app, Sleep Like CEO. You pick a person, see their night, and set a real alarm at their wake time. It uses Apple's AlarmKit, so it rings through silent mode like the Clock app. No account, no ads, no tracking.
>
> {{OPTIONAL: one line with real numbers from App Analytics, e.g. downloads in the first N days. Delete this line if you have none.}}
>
> App Store: {{CAMPAIGN_LINK:newsletter-<name>}} (iPhone, iOS 26+, free, no account, no tracking)
> Screenshots and press kit: attached
>
> Not asking for paid placement. Happy to answer anything.
>
> Yakub
> murcja812@gmail.com

### 4b. Tim Ferriss: long-shot listener pitch

> **Subject:** 10 CEOs' and founders' mornings as real alarms
>
> Hi Tim,
>
> You've asked a lot of guests how they start the day, so this might amuse you. I collected the wake and bed times that 10 CEOs and founders have given in interviews (Iger, Schultz, Wintour, Nadella, Branson, Pichai, Gates, Bezos, Musk, Zuckerberg) and made a free iPhone app that sets a real alarm at any of them.
>
> The finding I didn't expect: none of the 10 sleeps under 6 hours. The 4am risers are in bed by 22:00, and Gates, Bezos and Musk all wake at 7:00 with bedtimes two hours apart.
>
> App Store: {{CAMPAIGN_LINK:newsletter-ferriss}} (iPhone, iOS 26+, free, no account, no tracking)
>
> No ask beyond a look. Thanks for reading.
>
> Yakub
> murcja812@gmail.com

(The June Huberman Lab pitch was dropped: it was built on Huberman being in the app, and he isn't.)

---

## 5. X / Threads content calendar

**There is no @sleeplikeceo account** (none is known to exist). Your personal X account had about
55 followers in September 2026, so posting to it alone is not a launch. The plan:

1. **Replies first (most of the reach).** Find recent posts with a crowd about morning routines, 5am
   clubs, CEO habits or sleep, and reply with one finding that fits the thread. No link in the reply
   unless someone asks; your profile carries it. Reply templates:
   - "For what it's worth, Bob Iger's reported wake time is 4:15, but he's in bed at 22:00. The early start is really an early bedtime."
   - "Of 10 CEOs and founders who've shared their schedules, nobody sleeps under 6 hours. The spread is in when, not how much."
   - "Gates, Bezos and Musk all reportedly wake at 7:00. Bezos is in bed at 23:00, Musk at 1:00."
   - "Zuckerberg is the latest riser I found, 8:00, with a full 8 hours. Not everyone at the top is a 4am person."
2. **Own posts (a short series from your personal account).** One finding per post, a screenshot
   of the app, and the link in the first reply under it, not in the post:
   `{{CAMPAIGN_LINK:x-<n>}}` (n = post number; on Threads `threads-<n>`) followed by "iPhone, iOS 26+,
   free, no account, no tracking." Same text works on Threads.

### Own-post series (post 1 is the launch post; order and timing are in `docs/execute-this.md`)

> 1. "Bob Iger gets up at 4:15. Mark Zuckerberg at 8:00. Almost 4 hours apart, same job. I put the reported schedules of 10 CEOs and founders into a free iPhone app that sets a real alarm at any of them." [screenshot: the list] (link in reply)
> 2. "The CEOs who get up at 4am still get over 6 hours. Iger, Schultz and Nadella are all in bed by 22:00. The early start is decided the evening before." [screenshot: Iger's screen]
> 3. "Gates, Bezos and Musk all reportedly wake at 7:00. Bedtimes: 00:00, 23:00, 01:00. Same alarm, two hours' difference in sleep." [screenshot: Bezos's screen]
> 4. "Of the 10 CEOs and founders in my app, nobody sleeps under 6 hours. Average is about 7. Musk is the shortest at 6, Bezos and Zuckerberg the longest at 8." [screenshot]
> 5. "Anna Wintour reportedly plays tennis at 5:45 with a coach. Bedtime 22:15." [screenshot: Wintour's screen]
> 6. "Jeff Bezos says he doesn't set an alarm. I built an alarm app anyway. His wake time is 7:00, bed at 23:00, 8 hours." [screenshot]
> 7. Build note, for the dev crowd: "The iOS 27 simulator never shows the AlarmKit permission prompt; it resolves straight to denied. A real iPhone shows it. Worth knowing before you debug your onboarding." (link to the app only if asked)

---

## 6. Launch day checklist

Moved. The day-by-day order is in [`docs/execute-this.md`](execute-this.md).

## 7. Anti-patterns to avoid

- **Don't lead with "I built an app."** Lead with the finding; the app is the link at the end.
- **Don't claim anything the app doesn't do.** No streaks, share cards, nudges or weekday picker in 1.0.
- **Don't post the same text in two subs,** and not two subs on the same day.
- **Don't inflate numbers** in a pitch. Real App Analytics numbers or none.
- **Don't pay for sponsored posts.** The app earns nothing, so there is nothing to pay them back with.
- **Don't answer criticism with "I built it for myself."** Hear it and fix what's fair.
