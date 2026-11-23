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
   *For us:* at the benchmark $2.62 the credit would buy ~40 installs, but indie reports that state both spend and
   installs paid a median $5 (n=21), and 8 more spent without saying how many installs they got (likely fewer).
   Expect **20 installs or fewer** from the $100. Still the cheapest real test of whether strangers who search download.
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
    relative numbers, mostly years old. The corpus has little on creators/UGC either (#23).

## Tools (vendor pages, read 2026-11-03)

11. **Sensor Tower is market intelligence for big companies**: custom pricing only, no self-serve plan. It bought
    data.ai (2024) and AppMagic (2026-05-12, as its small-business tier).
12. **Free "which apps make money" estimates exist:** AppTweak Market Intelligence Starter (free: downloads and
    revenue estimates for any app), App Sprint's free web revenue checker. Enough for niche spotting at our stage.
13. **Keyword popularity is Apple's own number, and it's free through Apple's API.** Astro ($9/mo, billed yearly only: $108/yr) says its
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

## Channels (corpus analysis, 2026-11-03, reviewed)

Data: 215k Reddit posts (11 app and indie subs, 2025-09 to 2026-11, via Arctic Shift) + 1.7k Hacker News stories;
1,680 posts that report a channel and a result number were read by Claude Sonnet into the schema. Kept: 622
first-hand reports about iOS or cross-platform apps that name a channel; 57 promotional posts and 12 same-day
crossposts left out. Table: `data/channels-2026-11-03.md` (`aggregate.py --ios-only`), records: `data/extracted.jsonl`.

How far to trust it (independent spot-check of 20 random records against the source posts, 2026-11-03):
flags and numbers are copied right (0 of 48 numbers wrong), but **~12% of numbers are credited to the wrong channel**
(an app's total downloads copied into every channel the post mentions), and 2 of 35 channel labels were wrong.
**Survivor bias:** wins get posted more than flops. **Source bias:** the corpus is Reddit, so Reddit as a channel is
over-represented. Use the table to compare channels and to find detailed first-hand posts, not as forecasts.

| channel | reports | worked / failed | median downloads (n stating) | median spend | cost per install (n stating both) |
|---|---|---|---|---|---|
| ASO (keywords, screenshots) | 232 | 85 / 51 | 147 (107) | $0 | - |
| Reddit posts | 164 | 80 / 13 | 900 (64) | $0 | - |
| TikTok organic | 93 | 43 / 21 | 814 (16) | $0 | - |
| Apple Ads | 91 | 17 / 48 | 13 (32) | $100 | $5 (21); 8 more spent without stating installs |
| Instagram Reels | 39 | 12 / 12 | 82 (8) | $0 | - |
| Meta ads | 29 | 3 / 20 | 2 (7) | $300 | $2.50 (3) |
| TikTok ads | 18 | 0 / 15 | 200 (3) | $240 | $2.50 (3) |
| X / Twitter | 18 | 2 / 7 | - | $0 | - |
| App Store featuring | 11 | 6 / 1 | 538 (5) | $0 | - |
| Product Hunt | 11 | 2 / 8 | - | $0 | - |

16. **Organic TikTok slideshows: promising, thinly measured.** 43 of 93 reports say it worked, but only 16 state a
    download number (Reddit: 64, ASO: 107). The detailed wins share a method: many posts a day, hook-first slides,
    listicle or myth-bust format, app only on the last slide or as item #3-4
    ([post](https://www.reddit.com/r/AppBusiness/comments/1usio9p/)). Caveats: one cited win changed pricing at the
    same time and got 87% of revenue from App Store search ([post](https://www.reddit.com/r/AppBusiness/comments/1vw950q/));
    the biggest multi-account wins use VPN location spoofing, bought numbers and copied posts
    ([post](https://www.reddit.com/r/AppBusiness/comments/1vbyf5r/)), which risks TikTok bans. Reels: 12 worked / 12 failed.
    *For us:* "What time 10 billionaires wake up" is a native listicle for this app. Worth a real test on **one honest
    account**, as a series (launch record rule 3), measured with a `ct=tiktok-<n>` campaign link.
17. **Reddit posts: the best-measured free channel, for feedback and a first spike** (164 reports, 80 worked, 64 state
    downloads, median 900, inflated by source bias). Failures are "AI slop / cash grab" pile-ons on self-promotion
    ([post](https://www.reddit.com/r/AppBusiness/comments/1tqwlvx/)). *For us:* one honest finding-first post where
    the rules allow it (r/iosapps), per the launch record.
18. **Apple Ads: more reports failed than worked (48 vs 17).** Median $5 per install where both numbers are stated
    (n=21), optimistic because 8 more spent without stating installs. The wins are apps already ranking for their
    terms that bid on a few exact keywords ([post](https://www.reddit.com/r/AppBusiness/comments/1uepqwe/), Apple Ads
    ~5% of its growth); that's not a cold start like ours. *For us:* spend only the free $100 credit, on exact keywords,
    as a test; it also unlocks Apple's keyword popularity API. No own money until the product page converts.
    *Status 2026-11-04:* account created (Advanced, org 25242490, Euro, Europe/Prague). Card and a second Apple ID as
    API user still to add (task 1172); no campaign yet.
19. **Paid TikTok and Meta ads: anecdotes, mostly judged on revenue.** TikTok ads 0 worked / 15 failed, Meta 3 / 20, but
    under 10 reports state numbers, and many "failed" mean "cheap installs, no purchases" (stated install costs
    $1-6). For a free app whose goal is downloads that's not settled. *For us:* not before the free tests; if ever, a
    capped test measured in installs.
20. **ASO is what everyone does and few can attribute** (232 reports; the median 147 downloads is often the app's
    total, not ASO's). Long-tail keywords you can win beat popular ones held by big apps. *For us:* necessary, not
    sufficient; the 1.0.1 keywords come from Apple's popularity numbers (task 1173).
21. **X and Product Hunt rarely worked for apps** (X 2 / 7, PH 2 / 8), matching his own launch record.
22. **Monetization: no clear rule from the corpus.** Some paywall wins came after thousands of free users, others
    changed pricing with almost none (1vw950q). The benchmarks in #9 stand: traffic first.
23. **UGC creators: no evidence either way** (7 reports, 4 unclear).

## X (his Chrome, read-only, 2026-11-03)

185 posts from 6 searches (Sensor Tower/AppMagic, TikTok slideshows, Apple Ads, "my app" marketing, UGC, vibe-coded
apps; min 30-100 likes, since 2025-09-01). Qualitative: X is where the playbooks are shared, not where numbers can be
counted. Raw posts were not saved (export limit); URLs below.

24. **What "Sensor Tower" means on X: idea validation, not tracking.** The repeated recipe is "sort Sensor Tower by
    revenue, find 2-3 apps doing $50-100k/month, build your version, post UGC". Developers checking their own apps say
    it **underestimates revenue** (one dev: ~$8-9k real vs ~$5k shown, about 40% under, while claiming "30-60%";
    [post](https://x.com/alexcooldev/status/2008076167585362117)); others call it "wildly inaccurate". Since about
    2026-10-20 Sensor Tower **stopped showing free estimates** and shows AppMagic-style ranges unless you pay
    ([post](https://x.com/lukecarry_/status/2112300525681258608), [post](https://x.com/NicoleMeta3/status/2117203626716504373)).
    *For us:* estimates are good for "is this niche worth $50k+/month" (order of magnitude), useless for small apps.
25. **TikTok slideshows at volume are the dominant organic playbook, and it's a numbers game.** Flame (couples app):
    250K downloads, 58M organic views, 15-20 TikTok accounts on 4-5 physical phones posting daily
    ([post](https://x.com/starter_story/status/2116623432377086285)). One team: 69,674 videos in a year, 0.3% of them
    drove 64.6% of 755M views ([post](https://x.com/alexishedley_/status/2115830155113365927)). The flip side: a
    slideshow with 3,400 views and 99 profile visits gave 0 downloads
    ([post](https://x.com/MSiekmoeller/status/2018298345156993155)). "Slide 4" format (app as one item of a listicle)
    is called the highest-ROI format ([post](https://x.com/alexxgrowth/status/1999071912928907471)).
26. **Apple Ads on X: the standard advice is "spend the $100 credit on exact-match keywords".** One dev: $60 in 7 days
    -> 36 installs, 12 trials, 4 paid at $39.99/yr ([post](https://x.com/kedytcom/status/2058523098974969970)); same
    dev saw organic ranks drop after pausing ads (anecdote, [post](https://x.com/kedytcom/status/2059937988180652503)).
    Known trap: campaigns that never spend at the suggested bid ([post](https://x.com/justddev/status/2071253653172715930)).

## TikTok slideshow end slide and caption (2026-11-23)

Sources: corpus (348 Reddit posts name TikTok slideshows or carousels; the ones about the CTA read in full, comments
via Arctic Shift), 3 X searches in his Chrome, slideshow-tool pages. Every point below rests on **under 10 reports:
anecdotes**. Tool-maker posts tagged promo.

27. **Viewers find the app by searching its name, not through the bio link.** Parceladinho: 87% of revenue from App
    Store search by name; the app is "mentioned briefly at the last slide" plus a "what's the app?" comment
    ([post](https://www.reddit.com/r/AppBusiness/comments/1vw950q/)). 300k views: TikTok viewers "search the app name",
    one TikTok drove ~80% of downloads ([post](https://www.reddit.com/r/AppBusiness/comments/1rttezp/)). Bio link:
    third-party guides say a clickable link needs 1,000 followers or a business account
    ([Buffer](https://buffer.com/library/how-to-put-a-link-in-tiktok-bio/)); TikTok's own help page didn't load, so
    unverified. A business account only gets the Commercial Music Library, no trending sounds
    ([Soundstripe](https://www.soundstripe.com/blogs/why-can-i-only-use-commercial-sounds-on-tiktok)). Two devs say App
    Store links in the bio fail even past 1k ([post](https://www.reddit.com/r/AppBusiness/comments/1t6qbld/),
    [post](https://www.reddit.com/r/TikTokMarketing/comments/1siot7h/)).
    **Our name check (iTunes Search API, US, 2026-11-23):** "sleep like ceo" and "sleeplikeceo" give us #1;
    **"sleep like a ceo" (how people say it) is not in the top 47.** The API matches real search only roughly; check
    on a phone.
    *For us:* personal account, no "link in bio". Every end slide, caption and a pinned comment from the real account
    spell the exact name "Sleep Like CEO". Search installs won't show under `ct=tiktok-1`: read results from App
    Store search page views and exact first downloads per post day, plus the "sleep like ceo" rank.
28. **Hard CTA vs soft mention: split.** For a plain end slide: a make-up app, ~1,000 installs at ~1 install per
    2,000 views, "Hard CTA at the last slide is a must"
    ([post](https://x.com/carlmonkft/status/2069392817789473089)); a dev at 100 downloads/day says CTAs cut views but
    convert better ([post](https://www.reddit.com/r/AppBusiness/comments/1wrltky/)). Against: views fell from ~250k
    to under 1k once a last-slide CTA was added ([post](https://www.reddit.com/r/TikTokMarketing/comments/1w2ga2v/));
    "don't write 'download app in bio' on slides, put the app on slide 2-3"
    ([post](https://www.reddit.com/r/AppBusiness/comments/1t6qbld/)); one commenter saw views drop with "link in bio"
    in the caption ([post](https://www.reddit.com/r/AppBusiness/comments/1x4yqnb/)). Promo examples: Larry's skill
    rotates "Search [App] on the App Store" and "I used [App] for this" on slide 6
    ([ClawHub](https://clawhub.ai/OllieWazza/larry)); Kaja ends on a one-line pitch plus App Store badge
    ([post](https://x.com/nolantoken/status/2117627364091838784)). Faked "friend account" comments (Parceladinho,
    Kaizer) are out under our rules.
    *For us:* keep the app last (show 1 is a ranked list, an inserted app breaks it), make it one plain line in the
    show's own words, no "download", no "link in bio".
29. **Caption: no evidence on TikTok search keywords found.** Photo posts take a 90-char title and a 4,000-char
    description via the API; in-app limits disagree across sources. Larry: storytelling captions, max 5 hashtags
    (promo). *For us:* short caption, one question to invite comments, the exact app name, 4 hashtags.
