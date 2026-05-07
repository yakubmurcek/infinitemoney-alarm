# Feature Brainstorm — Sleep Like CEO

## Context

The app today is a beautifully-polished but tightly-scoped iOS alarm app: pick from 12 curated CEOs, schedule an AlarmKit alarm at their reported wake time, done. Pure local, no accounts, no backend, no history, no follow-up. The aesthetic (nebula gradients, glassmorphic cards, serif italics, accent glows) is the strongest thing about it — anything we add has to live up to that bar.

This document is a curated menu of community / "other valuable" features, ranked by impact × shippability for a solo-dev iOS app.

## Product thesis (use this as the filter)

**The pitch isn't "an alarm app." It's "borrow a CEO's identity for one morning."** Every feature should reinforce one of three things:

1. **Identity** — the fantasy of waking like Bezos, Cook, Wintour
2. **Ritual** — the morning is a cinematic, almost sacred event
3. **Continuity** — what you do today connects to who you become

If a feature dilutes the fantasy (generic alarm UX, sponsored content, friction), drop it.

---

## Top picks (recommendations)

### 1. Shareable "wake card" image — high impact, low effort, no backend

When the alarm fires (or the user taps "I'm up"), generate a beautiful share-image: portrait card with the CEO's name, wake time, today's date, streak count. iMessage / IG Stories / X. Zero backend, pure SwiftUI `ImageRenderer`. The aesthetic is already there — the card just freezes it.

Why it matters: this app has no growth loop. A share image *is* the growth loop. One tap turns a private ritual into a story your friends see. Indie apps live or die on this.

Touchpoints: new `WakeCardView` rendered with `ImageRenderer`, share sheet from `PersonDetailView.swift`. ~150 lines.

### 2. Streak + post-alarm "I'm up" tap — habit loop

The single weakest thing about the app right now: the alarm fires and… nothing. No record, no streak, no signal you actually got up. Add:

- A "Did you wake on time?" pill that surfaces when the app is opened within ~30 min of an alarm firing
- One tap → increments streak for that person; another tap → "snoozed" / "slept through"
- Streak count surfaces on `PersonCard` ("Day 14 with Tim Cook") and on `PersonDetailView` hero

Why it matters: streaks turn a one-shot novelty into recurring usage. Duolingo / Strava have proven this is the single highest-leverage habit feature.

Touchpoints: new `WakeJournal.swift` (SwiftData or JSON in Application Support), `AlarmService` schedules alongside a UNNotification at T+15m as the "did you wake?" trigger, small `StreakBadge` overlay on cards. ~200–300 lines.

Constraint: AlarmKit doesn't tell you if the user actually stopped vs slept through. The 15-min follow-up notification is the cleanest signal we have without HealthKit.

### 3. Diverse personas — pure data work, huge "cool" delta

The current 12 are 11 men and Anna Wintour, 11 American business leaders and… Anna Wintour. Add:

- **Athletes** — Kobe Bryant (04:00), Serena Williams, LeBron, David Goggins (04:30)
- **Writers / artists** — Murakami (04:00), Toni Morrison (05:00), Hemingway (05:30), Maya Angelou
- **Scientists / academics** — Adam Grant, Andrew Huberman (~06:00), Frans de Waal
- **Cultural figures** — Michelle Obama (04:30), Oprah, Beyoncé
- **Outliers** — Mark Wahlberg's famously-insane 02:30, Jocko Willink 04:30 with the picture

Why it matters: the app's entire value proposition is "borrow an inspiring identity." A list dominated by one demographic narrows the audience by 80%. This is just JSON + sourced quotes — zero engineering, but it transforms who the app is *for*.

Touchpoints: `App/people.json` only. Day of work.

### 4. Bedtime nudge — uses data you already have

Every person has `sleepTime`, but it's only displayed. Use it: schedule a `UNUserNotification` 30 min before "lights out" — *"Tim Cook is in bed in 30 minutes. To rise at 03:45, you start now."* Tappable; opens a wind-down view (could just be the detail page initially).

Why it matters: turns the app from a 10-second-per-day tool into something that's present in your evening. Zero backend, ~50 lines, perfect thesis fit ("ritual").

Touchpoints: extend `AlarmService.swift` to schedule a paired `UNUserNotification` when wake alarm is set. Settings toggle on detail view.

---

## Other strong ideas (worth a look, lower priority)

### Practical / habit

- **Repeating weekday alarms.** Currently `repeats: .never`. AlarmKit supports `.weekly([.monday, .tuesday, ...])`. Real users want Mon–Fri Tim Cook, weekend off. Single AlarmKit field change + a weekday picker.
- **Lock-screen Live Activity countdown.** "4h 23m until you rise like Bezos." AlarmKit Live Activities are first-class on iOS 26 — moderate lift.
- **Apple Health sleep integration.** Read actual sleep duration from HealthKit; show "you slept 6h 12m last night, Tim Cook averages 6h 15m." Validates streaks without manual taps. Big privacy ask.
- **Bigger fail surface.** If alarm authorization is revoked, today the only signal is when they tap "Set." A persistent banner on the list view ("Alarms are off — tap to fix") catches the silent failure.

### Community / social (most need backend — bigger lifts)

- **Anonymous global wake counter.** "23,418 others rose with Tim Cook today." One Cloudflare Worker + KV store, single counter per (person × day). Powerful psychological hook ("you're not alone at 04:00"), small infra. **Best pick if you want one community feature.**
- **Friend pact / accountability buddy.** Two users pick the same CEO; both get a nudge if either sleeps through. Heavy: needs accounts, push, identity, abuse handling. High retention if it works.
- **Cohort starts.** "30 days with Indra Nooyi — starts Monday with 412 others." Group commitment. Big scope but excellent fit for the "ritual" thesis.
- **Ranked friends list.** "Sundar woke first today (06:12)." Strava-style. Needs accounts.
- **Routine submissions.** Users propose new CEOs/figures with sources; community upvotes. Moderation cost is significant — fact-checking "wake time" claims is hard.

### Cool / story / fantasy-deepening

- **Rich person profiles.** Right now `notes` is one sentence shown as a block-quote. Expand into: hero image (silhouette/abstract avatar — no licensing nightmare), 2–3 paragraph routine narrative, a "first hour" timeline, a real podcast/interview embed link. The detail view has room.
- **"First hour with X" audio.** When user opens app post-alarm, a 3-min narrated audio: *"It's 4 a.m. Tim is reading email. Three messages from Asia overnight…"* TTS via ElevenLabs or just text + ambient pad. Defining brand feature; medium effort.
- **Sunrise-anchored alarms.** "Wake at sunrise, like Anna Wintour does in summer." Pull sunrise from CoreLocation; offset relative to that. Seasonal magic.
- **Constellations / journeys.** "The Founder Path" — wake with Bezos, Brin, Page, Musk over 30 days. Earn a constellation badge. Adds meta-progression on top of streaks.
- **Themed packs.** "Athletes" pack, "Writers at dawn" pack, "Women who built things" pack — each a curated 6-pack with a narrative thread.
- **Custom person.** Add your own role model with a wake time. Defeats the curated thesis if too prominent — make it a "friends & family" tab so the canonical CEOs stay the hero.
- **Home-screen widget.** Tonight's bedtime + tomorrow's wake person, rendered in the same nebula style.

### Data integrity / quality of life

- **Make sources tappable when they're URLs.** `source` is currently displayed but isn't clickable. Adding an optional `sourceURL` field opens the original interview/article in Safari.
- **Sleep window math sanity-check.** Some entries have weird windows (Indra Nooyi: sleeps 00:00, wakes 04:00 = 4 hours; Elon: 01:00 → 07:00 = 6h). Surface this clearly so users understand the cost of choosing Indra.

---

## Anti-recommendations (skip these)

- **Sponsored CEO routines.** "Wake like Sara Blakely (presented by Spanx)." Kills the magic instantly.
- **Group chat / social feed.** Moderation cost is enormous; the app's tone gets ruined by spam. The anonymous counter or friend-pact patterns get the social benefit without the chat surface area.
- **AI-generated "your personal CEO."** Gimmicky; the whole point is borrowing a *real* identity, not a synthetic one.
- **Generic alarm features** (multiple alarms per day, complex schedules, snooze customization). The system Clock app does this. Don't compete there.

---

## Technical constraints to know

- **AlarmKit doesn't fire callbacks** when an alarm rings or is dismissed. The "did you wake on time" check has to come from `UNUserNotification` follow-up + app foreground time, or HealthKit sleep data.
- **iOS 26+ only.** AlarmKit-locked. Anything we build is for a small, fresh-OS audience — lean into that (Live Activities, latest SwiftUI features).
- **No persistence layer yet.** Streaks/history need either SwiftData (modern, fast to add) or a JSON file in Application Support. SwiftData is the right call if streaks/journal grow.
- **No backend.** Anything community-flavored requires standing up something. Cloudflare Workers + KV is cheapest for read-heavy counters; full social needs Firebase / Supabase / your own.

---

## Implementation order (recommended)

1. **Diverse personas** — zero engineering, biggest "this is for me" delta. Half a day.
2. **Bedtime nudge** — uses data you already have. Half a day.
3. **Repeating weekday alarms** — small AlarmKit change + weekday picker. Half a day.
4. **Streak + post-wake tap** — foundational habit loop everything else builds on. 2–3 days.
5. **Shareable wake card** — free virality, looks gorgeous, closes the loop. 1–2 days.
6. **Auth-revoked banner** — tiny safety-net. Couple hours.
7. *Then* pick a community feature: anonymous wake counter is the lowest-infra, highest-psychological-hook option.

The first six are all on-device with no backend. After that you've got a real product, and *then* community features have something to attach to.
