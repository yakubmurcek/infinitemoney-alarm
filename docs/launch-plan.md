Updated 2026-09-30 for 1.0 (in App Review). Facts checked against the code and App Store Connect.

# Launch plan: background and "later" ideas

**The runbook is [execute-this.md](execute-this.md)**: status, checklist, day-by-day schedule, decision tree, listing, post-mortem. This file keeps only the reasoning behind it and the ideas that are not built. The June version (paid app, 20 people, $1,000 goal by June 30) is gone; its calendar, listing and copy were either wrong for 1.0 or duplicated elsewhere.

---

## Why this app, and for whom

**Positioning.** Other alarm apps either make you work to switch the alarm off (Alarmy), track your sleep (Sleep Cycle) or tell you stories (Calm). Sleep Like CEO borrows someone's morning: the goal is a real person's wake time, not a number you picked. Competitor details are in [competitive-analysis-2026-06.md](competitive-analysis-2026-06.md); that file was built from names, ratings and descriptions, not screenshots, so check before citing it.

**The angle that holds up: the bedtime cost.** Every "wake up earlier" tip skips the evening. The person screen shows it plainly: Bob Iger wakes at 04:15, so he is in bed at 22:00, a 6h 15m window. That is the hook for the sleep and discipline audiences, and it works without any unbuilt feature.

**Who it's for, in the order the runbook reaches them:**

| Audience | Why they care | Where |
|---|---|---|
| Indie makers | A solo-built app on a new Apple framework | r/SideProject, Product Hunt, X replies |
| iOS devs | AlarmKit is new; the simulator permission gotcha is useful to them | r/iOSProgramming, r/SwiftUI |
| Routine / discipline crowd | Famous wake times are the finding; the app is the tool | r/getdisciplined, r/productivity, TikTok / Reels |
| People who sleep badly | The bedtime math, not the early alarm | r/sleep |
| Apple press | New AlarmKit app, private by design | 9to5Mac, MacStories |

**Private by design is an asset.** The app makes no network requests, has no analytics and no account, and stores 2 local settings. Say it in every post.

**Limits to keep in mind.** iPhone only, iOS 26+, 10 people. Anyone on Android or an older iOS can't use it, so broad audiences likely convert worse than Apple-heavy ones.

---

## Later, not built

None of this is in 1.0. Kept so the reasoning isn't lost; nothing here is planned until the post-mortem says the app has users.

### Pricing (from the June plan, never shipped)

- June idea: free with 8 people, a $2.99 one-time "Premium Routines Pack" for 8 more, plus a $0.99 / $2.99 / $4.99 tip jar. No subscription.
- Cost structure: Apple takes 30%, or 15% in the Small Business Program. So $2.99 nets about $2.54 at 15%. One-time purchase, not recurring.
- June reasoning: keep $2.99 rather than $1.99 to protect a "premium" feel; test $1.99 / $2.99 / $3.99 with StoreKit product variants once there is traffic. The 2 to 4% free-to-paid conversion the June plan assumed was never sourced.
- Only matters once enough strangers use the free app. The Small Business Program only matters once there is paid revenue.

### Features the June plan assumed (none built)

Streaks, wake journal ("did you wake on time?"), bedtime nudge (with per-person copy), weekday picker, share card image, premium pack, tip jar, widgets. The June "in-app conversion tweaks" all depended on the premium pack and these features, so they are dropped.

### People

- Tim Cook and Indra Nooyi: cut before review, planned back in 1.0.1 (ClickUp task).
- Possible future people, never in the app: David Goggins, Haruki Murakami, Andrew Huberman, Mark Wahlberg, Kobe Bryant, Michelle Obama, Jocko Willink, Toni Morrison, Steve Jobs. Each would need a sourced wake time and bedtime before being added.
