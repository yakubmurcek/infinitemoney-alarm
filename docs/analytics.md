# Analytics: where the numbers are

Two sources. **Apple** (App Store Connect) counts everyone who sees, views and downloads the listing. **PostHog**
(from 1.1) counts what people do inside the app: each onboarding screen, the paywall, purchases, alarms, returns.
Version 1.0 sends nothing; its "Data Not Collected" label stays true for 1.0 only.

App Store Connect app ID `6817108927`, bundle `com.infinitemoney.sleeplikeceo`, live since 2026-10-07.

## In-app analytics (PostHog, from 1.1)

- **Where:** PostHog EU cloud (`https://eu.i.posthog.com`), project key in the vault as `POSTHOG_API_KEY`. The
  release build reads it at build time (`POSTHOG_API_KEY=$(secrets get POSTHOG_API_KEY)` on the `xcodebuild`
  line, see `scripts/release-testflight.sh`); no key = the SDK is never started and the app sends nothing.
  Debug builds never send unless launched with `-AnalyticsInDebug`.
- **Settings in PostHog** (Project settings, once): "Discard client IP data" on (the privacy policy says so). The
  app itself sets `disableGeoIp`, no surveys, no push-notification capture, person profiles never.
- **What the app sends** (`App/Analytics.swift`): no autocapture, no screen views, no lifecycle events, no session
  replay, no person profiles. Each event carries PostHog's default context (random install id, app version, OS,
  device model, locale, time zone).

| Event | Properties | Fired when |
|---|---|---|
| `app_opened` | `day` (1 = install day) | every launch |
| `returned` | `day` (2 or 7) | opened again on calendar day 2 / day 7, once each |
| `onboarding_step_viewed` | `step` (welcome, goals, current_wake, target_hour, obstacle, plan, paywall, first_alarm), `index` | each onboarding screen |
| `onboarding_answered` | `question`, `answer` | each quiz answer |
| `onboarding_completed` | `unlocked`, `match` | leaving onboarding (bought or closed) |
| `paywall_shown` | `source` (onboarding, set_alarm), `person` | paywall on screen |
| `plan_selected` | `product` | plan tapped |
| `purchase_started` / `purchase_completed` / `purchase_failed` / `purchase_cancelled` | `product`, `trial`, `reason`, `where` | buy button, Apple sheet result, close button |
| `trial_started` | `product` | a purchase that started the free trial |
| `restore_tapped` / `restore_finished` | `source`, `result` | Restore |
| `alarm_permission` | `result`, `where` | the AlarmKit prompt |
| `person_viewed` | `person` | a detail screen opens |
| `alarm_set` / `alarm_removed` | `person`, `repeats`, `where` | alarm scheduled / removed |
| `alarm_rang` | `person`, `minutes_ago` | at the next launch after a ring time passed (AlarmKit doesn't tell the app; inferred from the alarms the app set) |
| `woke_on_time` | `person`, `count` | app opened within an hour after a ring |
| `rating_prompt_shown` | | after the 2nd on-time morning |
| `bedtime_nudge` | `on` | the optional nightly bedtime reminder switched on or off |
| `challenge_created` / `challenge_joined` | `person` | a wake-up challenge started / joined with a code (`docs/wake-challenge.md`) |
| `challenge_tapped` / `challenge_left` | | "I'm up" counted / left the challenge. Never the name, stake or code |

**The funnel to watch:** `onboarding_step_viewed` by `index` (drop per screen) → `paywall_shown` →
`purchase_completed` → `alarm_set` → `woke_on_time` → `returned` day 2 / 7. Trial to paid comes from App Store
Connect (Sales and Trends, subscription events), not PostHog: the app doesn't see renewals while closed.

Keep these four in step whenever an event or SDK changes: this file, `App/PrivacyInfo.xcprivacy`,
`PRIVACY_POLICY.md` (served at https://sleeplikeceo.vercel.app) and the App Privacy answers in App Store Connect
(`docs/app-privacy-labels-1.1.md`).

## App Store numbers (Apple)

## The funnel and where each step comes from

| Step | Number | Source | Who it counts |
|---|---|---|---|
| Seen | impressions (search, browse, charts) | Analytics Reports: App Store Discovery and Engagement | everyone |
| Looked | product page views, by source and campaign link | same report | everyone (campaign only in the Detailed report, small numbers may be cut for privacy) |
| Got it | first-time downloads, redownloads | Analytics Reports: App Downloads; Sales and Trends daily summary (exact units, product types 1, 1F, 1T; needs the vendor number in the collector's config) | everyone |
| Used it | sessions, active devices, deletions, crashes | Analytics Reports: App Sessions, Installation and Deletion, Crashes | only users who share analytics with developers |
| Liked it | ratings and reviews per country | `asc reviews ratings --all`, `asc reviews` | everyone who rated |
| Found by search | rank for each listing keyword (US) | iTunes Search API, top 200 | public, close to (not exactly) the App Store app's order |

"Set an alarm" was not measurable in 1.0; from 1.1 it is the PostHog `alarm_set` event.

## How agents read them

**History and the funnel: the metrics host (`$GROWTH_HOST`, see `.env.example`).** `app-store-metrics` runs daily at 18:30 there (owner's machine setup repo). Apple deletes each Analytics Reports file 35 days after making it and stops
a report request nobody downloads, so this job is what keeps the history. It downloads every new daily file of Apple's App Store engagement, commerce and usage reports, the daily
sales summary, ratings and keyword ranks into `/var/lib/app-store-metrics/` and rebuilds one SQLite file from them.

```bash
ssh "$GROWTH_HOST" app-store-metrics summary --days 28     # funnel per week, page views by source, downloads by campaign, ratings, ranks
ssh "$GROWTH_HOST" 'sqlite3 -header "$(app-store-metrics db)" ".tables"'
ssh "$GROWTH_HOST" 'sqlite3 -header "$(app-store-metrics db)" "SELECT keyword, position FROM ranks WHERE date = (SELECT MAX(date) FROM ranks)"'
```

Tables: one per Apple report (`app_store_discovery_and_engagement_standard`, `..._detailed`, `app_downloads_...`,
`app_sessions_...`; columns are Apple's field names in snake_case, plus `app_id` and `processing_date`), `sales`
(the whole account, filter `apple_identifier = '6817108927'`), `ratings`, `ranks`. A newer Apple file replaces the rows
of the dates it restates, so `counts`, `sessions` and `crashes` add up within one table. Don't add up `unique_counts`
or `unique_devices` across rows, and never add a Standard table to its Detailed twin (same events). In `sales`,
first downloads are `product_type_identifier IN ('1','1F','1T')`; `7*` rows are updates.

**Live, on the Mac: the `asc` CLI** ([rorkai/App-Store-Connect-CLI](https://github.com/rorkai/App-Store-Connect-CLI),
brew `asc`). Agents' profile uses the `claude-analytics` key; `ASC_READ_ONLY=1` is set in the shell, so nothing an agent
runs can change the listing or post a review reply by accident.

```bash
asc status --app 6817108927                       # release and review state
asc reviews --app 6817108927                      # customer reviews; `asc reviews ratings --app 6817108927 --all` per country
asc metadata keywords audit --app 6817108927 --version 1.0   # keyword field quality
asc insights weekly --app 6817108927 --source analytics --week 2026-11-09   # this week against last (last 35 days only)
asc reviews ratings --app <competitor id> --all   # works for any app, e.g. Alarmy 1163786766
```

Changing the listing or answering a review is outward-facing: ask Jakub, then run that one command with
`env -u ASC_READ_ONLY asc ...`.

**Jakub's own view:** App Store Connect > Apps > Sleep Like CEO > Analytics (same numbers, plus peer-group benchmarks).

## Campaign links (downloads by channel)

The launch runbook ([execute-this.md](execute-this.md)) measures each channel with its own App Store campaign link:
`https://apps.apple.com/app/apple-store/id6817108927?pt=128516145&ct=<campaign>&mt=8` (128516145 is the provider
token, from App Store Connect > Apps > Sleep Like CEO > Analytics > Acquisition > Campaigns > Generate a Campaign Link).
Campaign names are listed in the runbook's pre-launch checklist. A link without `pt` counts as a plain web referrer, not
as a campaign, and Apple shows a campaign only once at least 5 Apple Accounts installed through it.

## Reading small numbers

- Apple's first report files arrive 1 to 2 days after a report request; daily files can restate the last few days.
- Under about 10 downloads a week, a percentage is noise. Report counts, not rates.
- Usage numbers (sessions, deletions, crashes) cover only users who opted in to share analytics, not every install,
  so compare them week to week, not to downloads.
- A keyword rank of "-" means not in the top 200 of the iTunes Search results for that word.
