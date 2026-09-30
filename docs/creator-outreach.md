# Creator Outreach + Press Kit: Sleep Like CEO

Updated 2026-09-30 for 1.0 (in App Review). Facts checked against the code and App Store Connect.

**Purpose:** who to contact, what to send them, the press release and the press kit.
**Pairs with:** [`docs/execute-this.md`](execute-this.md) (when to send what) and
[`docs/marketing-assets.md`](marketing-assets.md) (the posts and the newsletter pitch).

---

## 1. Before you send anything

- Send nothing before Day 0 (the day Apple approves the app). The App Store link 404s until then.
- Send the App Store link. TestFlight is only for a creator who wants it before Day 0 (execute-this.md checklist).
- Every follower count and email address in sections 2 and 3 comes from the June 2026 draft and
  was **not re-checked**. Confirm each address on the person's own site before sending.
- Lead every message with a finding (Iger 04:15, Zuckerberg 08:00, almost 4 hours apart; nobody
  on the list sleeps under 6 hours), then the app. Never "I built an app, would you share it".
- App Store: `{{CAMPAIGN_LINK:creator-<handle>}}` (one per creator, names in execute-this.md) · Contact: `murcja812@gmail.com`

---

## 2. Creators to DM

Nine left of the original twelve. Three were dropped because their pitch no longer works:

- **Andrew Huberman / Huberman Lab**: the pitch was "you're one of the personas". He isn't in the app.
- **David Perell**: the pitch was the writers' routines (Murakami, Morrison, Obama). None of them are in the app.
- **Arvid Kahl**: the pitch was a $2.99 IAP and a revenue target. The app is free and earns nothing.

Counts are June 2026 estimates.

### Tier 1: most likely to engage

**1. Sahil Bloom** (~1M X, ~500k newsletter)
- **Why:** writes about habits and routines; shares tools.
- **Channel:** X DM, plus the newsletter contact on his site (June draft had `sahil@sahilbloom.com`, unverified).
- **DM:**
> Hi Sahil. I collected the wake and bed times 10 CEOs and founders have given in interviews. Iger gets up at 4:15, Zuckerberg at 8:00, and none of them sleeps under 6 hours; the early ones are just in bed by 22:00. I made it into a free iPhone app that sets a real alarm at any of their wake times: {{CAMPAIGN_LINK:creator-sahilbloom}} (iPhone, iOS 26+, free, no account, no tracking). Thought the bedtime angle might fit something you write. No ask beyond a look.

**2. Ali Abdaal** (~6M YouTube, ~2M Instagram)
- **Why:** productivity and morning-routine content; iPhone user.
- **Channel:** Instagram DM, then X DM. His team usually handles pitches.
- **DM:**
> Hi Ali. Small thing you might enjoy: of 10 CEOs and founders who've shared their schedules, the earliest riser (Bob Iger, 4:15) and the latest (Zuckerberg, 8:00) are almost 4 hours apart, and nobody sleeps under 6 hours. I put them in a free iPhone app that shows each night and sets a real alarm at their wake time: {{CAMPAIGN_LINK:creator-aliabdaal}} (iPhone, iOS 26+, free, no account, no tracking). Would love your read on it.

**3. Matt D'Avella** (~3M YouTube, ~1M Instagram)
- **Why:** morning routines, minimalism, habit experiments.
- **Channel:** Instagram DM.
- **DM:**
> Hi Matt. I went through the reported schedules of 10 CEOs and founders and the surprise was the evenings: Iger, Schultz and Nadella are all in bed by 22:00. The early start is really an early bedtime. I built a free iPhone app that puts bedtime and wake time side by side and sets the alarm: {{CAMPAIGN_LINK:creator-mattdavella}} (iPhone, iOS 26+, free, no account, no tracking). Could make a fun "I tried Iger's schedule" episode if that's ever your thing.

### Tier 2

**4. Cal Newport** (~500k X, ~150k newsletter)
- **Channel:** the press contact on his site (June draft had `calnewport@gmail.com`, unverified).
- **Angle:** the anti-hustle reading of the data: nobody on the list sleeps under 6 hours, and the app shows the bedtime cost next to the wake time.

**5. Ben Tossell** (~100k X, indie maker community)
- **Channel:** X DM.
- **Angle:** small, free, solo-built iPhone app on Apple's new AlarmKit; lead with the 4:15 vs 8:00 finding.

**6. Marc Lou** (~150k X, ships indie apps fast)
- **Channel:** X DM.
- **Angle:** a free app built on AlarmKit, and the iOS 27 simulator gotcha (the permission prompt never shows, it resolves to denied). Keep it short.

### Tier 3: lower priority

**7. Riley Brown** (TikTok ~1M, iOS dev content)
- **Channel:** TikTok DM.
- **Angle:** the TikTok clips from `docs/marketing-assets.md` section 2 as the hook; offer the screen recordings.

**8. Chris Williamson** (~4M YouTube, Modern Wisdom)
- **Channel:** the management email on his website.
- **Angle:** long shot. The sleep finding (all 10 get 6 to 8 hours) fits his audience better than the app itself.

**9. Andrew Schulz / Flagrant or similar comedy podcasts**
- Off-brand for an alarm app. Skip unless you have a warm intro.

### Don't pitch

- **Tim Ferriss directly.** Media team; if at all, use the long-shot email in `docs/marketing-assets.md` 4b via `tim.blog/contact`.
- **Lex Fridman.** Doesn't do product pitches.
- **Major news anchors.** Wrong audience.
- **"5AM Club" / Robin Sharma's team.** Adjacent product, no reason to help.

---

## 3. The 5 newsletters that matter

Use the pitch in `docs/marketing-assets.md` section 4a, adjusted per newsletter. Only send once
you have something true to say about traction, or leave traction out entirely. Timing is in
`docs/execute-this.md`. Contacts are from the June draft and **unverified**.

| Newsletter | Audience | Fit | Contact (unverified) |
|---|---|---|---|
| **Indie Hackers** | indie founders | best fit | `team@indiehackers.com` |
| **The Hustle** | startup and tech | good | `tips@thehustle.co` |
| **Morning Brew** (lifestyle) | general consumers | good | `lifestyle@morningbrew.com` |
| **Product Hunt Daily** | tech enthusiasts | only if the PH launch does well | none, the PH launch is the pitch |
| **Khe Hy** | productivity, life design | good | `khe@khethinks.com` |

Long shot: Tim Ferriss (`tim.blog/contact`), pitch 4b in `docs/marketing-assets.md`.
Huberman Lab was dropped (see section 2).

---

## 4. Press release

**Send to (addresses from the June draft, unverified):** `tips@9to5mac.com`,
`editorial@macstories.net`. Long shots: `hello@techcrunch.com`, `editorial@theverge.com`. Attach
the press kit PDF and the 4 screenshots (section 5).

```
FOR IMMEDIATE RELEASE

Sleep Like CEO: an iPhone alarm set to the wake times of 10 well-known CEOs and founders

{{DAY0_DATE}}. Independent developer Jakub Murcek has released Sleep Like CEO, a free iPhone app that collects the wake and bed times 10 well-known CEOs and founders have given in interviews and sets a real alarm at any of them in one tap.

The list runs from Bob Iger, who reportedly gets up at 4:15, to Mark Zuckerberg at 8:00. It also includes Howard Schultz, Anna Wintour, Satya Nadella, Richard Branson, Sundar Pichai, Bill Gates, Jeff Bezos and Elon Musk. For each person the app shows their reported bedtime, wake time and hours of sleep, a short note on how they start the day, and the source. None of the 10 reports sleeping less than six hours.

Alarms use Apple's AlarmKit, so they ring through silent mode and Focus like the built-in Clock app, and can repeat every day. The app has no account, no ads and no tracking, and works offline.

The times are estimates from public interviews. The app is not affiliated with or endorsed by anyone shown.

Sleep Like CEO is free on the App Store for iPhone, iOS 26 or later.

App Store: {{CAMPAIGN_LINK:press}}
Website: https://sleeplikeceo.vercel.app
Contact: Jakub Murcek, murcja812@gmail.com
```

---

## 5. Press kit

A one-page PDF to attach to press and newsletter pitches (`pandoc` from the block below is enough),
plus the 4 real App Store screenshots: onboarding, the list, Bob Iger's screen, Jeff Bezos's
screen. They are 1284x2778 PNGs, generated by `scripts/app-store-screenshots.sh` into
`build/screenshots/` (not committed; run the script to get them).

```markdown
# Sleep Like CEO: Press Kit

**Released:** {{DAY0_DATE}}
**Developer:** Jakub Murcek, independent, solo
**Contact:** murcja812@gmail.com
**App Store:** {{CAMPAIGN_LINK:press}}
**Website:** https://sleeplikeceo.vercel.app
**Price:** Free. No in-app purchases, no ads, no subscription.
**Requires:** iPhone, iOS 26 or later
**Category:** Lifestyle

## The app
Sleep Like CEO collects the wake and bed times that 10 well-known CEOs and founders have given in interviews, shows each person's night at a glance, and sets a real alarm at their wake time in one tap.

## The 10 people (reported wake time)
Bob Iger 4:15, Howard Schultz 4:30, Anna Wintour 5:00, Satya Nadella 5:30, Richard Branson 5:45, Sundar Pichai 6:30, Bill Gates 7:00, Jeff Bezos 7:00, Elon Musk 7:00, Mark Zuckerberg 8:00.

## What it does
- A list of the 10, sorted by wake time, with search
- Per person: wake time, bedtime, hours of sleep, a note on how they start the day, and its source
- One-tap alarms built on Apple's AlarmKit that ring through silent mode and Focus
- "Repeat every day" and a countdown to the next ring

## Findings from the data
- Earliest to latest riser: 4:15 (Iger) to 8:00 (Zuckerberg), almost 4 hours apart.
- None of the 10 reports sleeping under 6 hours; the average is about 7.
- Gates, Bezos and Musk all wake at 7:00, with bedtimes of midnight, 11pm and 1am.

## Privacy
No account, no ads, no tracking, no network requests. Works offline.

## Note on the data
Times are estimates from public interviews and articles, not verified schedules. The app is not affiliated with or endorsed by anyone shown.

## Founder quote
{{QUOTE: one or two sentences in your own words about why you made it. Draft to approve or replace: "I kept reading about CEOs who get up at 4am and never saw the bedtime next to it. Once you see both numbers side by side, the early start stops looking like willpower." Only use it if it's true for you.}}

## Screenshots
4 PNGs attached, 1284x2778: onboarding, the list, Bob Iger, Jeff Bezos.

## Contact
Jakub Murcek, murcja812@gmail.com
```

---

## 6. Low-hanging installs outside the plan

**Friends and family with iPhones.** A personal message with the App Store link: "I made this,
it's free, would you try it and tell me what's confusing?" If they like it, ask for an honest
review. Don't ask for 5 stars.

(Dropped from the June draft: the Apple Small Business Program, irrelevant for a free app; and a
`press@sleeplikeceo.com` forwarder, there is no owned domain. Use `murcja812@gmail.com`.)

---

## 7. Prep checklist before Day 0

- [ ] Check App Store Connect > App Analytics shows the app (impressions, product page views, downloads). The app itself has no analytics.
- [ ] Create a campaign link per channel (`creator-<handle>`, `press`, `newsletter-<name>`, ...) in App Analytics > Campaigns; the full name list is in execute-this.md.
- [ ] Run `scripts/app-store-screenshots.sh` and keep the 4 PNGs ready to attach.
- [ ] Build the press kit PDF from section 5 once `{{DAY0_DATE}}` and the quote are filled.
- [ ] Verify each creator and newsletter address on their own site.

Order and timing: [`docs/execute-this.md`](execute-this.md).
