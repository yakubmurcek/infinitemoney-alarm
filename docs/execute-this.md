Updated 2026-09-30 for 1.0 (in App Review). Facts checked against the code and App Store Connect.

# EXECUTE: Sleep Like CEO launch runbook

This is the launch runbook. Post and pitch copy lives in two other files and is linked by section name, not repeated here:

- [marketing-assets.md](marketing-assets.md): Reddit, TikTok / Reels, Product Hunt, newsletter pitch, X / Threads
- [creator-outreach.md](creator-outreach.md): creators to DM, newsletters list, press release, press kit

Background and "later" ideas: [launch-plan.md](launch-plan.md). June research ([market-research-2026-06.md](market-research-2026-06.md), [competitive-analysis-2026-06.md](competitive-analysis-2026-06.md)) is dated June and August 2026; its facts about this app were updated on 2026-09-30, the market research itself was not redone.

---

## Status

| | |
|---|---|
| App | Sleep Like CEO 1.0 (build 3), iPhone only, iOS 26+ (AlarmKit). App ID 6817108927 |
| Review | Submitted 2026-09-29. Apple asked for more info on 2026-09-30 (Guideline 2.1, normal for new developer accounts). Reply with a device screen recording sent the same day. **Live since 2026-10-07** (iTunes lookup API, checked 2026-10-16; 0 ratings then). |
| Price | Free. No in-app purchase, no tip jar, no ads, no subscription. Earns $0 by design. |
| Store link | https://apps.apple.com/app/id6817108927 |
| Support / privacy | https://sleeplikeceo.vercel.app |
| Contact for press | murcja812@gmail.com (there is no press@ address and no owned domain) |
| Social | No @sleeplikeceo accounts exist. Personal X had about 55 followers in Sep 2026. |
| **Day 0** | **The day Apple approves.** Every date below counts from it. |
| Goal | Strangers download it and set an alarm. Measured as App Store downloads by channel. Not revenue. |

---

## Rules for this launch

From the launch record (`ai-brain/knowledge/reference/launching.md`). They shape the schedule below.

1. **Distribution is the work.** Every channel has a line saying who sees it and roughly how many.
2. **Borrow audiences.** 55 followers can't launch anything. Post where the people already are: the fitting subreddits (after reading each one's rules), replies under big posts on X, Product Hunt, newsletters, creators. No new brand account.
3. **A launch is a series, not a post.** At least 5 posts, one finding each (list below).
4. **Lead with the finding, the app is the call to action.** "Bob Iger gets up at 4:15. Zuckerberg at 8. Almost 4 hours apart." Not "I built an app".
5. **Measure before posting.** One App Analytics campaign link per channel, created before the first post.
6. **Stop polishing once it works.** No new features between Day 0 and Day 14. The only planned update is 1.0.1 (Tim Cook and Indra Nooyi back, ClickUp task).

---

## The finding series (the 5+ posts)

Every fact here is from the 1.0 roster (the app shows the source for each person). Times are estimates from public interviews; say so when asked.

Findings 1 to 7 are X posts 1 to 7 in marketing-assets.md "## 5. X / Threads content calendar", in the same order.

| # | Finding | Best fit |
|---|---|---|
| 1 | Bob Iger 4:15, Mark Zuckerberg 8:00. Almost 4 hours between the earliest and the latest. | X, r/SideProject, TikTok clip 1 |
| 2 | The 4am risers still get over 6 hours: Iger, Schultz and Nadella are all in bed by 22:00. The early alarm is really an early bedtime. | X, r/getdisciplined, TikTok clip 2 |
| 3 | Gates, Bezos and Musk all wake at 7:00. Bedtimes 00:00, 23:00, 01:00: two hours' difference in sleep. | X, TikTok clip 5 |
| 4 | Nobody on the list sleeps under 6 hours; the average is about 7. Musk is the shortest at 6, Bezos and Zuckerberg the longest at 8. | X, r/sleep |
| 5 | Anna Wintour: tennis at 5:45 with a coach, bedtime 22:15. | X, TikTok clip 3 |
| 6 | Jeff Bezos says he doesn't set an alarm: up at 7:00, bed at 23:00, 8 hours. | X, TikTok clip 5 |
| 7 (dev) | AlarmKit gotcha: the iOS 27 simulator never shows the AlarmKit permission prompt (it resolves to denied); a real iPhone does. | X, r/iOSProgramming |

Also usable in replies and follow-ups, not a numbered post: half of them (Iger, Schultz, Wintour, Nadella, Branson) are up before 6; tech founders and CEOs span 2.5 hours (Nadella 5:30, Pichai 6:30, Gates / Bezos / Musk 7:00, Zuckerberg 8:00).

Later, not numbered: when 1.0.1 is live, Tim Cook and Indra Nooyi are in (X, r/SideProject follow-up). Before that, don't mention them publicly.

Every post that links the app says **iPhone, iOS 26+, free, no account, no tracking**.

---

## Channels: who sees it, how many

Fill "Reach" from the page itself when you read the rules (member count, follower count). Blank = not checked yet.

| Channel | Who sees it | Reach | Copy |
|---|---|---|---|
| r/SideProject | Indie makers | {{members, read on the sub}} | marketing-assets.md "1a. r/SideProject" |
| r/iOSProgramming | iOS devs, care about AlarmKit | {{members}} | marketing-assets.md "1e. r/iOSProgramming" |
| r/SwiftUI | SwiftUI devs | {{members}} | marketing-assets.md "1f. r/SwiftUI" |
| r/getdisciplined | Discipline / routine crowd | {{members}} | marketing-assets.md "1b. r/getdisciplined" |
| r/productivity | Productivity crowd | {{members}} | marketing-assets.md "1c. r/productivity" |
| r/sleep | People with sleep problems | {{members}} | marketing-assets.md "1d. r/sleep" |
| TikTok / Reels | Morning-routine viewers | Starts near 0; reach comes from the algorithm, not followers | marketing-assets.md "## 2. TikTok / Reels — 5 clips" |
| Product Hunt | Makers, early adopters | {{check PH homepage traffic on launch day}} | marketing-assets.md "## 3. Product Hunt — launch" |
| X / Threads (personal) | Own followers (~55 on X) plus readers of the big posts you reply under | Replies borrow the big post's audience | marketing-assets.md "## 5. X / Threads content calendar" |
| Newsletters | Their subscribers | {{subscriber count per newsletter}} | creator-outreach.md "## 3. The 5 newsletters that matter", pitch in marketing-assets.md "## 4. Newsletter pitch" |
| Creators | Their followers | {{follower count per creator}} | creator-outreach.md "## 2. Creators to DM" |
| Press (9to5Mac, MacStories, long shots) | Apple readers | Only if they write about it | creator-outreach.md "## 4. Press release" and "## 5. Press kit" |
| Friends and family | 10 or so people with iPhones | ~10 | No copy needed: a personal text with the link |

---

## Pre-launch checklist (now, while in review)

Only what is still needed. Nothing here needs code.

- [ ] **Release timing.** Version 1.0 is set to release automatically after approval (`releaseType: AFTER_APPROVAL`, App Store Connect API, 2026-09-30), so Day 0 is whenever Apple approves, not a day you pick. To choose the day instead, switch it to manual release in App Store Connect before approval, then release on a weekday morning when you have 4 free hours to answer comments.
- [ ] **Campaign links, one per channel.** Make them with the campaign link generator in App Store Connect Analytics (it adds your provider token). Shape: `https://apps.apple.com/app/apple-store/id6817108927?pt={{PROVIDER_TOKEN}}&ct=<campaign>&mt=8`. Campaign names to use:
  `reddit-sideproject`, `reddit-iosprogramming`, `reddit-getdisciplined`, `reddit-productivity`, `reddit-sleep`, `tiktok-<n>` and `reels-<n>` (n = clip number), `producthunt`, `x-<n>` and `threads-<n>` (n = post number), `newsletter-<name>` (e.g. `newsletter-indiehackers`, `newsletter-ferriss`), `creator-<handle>` (e.g. `creator-sahilbloom`), `press`, `friends`. r/SwiftUI gets no link. Keep them in one note; the copy has a `{{CAMPAIGN_LINK:<name>}}` placeholder wherever one goes.
- [ ] **Know where the numbers are.** App Store Connect Analytics: impressions, product page views, downloads, filterable by campaign. The app has no analytics of its own by design, so this is the only scoreboard.
- [ ] **Read each subreddit's rules** before Day 0. Where self-promotion is banned, drop that sub from the schedule instead of bending the post.
- [ ] **Reddit account history.** Check your account has prior comments in r/iOSProgramming (the sub expects prior activity); if not, comment there for a week first or drop the sub.
- [ ] **Review the copy** in marketing-assets.md and creator-outreach.md against this file's Status and roster (10 people, free, no Tim Cook until 1.0.1). Fill every `{{CAMPAIGN_LINK:<name>}}` with the campaign link for that channel.
- [ ] **Press kit ready to send in one reply** (creator-outreach.md "## 5. Press kit"): the 4 App Store screenshots (1284x2778, from `scripts/app-store-screenshots.sh`), the app icon, and a short demo clip. The screen recording already sent to App Review is the base for the clip. {{Where the press kit files will be hosted, e.g. a shared folder link}}
- [ ] **Record the TikTok / Reels clips** from marketing-assets.md "## 2. TikTok / Reels — 5 clips" on the real iPhone, so they are ready to post on Day 1 onward.
- [ ] **Friends list.** Pick about 10 people with an iPhone on iOS 26. You text them on Day 0.
- [ ] **TestFlight: optional.** Only worth it if you want a creator to try the app before Day 0. External TestFlight testers need a separate beta review. Otherwise skip it and send the store link after Day 0.
- [ ] **Small Business Program: skip for now.** It lowers Apple's cut on paid sales. The app is free, so it doesn't matter until there is paid revenue.

Nothing is posted before the store link works. If Apple asks for more info again, Day 0 just moves.

---

## Schedule (Day 0 = approval)

One subreddit per day at most. For the first 4 hours after each post, reply to every comment. Each day has one main act; everything else is optional.

| Day | Main act | Also |
|---|---|---|
| **Day 0** | Open the store link on your iPhone, install from the App Store, set one alarm, check it rings. Then post **r/SideProject** (finding 1). | Text the friends list. X: finding 1, plus 3 to 5 replies under big morning-routine or founder posts that day. |
| Day 1 | **Creator DMs** (creator-outreach.md "## 2. Creators to DM"), with the live link, no TestFlight needed. | TikTok / Reels clip 1. X: finding 2. |
| Day 2 | **r/iOSProgramming** dev post (finding 7). | X: finding 7 (build note). X replies. Schedule Product Hunt for the next weekday, 12:01am PT. |
| Day 3 | **Product Hunt** (if Day 3 falls on a weekend, move it to the next weekday). Maker comment first. | **Numbers check 1** (decision tree). |
| Day 4 | **Newsletter pitches** (creator-outreach.md "## 3. The 5 newsletters that matter", pitch text in marketing-assets.md "## 4. Newsletter pitch"). | TikTok / Reels clip 2. X: finding 3. |
| Day 5 | **r/getdisciplined** (finding 2), if its rules allow it. | Follow up on creators who replied. |
| Day 6 | **r/productivity** (1c. r/productivity, bedtime cost), if its rules allow it. | TikTok / Reels clip 3. X: finding 4. |
| Day 7 | **Press release** to 9to5Mac, MacStories and the long shots (creator-outreach.md "## 4. Press release"). | **Numbers check 2.** |
| Day 8 | **r/sleep** (finding 4), if its rules allow it. | X: finding 5. |
| Day 9 | TikTok / Reels clip 4. | X: finding 6. X replies. |
| Day 10 | **r/SwiftUI** (1f. r/SwiftUI MeshGradient post, code only, no link). | One follow-up to creators and newsletters that didn't answer. |
| Day 11 | TikTok / Reels clip 5. | X: best-performing finding again, new angle. |
| Day 12 | Repeat the format of the best channel so far (from the numbers). | |
| Day 13 | r/SideProject follow-up only if there is news (1.0.1 with Tim Cook live, or real numbers to share). | |
| Day 14 | **Post-mortem** (template below). Decide what happens next. | |

When 1.0.1 goes live (any day): post the Tim Cook and Indra Nooyi news on X and update the promotional text (can change without a new version).

---

## Decision tree

| If | Then |
|---|---|
| Numbers check (Day 3, Day 7): one campaign link clearly leads in downloads | Move that channel's next post earlier and reuse its format with the next finding. |
| A channel brought 0 downloads after 48 hours | Don't post there again this launch. Put the time into the leading channel. |
| A Reddit post gets removed | Read the removal reason. Don't repost in that sub. Go to the next one. |
| A clip or post gets far more views than your others (10x or more) | Strike: 2 to 3 follow-ups in the next 48 hours with the next findings. Pin a comment with the link. |
| Many page views, few downloads | The listing is the problem, not the traffic. Do the "optional for 1.0.1" listing changes below. |
| A creator asks for money | No budget. Decline politely. The app is free, so there is nothing else to trade. |
| A journalist replies | Answer within an hour with the press kit. |
| People ask for features (streaks, weekday picker, bedtime reminder) | Log them in ClickUp with how many asked. Don't build before Day 14. |
| Someone questions a person's time | Point to the source shown in the app. If the source is wrong, fix it in 1.0.1. |
| Day 14: strangers found it and set alarms | Keep going in the one channel that worked; plan 1.0.1 as a new finding. |
| Day 14: next to no downloads from strangers | Park the app and go back to the AlarmKit Starter Kit. |

---

## App Store listing

### Submitted with 1.0 (en-US, from App Store Connect)

| Field | Value |
|---|---|
| Name | Sleep Like CEO |
| Subtitle | Wake up on a CEO's schedule |
| Category | Lifestyle |
| Keywords | alarm,wake up,morning routine,early riser,sleep schedule,bedtime,5am,habits,productivity,alarm clock |
| Promotional text | Pick a famous founder or CEO, see when they reportedly wake and sleep, and set a real alarm for their wake time in one tap. |
| Screenshots | 4, 6.5" (1284x2778), no caption overlays: onboarding, the list, Bob Iger's screen, Jeff Bezos's screen. Made by `scripts/app-store-screenshots.sh`. Captioned versions for the next upload: `scripts/app-store-frames.sh` (see below). |

Description (verbatim):

```
Ever wondered what time the people running the world's biggest companies get up?
Sleep Like CEO collects the wake-up and bedtimes that well-known executives and founders have shared in interviews. Pick one, see their night at a glance, and set a real alarm for their wake time with one tap.
What you get
• Famous early risers, sorted by wake time
• Each person's reported bedtime, wake time and hours of sleep
• A short note on how they start the day, with its source
• One-tap alarms that ring like the Clock app, even in silent mode and Focus
• Repeat daily to turn it into a habit
Private by design
No account, no ads, no tracking. The app collects no data and works offline.
The times come from public interviews and articles. They are estimates, not verified schedules. Sleep Like CEO is not affiliated with or endorsed by any person or company shown.
```

"No account, no tracking, no data collected" is worth a line in every post.

### Optional for 1.0.1

Ideas from the June plan that still fit what the app does. None is needed for launch.

- **Captioned screenshots: built, not uploaded.** `scripts/app-store-frames.sh` turns the raw captures in `build/screenshots/` into 4 captioned frames in `build/store-frames/` (1284x2778, no alpha, warm cream background, New York italic headlines). Order and copy, every claim from the facts list in marketing-assets.md:
  1. Iger's screen: "Up at 04:15. In bed by 22:00." / "One tap sets their wake time as your alarm."
  2. List: "Pick whose morning to borrow." / "10 founders and leaders, from 04:15 to 08:00."
  3. Bezos's screen: "Nobody here sleeps under 6 hours." / "See the bedtime behind every wake time."
  4. Onboarding: "No ads. No account. No tracking." / "Rings through silent mode and Focus."
  Rules behind it (research 2026-10-16): the first 3 frames show in search results, so they carry the sale; no person's name in a headline (implied endorsement, Guideline 2.3.9 / 5.2.1), names stay inside the app screens with the "Not affiliated" line uncropped; no "Free" or prices in captions (2.3.7); "real wake times" is false (they are reported estimates), "real alarm" is true. Screenshots can't change on the live 1.0 version: they go up with 1.0.1, or now as a Product Page Optimization test (no new build needed). If `build/screenshots/` is empty, the live listing's originals download at full size from the iTunes lookup API's `screenshotUrls` with the size part replaced by `1284x2778bb.png`. Known break (2026-10-16): `app-store-screenshots.sh` pins the iOS 26.3 simulator runtime, which is no longer installed, and it empties `build/screenshots/` before it fails.
- **Promotional text** once Tim Cook is back: mention him by name. Promo text can change without a review.
- **Secondary category** Health & Fitness (June plan). Currently set: Utilities (App Store Connect API, 2026-09-30); primary is Lifestyle.
- **Keywords.** The June keywords were guesses, never checked with a keyword tool. Keep people's names out of the keyword field (the June list had Tim Cook and Goggins; Goggins isn't in the app, and naming real people in keywords is a review risk).
- **What's New for 1.0.1** draft: "Tim Cook and Indra Nooyi join the list." Only once that build exists.

Dropped from the June plan (not true for 1.0): 20 personas, the Tim Cook / Goggins subtitle, streak, bedtime nudge, weekday picker, share card and premium pack screenshots, the 1290x2796 size.

---

## Post-mortem (Day 14)

Set the targets on Day 0, before the first post. {{TARGETS: set on Day 0, e.g. downloads from strangers by Day 14}}

| Metric | Actual | Target | Delta |
|---|---|---|---|
| App Store impressions | | | |
| Product page views | | | |
| Downloads, total | | | |
| Page view to download rate | | | |
| Downloads: best campaign link (name it) | | | |
| Downloads: friends link | | | |
| Posts in the finding series | | 5+ | |
| Reddit: posts made / removed | | | |
| Reddit: top post score | | | |
| TikTok / Reels: total views | | | |
| TikTok / Reels: best clip | | | |
| Product Hunt: rank | | | |
| Newsletters pitched / mentions | | | |
| Creators DMed / replied / posted | | | |
| Press pitched / articles | | | |
| Ratings and reviews (count, average) | | | |
| Crash reports | | | |

Write down three things:
1. The channel that brought the most downloads. It's rarely the one you expected.
2. The post or asset that flopped hardest, so it isn't repeated.
3. Keep, 1.0.1, or park: one sentence on what happens next and why.

---

## Still open

- Reach numbers for each channel (table above).
- Creator, newsletter and press addresses in creator-outreach.md are unverified (the June notes say at least one came from memory). Check each on the person's own site before sending.
- Which person people pick in the app is unknowable: the app has no analytics by design. Ask in comments instead.
