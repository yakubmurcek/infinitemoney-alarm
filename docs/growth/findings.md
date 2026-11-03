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
   *For us:* at the benchmark $2.62 the $100 credit buys roughly 40 installs; indie reports in the corpus that state
   both spend and installs (n=21) paid a median $5 per install, so expect 20-40. That's the cheapest real test of
   whether strangers download, and downloads feed the ranking.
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
    `POST /v1/suggestions/phrases/query` (queryType SEARCH): popularity for any term we give it;
    `POST /v1/insights/apps/search-term-popularity/query`: only each genre's top ~500 terms per country (popularity
    46+), not a per-term lookup; and `POST /v1/suggestions/keywords/query`: suggested keywords for our app.
    Access: an Apple Ads account, an API user invited by its admin, an OAuth key. No spend requirement in the docs
    (untested). [docs](https://developer.apple.com/documentation/apple-ads-platform-api/query-phrase-suggestions).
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

## Channels (corpus analysis, 2026-11-03)

Data: 216k Reddit posts (17 app and indie subs, 2025-09 to 2026-11, via Arctic Shift) + 1.7k Hacker News stories;
1,680 posts that report a channel and a result number were read by Claude Sonnet into the schema; 655 first-hand
reports about iOS or cross-platform apps kept, 132 promotional posts left out. Table: `data/channels-2026-11-03.md`,
records: `data/extracted.jsonl`. **Survivor bias:** people post wins more than flops, so "worked" counts run high
and medians describe posted outcomes, not typical ones. Compare channels against each other, not against zero.
X is in a separate qualitative section below. **Source bias:** the corpus is Reddit, so Reddit as a channel is
over-represented (r/iosapps posts are partly about posting on r/iosapps); read its rank with that in mind.

| channel | reports | worked / failed | median downloads | median spend | median cost per install |
|---|---|---|---|---|---|
| ASO (keywords, screenshots) | 241 | 87 / 55 | 150 (n=112) | $0 | - |
| Reddit posts | 170 | 85 / 13 | 900 (n=68) | $0 | - |
| TikTok organic | 95 | 43 / 21 | 814 (n=16) | $0 | - |
| Apple Ads | 94 | 17 / 51 | 11 (n=33) | $100 (n=31) | $4.00 (n=27); $5 paired (n=21) |
| Instagram Reels | 40 | 12 / 12 | 82 (n=8) | $0 | - |
| Meta ads | 31 | 3 / 20 | 2 (n=7) | $300 | $1.84 (n=6) |
| X / Twitter | 21 | 2 / 8 | - | $0 | - |
| TikTok ads | 19 | 0 / 15 | 200 (n=3) | $240 | $5.00 (n=5) |
| Product Hunt | 11 | 2 / 8 | - | $0 | - |
| App Store featuring | 11 | 6 / 1 | 538 (n=5) | $0 | - |

16. **Organic short-form slideshows are the most repeatable free channel with real numbers** (TikTok organic 95
    reports, Reels 40). The detailed ones share a method: many posts a day (one did ~10 image carousels/day, best
    220k views, ~$3k revenue in 23 days, [post](https://www.reddit.com/r/AppBusiness/comments/1vw950q/)); hook-first
    slides, myth-bust or listicle format, app shown only on the last slide or as item #3-4 of a list
    ([post](https://www.reddit.com/r/AppBusiness/comments/1usio9p/)); several fresh accounts posting by hand
    ([post](https://www.reddit.com/r/AppBusiness/comments/1vbyf5r/), 100-300 downloads/day). One-off posts fail.
    *For us:* "What time 10 billionaires wake up" is a native listicle carousel; the app is the last slide. Best fit
    of any channel to the product.
17. **Reddit posts help, but mostly for feedback and a first spike** (170 reports, 85 worked, median 900 downloads
    but only 68 state a number). Failures: "AI slop / cash grab" pile-ons on self-promo
    ([post](https://www.reddit.com/r/AppBusiness/comments/1tqwlvx/)). r/iosapps reliably gives testers and reviews.
    *For us:* one honest r/iosapps post, finding-first, plus the launch record's subreddit rules.
18. **Apple Ads: more reports failed than worked (51 vs 17).** In the 21 reports that state both spend and installs,
    the median cost per install is $5 (4,066 dollars bought 1,158 installs in total). The
    wins run it on a few exact keywords that already convert, at $30-40/day
    ([post](https://www.reddit.com/r/AppBusiness/comments/1uepqwe/)), or used only the $100 credit
    ([post](https://www.reddit.com/r/AppBusiness/comments/1rb8ggz/)). *For us:* spend the free $100 credit as a test
    on exact keywords (and to unlock Apple's keyword popularity API); no own money until the page converts.
19. **Paid social for a free app without a paywall: avoid.** TikTok ads 0 worked / 15 failed, Meta ads 3 / 20.
20. **ASO is what everyone does and few can attribute** (241 reports, median 150 downloads, many "unclear").
    Long-tail keywords you can win beat popular ones held by big apps. *For us:* necessary, not sufficient.
21. **X and Product Hunt rarely worked for apps** (X 2 / 8, PH 2 / 8), consistent with his own launch record.
22. **Monetize after traffic:** the paywall wins in the corpus added it after thousands of free users, or priced a
    niche app at $5-7/month with a lifetime option.

## X (his Chrome, read-only, 2026-11-03)

185 posts from 6 searches (Sensor Tower/AppMagic, TikTok slideshows, Apple Ads, "my app" marketing, UGC, vibe-coded
apps; min 30-100 likes, since 2025-09-01). Qualitative: X is where the playbooks are shared, not where numbers can be
counted. Raw posts were not saved (export limit); URLs below.

23. **What "Sensor Tower" means on X: idea validation, not tracking.** The repeated recipe is "sort Sensor Tower by
    revenue, find 2-3 apps doing $50-100k/month, build your version, post UGC". Developers checking their own apps say
    it **underestimates revenue by 30-60%** ($8-9k real vs ~$5k shown,
    [post](https://x.com/alexcooldev/status/2008076167585362117)); others call it "wildly inaccurate". Since about
    2026-10-20 Sensor Tower **stopped showing free estimates** and shows AppMagic-style ranges unless you pay
    ([post](https://x.com/lukecarry_/status/2112300525681258608), [post](https://x.com/NicoleMeta3/status/2117203626716504373)).
    *For us:* estimates are good for "is this niche worth $50k+/month" (order of magnitude), useless for small apps.
24. **TikTok slideshows at volume are the dominant organic playbook, and it's a numbers game.** Flame (couples app):
    250K downloads, 58M organic views, 15-20 TikTok accounts on 4-5 physical phones posting daily
    ([post](https://x.com/starter_story/status/2116623432377086285)). One team: 69,674 videos in a year, 0.3% of them
    drove 64.6% of 755M views ([post](https://x.com/alexishedley_/status/2115830155113365927)). The flip side: a
    slideshow with 3,400 views and 99 profile visits gave 0 downloads
    ([post](https://x.com/MSiekmoeller/status/2018298345156993155)). "Slide 4" format (app as one item of a listicle)
    is called the highest-ROI format ([post](https://x.com/alexxgrowth/status/1999071912928907471)).
25. **Apple Ads on X: the standard advice is "spend the $100 credit on exact-match keywords".** One dev: $60 in 7 days
    -> 36 installs, 12 trials, 4 paid at $39.99/yr ([post](https://x.com/kedytcom/status/2058523098974969970)); same
    dev saw organic ranks drop after pausing ads (anecdote, [post](https://x.com/kedytcom/status/2059937988180652503)).
    Known trap: campaigns that never spend at the suggested bid ([post](https://x.com/justddev/status/2071253653172715930)).
