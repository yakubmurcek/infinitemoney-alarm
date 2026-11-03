# Extraction schema

One JSON object per candidate post (`corpus.py candidates` output), one line each, in
`docs/growth/data/extracted.jsonl`. Every field is required; use `null` when the post doesn't say.
Read the post itself, never guess from the title.

```json
{
  "id": "reddit:1x3uagl",            // source:id from the candidate line
  "url": "https://...",
  "date": "2026-10-12",
  "relevant": true,                  // false = not a first-hand account of marketing an app/product
  "first_hand": true,                // the author did it themselves (not "I read that...")
  "promo": false,                    // selling a course, agency, tool, service, or the post is an ad
  "product": "ios_app",              // ios_app | android_app | cross_platform_app | web_saas | other
  "category": "productivity",        // App Store-ish category, lower case, or null
  "business": "subscription",        // subscription | one_time | freemium | ads | free | null
  "experiences": [                   // one per channel the post reports a result for
    {
      "channel": "tiktok_organic",   // see the list below
      "outcome": "worked",           // worked | mixed | failed | unclear
      "spend_usd": 0,                // total money spent on this channel, null if not said
      "downloads": 1200,             // installs/downloads attributed to it, null if not said
      "revenue_usd": null,           // revenue attributed to it, null if not said
      "users": null,                 // signups/users if no downloads figure
      "cost_per_install_usd": null,  // stated or spend/downloads when both given
      "timeframe_days": 30,          // how long the effort ran, null if not said
      "audience_start": "small",     // poster's own following when they started: none | small (<1k) | mid (1k-10k) | large | null
      "evidence": "1.2k installs in the first month from 3 videos that hit 400k views"  // short paraphrase, <= 25 words
    }
  ],
  "headline_metric": "$1,295 MRR", // the post's main number, as written
  "lesson": "short paraphrase of the main takeaway, <= 25 words"
}
```

Channels: `tiktok_organic`, `tiktok_ads`, `instagram_reels`, `youtube_shorts`, `ugc_creators` (paid creators or
UGC accounts), `influencer_paid`, `apple_ads`, `meta_ads`, `google_ads`, `aso` (keywords, title, screenshots),
`app_store_featuring`, `reddit`, `x_twitter`, `linkedin`, `product_hunt`, `hacker_news`, `seo_content` (blog,
landing pages, programmatic SEO), `press`, `newsletter`, `cold_outreach`, `word_of_mouth`, `paywall_pricing`
(a monetization change, not a channel: outcome is about revenue), `localization`, `other`.
