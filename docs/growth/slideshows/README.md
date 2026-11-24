# Slideshow series: TikTok, YouTube Shorts, Instagram Reels

Three slideshows, same slides on all three platforms (Jakub, 2026-11-23). TikTok and Instagram take the PNGs as a
photo post or carousel; YouTube Shorts and Reels take the MP4 in each folder. Add a trending sound in the app.
Re-render after editing `slides.json`: `NODE_PATH=<dir with playwright> node tools/slideshows/render.js`.

## Bio links (one per platform, measured in App Store Connect)

| Platform | Bio link |
|---|---|
| TikTok | https://apps.apple.com/app/apple-store/id6817108927?pt=128516145&ct=tiktok-1&mt=8 |
| Instagram | https://apps.apple.com/app/apple-store/id6817108927?pt=128516145&ct=ig-1&mt=8 |
| YouTube | https://apps.apple.com/app/apple-store/id6817108927?pt=128516145&ct=yt-1&mt=8 |

Apple shows a campaign only once 5 Apple Accounts have installed through it.

## Captions

No "link in bio": a new TikTok account's bio link isn't clickable, and viewers search the name anyway (findings #27-29).
Pin this comment from the account on every post: `App on the last slide: Sleep Like CEO, iPhone only. No "a" in the name.`

**1. Wake times** (`1-wake-times/`)
> What time 6 famous CEOs say they wake up, earliest first. Tim Cook at 4, Jensen Huang at 5, Zuckerberg at 8. Which one could you keep for a week? The alarm app on the last slide is Sleep Like CEO (iPhone).
> #ceomorningroutine #morningroutine #wakeup #productivity

**2. Sleep hours** (`2-sleep-hours/`)
> Bezos sleeps 8 hours, Gates 7, Musk about 6, and Musk says sleeping less hurt his work. How many do you really get? The last slide is Sleep Like CEO, an iPhone alarm app that rings at a CEO's wake time.
> #sleep #sleepschedule #billionaire #productivity

**3. First hour** (`3-first-hour/`)
> Tim Cook, Schultz, Dorsey and Branson are all up by 5 and moving before 7: the gym, a dog walk, a 5-mile walk, tennis. Which first hour would you try tomorrow? The alarm app on the last slide is Sleep Like CEO (iPhone).
> #ceomorningroutine #morningroutine #discipline #productivity

## Sources (checked 2026-11-23)

| Person | Claim on the slide | Source |
|---|---|---|
| Tim Cook | before 4, an hour of customer email, then the gym | [TIME 2012 via TIME](https://time.com/3548342/tim-cook-apple/), [CNBC/Axios 2018](https://www.cnbc.com/2018/11/27/tim-cook-reveals-the-morning-routine-that-sets-him-up-for-success.html), [Fortune 2026](https://fortune.com/2026/09/02/apple-gets-new-ceo-john-ternus-tim-cook-shares-4am-morning-ritual-stuck-by-15-years/) |
| Jensen Huang | awake at 5, reads in bed till 6 for his dogs, works 7 days | Stripe Sessions 2024 talk with Patrick Collison, via [Startuppedia](https://startuppedia.in/trending/trending/i-work-from-the-moment-i-wake-up-7-days-a-week-nvidias-huang-4753666), [Fortune 2025](https://fortune.com/2025/07/21/billionaire-nvidia-ceo-jensen-huang-always-working-7-days-a-week-trillion-dollar-company-no-work-life-balance/) |
| Jack Dorsey | 5am, meditation, 5-mile walk to work | [Business Insider 2015 (Product Hunt Q&A)](https://www.businessinsider.in/jack-dorsey-wakes-up-at-5-in-the-morning-every-day-to-meditate/articleshow/50289374.cms), [CNBC 2020](https://www.cnbc.com/2020/08/26/twitter-ceo-jack-dorsey-shares-habits-for-focus-and-work-life-balance.html) |
| Howard Schultz | 4:30, dog walk, French press coffee | [CNBC 2017](https://www.cnbc.com/2017/06/06/8-things-ridiculously-successful-people-do-before-8-am.html) |
| Richard Branson | ~5am, exercise, then breakfast | [Virgin.com](https://www.virgin.com/branson-family/richard-branson-blog/my-usual-daily-routine) |
| Sundar Pichai | 6:30, tea, omelette, print WSJ | [CNBC 2018](https://www.cnbc.com/2018/08/09/the-morning-routine-of-google-ceo-sundar-pichai-might-surprise-you.html) |
| Mark Zuckerberg | ~8am, checks his apps first | [SCMP](https://www.scmp.com/magazines/style/news-trends/article/3048449/what-does-facebook-ceo-mark-zuckerberg-do-every-day) |
| Jeff Bezos | 8 h, up and to bed early, first meeting 10am | [CNBC 2020](https://www.cnbc.com/2020/12/25/why-jeff-bezos-makes-a-pointto-putter-every-day.html) |
| Bill Gates | 7 h, reads an hour before bed | [CNBC 2019](https://www.cnbc.com/2019/12/18/microsoft-co-founder-bill-gates-once-thought-sleeping-a-lot-was-lazy.html) |
| Elon Musk | ~6 h, "brain pain" | [CNBC 2023](https://www.cnbc.com/2023/05/18/elon-musk-sacrificing-sleep-for-productivity-gave-me-brain-pain.html) |

Left out on purpose: Nadella (5:30 vs 7am in different interviews), Gates/Musk/Bezos clock times (no first-hand source).
No Iger or Wintour on any slide: viewers don't know them; famous tech CEOs instead (Jakub, 2026-11-24). The last slide's phone shows the live app's Jeff Bezos screen (`assets/app-detail-bezos.png`, full height, 8h sleep as on show 2); the list screenshot can't be used, its rows show Iger, Wintour and Branson at 5:45 (his blog says about 5). Cook, Huang and Dorsey aren't in the app, so closing headlines only name people who are.

Headlines name people viewers know (Pichai, Zuckerberg, Schultz); slides lead with the role so lesser-known names still read (Jakub, 2026-11-24). Each show has its own look so the series doesn't repeat itself (Jakub, 2026-11-24, `look` in `slides.json`):
show 1 `photo` copies native TikTok photo posts (full-bleed moody Pexels photo, free license, centered white TikTok Sans);
show 2 `sunrise` is the App Store frames' look (sky warms to sunrise, serif headline, glass cards, tilted phone);
show 3 `paper` is a light text post (warm paper, black type, big orange times).
Every last slide shows the app in the same real iPhone: true screen ratio, Dynamic Island, side buttons, iOS status bar with Wi-Fi (Jakub asked for it 2026-11-23, PRs #38-#41; #45 had dropped it by mistake).

Slides and captions make no price claim: 1.1 adds a paywall, so "free" would not stay true (Jakub, 2026-11-23).
