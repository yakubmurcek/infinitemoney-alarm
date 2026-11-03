# Growth findings: what the evidence says

Evidence-ranked. Each finding: claim, how strong the evidence is, source and date, what it means for Sleep Like CEO.
Updated by the `growth` agent (`.claude/agents/growth.md`); date every change.

Baseline (App Store Connect, first month to 2026-11-03): 68 impressions, 12 product page views, 1 download, 0 ratings.
Category: Lifestyle. US ranks: #1 "sleep like ceo", #93 "early riser", outside the top 200 for 11 other keywords.

## Apple's own levers (primary sources, read 2026-11-03)

1. **Search is the main door.** Apple: "almost 65%" of downloads follow a search (2022 worldwide data, on its ad-sales
   page, so old and self-interested). Ranking inputs Apple names: text in title, subtitle, keyword field and
   category, plus "downloads, ratings and reviews". Promotional text does not affect ranking.
   [developer.apple.com/app-store/search](https://developer.apple.com/app-store/search/), [ads.apple.com/app-store](https://ads.apple.com/app-store).
   *For us:* the 1.0.1 title, subtitle and keywords are the biggest free lever.
2. **Apple added more search ad slots in March 2026** ([MacRumors 2025-12-18](https://www.macrumors.com/2025/12/18/app-store-search-results-more-ads-2026/)).
   Organic results sit lower than before.
3. **Apple Ads Basic: pay per install, no stated minimum, $100 credit for new accounts.**
   [ads.apple.com/app-store/basic](https://ads.apple.com/app-store/basic). AppTweak's 2025 US medians for search
   results (third-party): Lifestyle $1.18 per tap, **$2.62 per install**; Health & Fitness $3.77; Productivity $3.58
   ([AppTweak](https://www.apptweak.com/en/aso-blog/apple-ads-benchmarks)).
   *For us:* the $100 credit buys roughly 40 installs from people who searched for something close. That's the
   cheapest real test of whether strangers download, and downloads feed the ranking.
4. **Featuring nomination is free**, in App Store Connect, at least 2 weeks before the version ships. Criteria
   include uniqueness and design. [developer.apple.com/app-store/getting-featured](https://developer.apple.com/app-store/getting-featured/).
   *For us:* nominate 1.0.1 (redesign + Tim Cook) the day it's submitted.
5. **In-App Events** show in search and editorial, up to 31 days each, but not for "general promotions".
   [developer.apple.com/app-store/in-app-events](https://developer.apple.com/app-store/in-app-events/).
   *For us:* needs a real moment, e.g. a New Year 5am challenge.
6. **Custom product pages can now target keywords** (2025-10-29), but only keywords already in the approved
   version: they route existing keywords, they add none. [Apple news](https://developer.apple.com/news/?id=gf6mgrs6).
7. **A/B tests of the product page need traffic we don't have** (Apple waits for 90% confidence). Skip until
   there are hundreds of page views a month.
8. **Ratings prompt: at most 3 times a year per person.** Add it after a successful alarm set; it matters once
   there are users.

## Money (company research, vendor data, survivor-biased)

9. **Traffic before monetization.** RevenueCat 2026 (2025 data, ~115k apps): median download-to-paid by day 35 is
   2.0% (hard paywall 10.7%, freemium 2.1%, partly selection); median new app makes ~$72/month a year after launch;
   17.3% reach $1k/month within 2 years. Adapty 2026: the top 10% of apps take 95% of subscription revenue.
   ([RevenueCat](https://www.revenuecat.com/state-of-subscription-apps), [Adapty](https://adapty.io/state-of-in-app-subscriptions-report/)).
   *For us:* at 1 download a month even a hard paywall makes ~0.1 payers. Get to hundreds of downloads first.
10. **No credible public data on organic TikTok/UGC app installs.** TikTok's own case studies are paid Spark Ads,
    relative numbers, mostly years old. The creator/UGC question is answered by the corpus, not by reports.

## Tools (vendor pages, read 2026-11-03)

11. **Sensor Tower is market intelligence for big companies**: custom pricing only, no self-serve plan. It bought
    data.ai (2024) and AppMagic (2026-05-12, as its small-business tier).
12. **Free "which apps make money" estimates exist:** AppTweak Market Intelligence Starter (free: downloads and
    revenue estimates for any app), App Sprint's free web revenue checker. Enough for niche spotting at our stage.
13. **Keyword popularity is Apple's own number, and it's free through Apple's API.** Astro ($9/mo) says its
    popularity "comes directly from Apple Ads". Apple's new **Apple Ads Platform API 1.0** (Aug 2026) has
    `POST /v1/insights/apps/search-term-popularity/query`: search popularity 1-100 per term, per country and genre
    (incl. LIFESTYLE), and `POST /v1/suggestions/keywords/query`: suggested keywords with popularity for our app.
    Access: an Apple Ads account, an API user invited by its admin, an OAuth key. No spend requirement in the docs
    (untested). [docs](https://developer.apple.com/documentation/apple-ads-platform-api/query-app-search-term-popularity-data).
    *For us:* we can build our own "Astro" once he has an Apple Ads account, which the $100-credit test needs anyway.
    Difficulty = how strong the top 10 are (rating counts from the iTunes Search API), which we already compute.
14. **Astro vs building our own (audit 2026-11-03): don't pay yet.** Every tool's popularity is Apple's number;
    nobody has better data for long-tail terms (Apple shows 5 for anything small). Astro's only hard-to-copy asset is
    a shared keyword-suggestion database, which its own docs say is sparse for niche new apps. Difficulty scores
    (Astro "proprietary", App Sprint unstated) have never been independently tested. No independent accuracy review
    of Astro or App Sprint exists; r/iOSAppsMarketing praise is reposted promotion. Apple's popularity data broke
    from 2025-09-29 (-77% of US terms above 5) and has been recovering since ~2026-10-23
    ([aso.dev](https://aso.dev/blog/apple-ads-popularity-recovery/)).
    - Per-term lookup: `POST /v1/suggestions/phrases/query` (queryType SEARCH), no app id. The
      `search-term-popularity` endpoint only lists each genre's top ~500 terms (popularity 46+).
    - Free now: **RespectASO** (open-source Mac app on his own Apple Ads account).
    - Decide after one test call with ~20 sleep/alarm terms: real values below 35 -> one-day script; only 5s -> use
      App Store autocomplete as the signal. If paying: Astro over App Sprint (Astro names its source).
    - Changes the call: running Apple Ads with RevenueCat (App Sprint's per-keyword ROAS), or traction needing daily
      multi-country rank history without upkeep (Astro).
15. **Free download/revenue estimates are untested for small apps.** Test set: `docs/growth/data/estimate-ground-truth.jsonl`
    (10 apps whose devs posted real numbers, plus ours). Run AppTweak free, App Sprint free and Appfigures free
    against it before trusting any of them.

## Channels (corpus analysis)

Pending: first pass of the Reddit + Hacker News + X corpus (see `tools/growth/corpus.py`, schema in `tools/growth/schema.md`).
