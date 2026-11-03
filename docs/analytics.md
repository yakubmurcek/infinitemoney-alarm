# Analytics: where the numbers are

The app itself sends nothing (no SDK, no network requests, "Data Not Collected" on the privacy label). That is a selling
point in every launch post, so every number below comes from Apple, not from the app. Don't add an analytics SDK
without asking Jakub first: it changes the privacy label and the "no tracking" line.

App Store Connect app ID `6817108927`, bundle `com.infinitemoney.sleeplikeceo`, live since 2026-10-07.

## The funnel and where each step comes from

| Step | Number | Source | Who it counts |
|---|---|---|---|
| Seen | impressions (search, browse, charts) | Analytics Reports: App Store Discovery and Engagement | everyone |
| Looked | product page views, by source and campaign link | same report | everyone (campaign only in the Detailed report, small numbers may be cut for privacy) |
| Got it | first-time downloads, redownloads | Analytics Reports: App Downloads; Sales and Trends daily summary (exact units, product types 1, 1F, 1T; needs the vendor number in the collector's config) | everyone |
| Used it | sessions, active devices, deletions, crashes | Analytics Reports: App Sessions, Installation and Deletion, Crashes | only users who share analytics with developers |
| Liked it | ratings and reviews per country | `asc reviews ratings --all`, `asc reviews` | everyone who rated |
| Found by search | rank for each listing keyword (US) | iTunes Search API, top 200 | public, close to (not exactly) the App Store app's order |

"Set an alarm" is not measurable without code in the app. Sessions are the nearest proxy.

## How agents read them

**History and the funnel: atlas.** `app-store-metrics` runs daily at 18:30 on atlas (linux-setup
`hosts/atlas/files/app-store-metrics.py`). Apple deletes each Analytics Reports file 35 days after making it and stops
a report request nobody downloads, so this job is what keeps the history. It downloads every new daily file of Apple's App Store engagement, commerce and usage reports, the daily
sales summary, ratings and keyword ranks into `/var/lib/app-store-metrics/` and rebuilds one SQLite file from them.

```bash
ssh atlas app-store-metrics summary --days 28     # funnel per week, page views by source, downloads by campaign, ratings, ranks
ssh atlas 'sqlite3 -header "$(app-store-metrics db)" ".tables"'
ssh atlas 'sqlite3 -header "$(app-store-metrics db)" "SELECT keyword, position FROM ranks WHERE date = (SELECT MAX(date) FROM ranks)"'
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
