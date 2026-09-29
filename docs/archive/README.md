# Archive

Plans and research written before the 1.0 submission (2026-09-29). Kept for
reference; none of them describe the app as it ships. Do not paste copy from
them into App Store Connect or a launch post without rewriting it first.

| File | What it was | Why it's archived |
|---|---|---|
| `execute-this.md` | June launch runbook ("single source of truth") | Built around a June 30, 2026 deadline |
| `launch-plan-2026-06.md` | June launch plan + post-mortem template | Same plan as `execute-this.md`, same deadline |
| `marketing-assets-2026-06.md` | Reddit / TikTok / PH copy | Describes features that were never built |
| `creator-outreach-2026-06.md` | Creator, newsletter and press pitches | Same persona and pricing assumptions |
| `market-research-2026-06.md` | $1,000-in-June strategy + roadmap ideas | Strategy expired; roadmap items never scheduled |
| `competitive-analysis-2026-06.md` | Competitor teardown (refreshed 2026-08-12) | Still useful as research; persona counts in it are out of date |
| `growth-teardown-context-2026-09-22.md` | App dossier written as a brief for a growth analysis | Snapshot from 2026-09-22; roster and onboarding changed since |

## What these docs assume that is no longer true

Checked against `dev` at e6a427e (build 3, the App Review build):

- **Roster.** The docs plan 12 to 20 personas (8 free + 8 or 12 paid). The app
  ships 10 (`App/people.json`). Tim Cook and Indra Nooyi were removed before
  review (8a63fb4); Goggins, Murakami, Huberman, Wahlberg, Kobe, Obama, Jocko
  and Morrison were never in the app.
- **Tim Cook as the hook.** Subtitle, keywords, screenshot 1, the PH tagline
  and TikTok 1 all lead with him. He is not in 1.0.
- **Money.** The docs assume a $2.99 premium pack and a tip jar. The app is
  free with no StoreKit code, so all revenue math in them is zero.
- **Features.** Streaks, the bedtime nudge, the Mon-Sun weekday picker and the
  share card exist only on the stale `feat/community-and-habit-suite` branch.
  The shipped repeat option is a single "Repeat every day" toggle.
- **Screenshot size.** The docs say 1290x2796; the capture script produces
  6.5" at 1284x2778 (`scripts/app-store-screenshots.sh`).
- **Dev-post claims.** The r/iOSProgramming draft claims a `.denied` banner
  (the app uses an Open Settings button), "48/48 tests green", and JSON
  journaling for streaks. None of that holds.
- **Deadlines.** Every day-by-day calendar (June 2026) has passed.
