# Feature Brainstorm — Sleep Like CEO

## Context

A SwiftUI iOS app for borrowing a CEO's morning. Pick a person from the curated roster; the app schedules a real wake alarm via AlarmKit at their reported time, nudges you to wind down 30 min before their bedtime, tracks your wake streak, and lets you share a card when you rise.

The aesthetic (nebula gradients, glassmorphic cards, serif italics, accent glows) is the strongest thing about the app — anything we add has to live up to that bar.

This is the running curated menu of features, ranked by impact × shippability for a solo-dev iOS app. Items that have shipped sit in their own section at the bottom for the record.

## Product thesis (use this as the filter)

**The pitch isn't "an alarm app." It's "borrow a CEO's identity for one morning."** Every feature should reinforce one of three things:

1. **Identity** — the fantasy of waking like Bezos, Cook, Wintour.
2. **Ritual** — the morning is a cinematic, almost sacred event.
3. **Continuity** — what you do today connects to who you become.

If a feature dilutes the fantasy (generic alarm UX, sponsored content, friction), drop it.

---

## Top picks (recommendations)

### 1. Sleep-cost honesty surfacing

The app sells the fantasy without showing the receipt. Choosing Wahlberg (02:30 / 19:30) demands lights-out at 19:30 tonight; Nooyi means a 4-hour night. Surface this once, italic, on the detail view:

> *To wake at 02:30 you sleep at 19:30 tonight — 7 hours.*

If the user's typical bedtime-nudge dismissal sits 1+ hour later, flag the gap gently: *"Your usual lights-out is 22:40 — that's 5h with this choice."*

The current product is silent here, which makes streak failure feel personal when it's actually math. This converts streak failure into a known cost the user opted into — the highest-leverage retention move for the cohort that *almost* sticks.

**Fits:** Continuity (respect for the user).
**Touchpoints:** Derived sleep-duration field on `Person`, one line in `PersonDetailView`, dismissal-time inference on `NudgeService`.
**Scope:** Half a day. Zero new surfaces.

### 2. Routine timeline → "Your CEO right now"

The moment after the user taps "I'm up" is currently silent — the biggest missed beat in the loop. Extend `Person` with optional `timeline: [{at: "HH:MM", what: "..."}]` and surface a single live card on dismissal:

> *It's 04:12. Tim is on the treadmill right now. In 18 minutes he sits down to read.*

The card auto-advances minute by minute. The same data powers a "first hour" scroll in `PersonDetailView`, which fixes the "notes is one block-quote" weakness the app has always had. Subsumes the older "rich person profiles" and "first hour audio" ideas — text + auto-advance is enough, no TTS needed.

**Fits:** Ritual + Identity.
**Touchpoints:** `Person.swift` schema bump, data backfill in `people.json`, new `RoutineNowView`, entry point on the "Did you wake?" pill in `PeopleListView`.
**Scope:** 1–2 days incl. data work across all 20 personas.

### 3. Wake-photo Polaroid

After "I'm up," a one-tap optional photo from the front camera. Stored locally, threaded into the share card as a small Polaroid corner. Front camera comes up framed; no editing surfaces; one tap → done.

This is the cultural quote the app already invokes — Wahlberg, Jocko, and Goggins literally post a wake photo every morning as their own proof. Adopting that ritual makes the heroes endorse the loop implicitly.

**Fits:** Identity + Continuity.
**Touchpoints:** `AVFoundation` capture sheet, on-disk store keyed to `WakeEntry.id` in Application Support, render hook in `WakeCardView`. A grid view of past wake photos is the natural follow-on — personal continuity feed for free.
**Scope:** 1–2 days. Privacy posture is clean: photo never leaves the device unless the user shares.

### 4. Sunrise-anchored alarms

Wintour's 05:00 lines up with Manhattan summer dawn; Murakami's 04:00 with Tokyo summer dawn. Per-person toggle: *"Wake at sunrise like Anna does."* Alarm time drifts with the season — mirroring how the heroes' actual routines drift in real life.

The most distinctly anti-Clock-app feature on the menu. Apple Clock will never ship a sun-tracking alarm.

**Fits:** Ritual (seasonal magic).
**Touchpoints:** CoreLocation permission on toggle, NOAA solar formula in pure Swift (no network — a couple dozen lines), toggle on `PersonDetailView`, "sunrise drift" line on the wake card.
**Scope:** ~2 days. Curate carefully — only offer for personas whose source explicitly cites dawn, not the 06:30 "I read the paper" types.

### 5. Day-shape triad — "Compose your day"

Today you borrow one person's wake. The biggest brand expansion: let users compose a day from up to three people — wake (Tim Cook 03:45), a deep-work block (Murakami until 10:00), an evening person (Huberman wind-down at 21:00). Each owns a time-of-day slot. Critically, the **bedtime nudge** comes from the *evening* person, not the wake person.

The pitch becomes: *Sleep like CEO. Live like three.*

The single biggest identity differentiator on the menu. Turns one-shot novelty into a daily *outfit* of routines and makes the curated roster combinatorial instead of choose-one.

**Fits:** Identity (deepest).
**Touchpoints:** Slot persistence (UserDefaults bitmask or small SwiftData model), new compose UI, `NudgeService` rerouted to evening person, list view re-themed around "today's triad."
**Scope:** ≥1 week — the one big bet on this list. Stays on-device.

---

## Other strong ideas (worth a look, lower priority)

### Practical / habit

- **Lock-screen Live Activity countdown.** "4h 23m until you rise like Bezos." iOS 26 Live Activities are first-class; Dynamic Island gives a defining brand moment. Moderate lift.
- **Apple Health sleep integration.** Read actual sleep duration from HealthKit; show "you slept 6h 12m last night, Tim Cook averages 6h 15m." Validates streaks without manual taps. Big privacy ask — surface why on the prompt.
- **Mid-day alignment check.** One optional notification at 13:00 — *"Sundar's on his second newspaper now. Copy a 30-second moment?"* Cheap continuity hook that extends the borrowed identity past the morning without adding app surface.

### Community / social (most need backend — bigger lifts)

- **Anonymous global wake counter.** "23,418 others rose with Tim Cook today." One Cloudflare Worker + KV store, single counter per (person × day). Powerful psychological hook ("you're not alone at 04:00"), tiny infra. **Best pick if you want one community feature.**
- **Friend pact / accountability buddy.** Two users pick the same CEO; both get a nudge if either sleeps through. Heavy: accounts, push, identity, abuse handling. High retention if it works.
- **Cohort starts.** "30 days with Indra Nooyi — starts Monday with 412 others." Group commitment. Big scope but excellent fit for the ritual thesis.
- **Ranked friends list.** "Sundar woke first today (06:12)." Strava-style. Needs accounts.
- **Routine submissions.** Users propose new figures with sources; community upvotes. Moderation cost is significant — fact-checking "wake time" claims is hard.

### Cool / story / fantasy-deepening

- **Constellations / journeys.** "The Founder Path" — wake with Bezos, Brin, Page, Musk over 30 days. Earn a constellation badge. Adds meta-progression on top of streaks.
- **Themed packs.** "Athletes" pack, "Writers at dawn" pack, "Women who built things" pack — curated 6-packs with a narrative thread.
- **Custom person.** Add your own role model with a wake time. Defeats the curated thesis if too prominent — make it a "friends & family" tab so the canonical figures stay the hero.
- **Home-screen widget.** Tonight's bedtime + tomorrow's wake person, rendered in the same nebula style. Glanceable commitment without opening the app.

### Data integrity / quality of life

- **Tappable source URLs.** `source` is currently displayed but isn't clickable. Adding an optional `sourceURL` field opens the original interview/article in Safari.

---

## Anti-recommendations (skip these)

- **Sponsored CEO routines.** "Wake like Sara Blakely (presented by Spanx)." Kills the magic instantly.
- **Group chat / social feed.** Moderation cost is enormous; the app's tone gets ruined by spam. The anonymous counter or friend-pact patterns get the social benefit without the chat surface area.
- **AI-generated "your personal CEO."** Gimmicky; the whole point is borrowing a *real* identity, not a synthetic one.
- **Generic alarm features** (multiple alarms per day, complex schedules, snooze customization). The system Clock app does this. Don't compete there.

---

## Technical constraints to know

- **AlarmKit doesn't fire callbacks** when an alarm rings or is dismissed. The "did you wake on time" check uses a `UNUserNotification` follow-up + app foreground time (see `WakeJournal`). HealthKit sleep data is the only better signal available.
- **iOS 26+ only.** AlarmKit-locked. Anything we build is for a small, fresh-OS audience — lean into that (Live Activities, latest SwiftUI features).
- **Local-only today.** Streaks/history live in `App Support/WakeJournal.json`. Migration to SwiftData is straightforward when needed.
- **No backend.** Anything community-flavored requires standing up something. Cloudflare Workers + KV is cheapest for read-heavy counters; full social needs Firebase / Supabase / your own.

---

## Implementation order (recommended)

1. **Sleep-cost honesty surfacing** — half a day, zero new surfaces, biggest retention safety net.
2. **Routine timeline** — fills the post-wake hole; biggest "this app is special" upgrade for existing users.
3. **Wake-photo Polaroid** — closes the share-card personalization loop.
4. **Sunrise-anchored alarms** — seasonal magic, distinctly anti-Clock-app.
5. **Day-shape triad** — the one big bet. Hold until 1–4 have validated that users want a deeper relationship with the roster.

All five remain on-device. After them, the next strategic decision is whether to stand up an anonymous-counter backend (cheapest first community feature) or invest in the triad — they're substitute bets, not complements.

---

## Shipped (for the record)

These were chosen from earlier rounds of this menu and are now in the app. Kept here so the doc reads as a continuous strategic record, not just a wish list.

- **Diverse personas.** Roster grew from 12 mostly-male tech CEOs to 20 across athletes, writers, scientists, and cultural figures. `App/people.json`.
- **Bedtime nudge.** `UNUserNotification` 30 min before `sleepTime`, per-person toggle on the detail view. `App/NudgeService.swift`.
- **Repeating weekday alarms.** AlarmKit weekly recurrence + chip picker (M T W T F S S) with Weekdays / Weekends / Every day shorthand.
- **Streak + post-alarm "I'm up" tap.** `WakeJournal` records pending entries on every schedule, surfaces a "Did you wake?" pill in a 6h window, drives the `DAY N` accent eyebrow on `PersonCard`. `App/WakeJournal.swift`.
- **Shareable wake card.** 9:16 portrait via `ImageRenderer` at 3× scale, shared through `UIActivityViewController`. `App/WakeCardView.swift`.
- **Auth-revoked banner.** Dismissible banner on scene-active when AlarmKit permission has been revoked, closing the silent-failure gap that previously only surfaced when the user tapped Set. `AlarmService.isAuthorizationDenied`.
