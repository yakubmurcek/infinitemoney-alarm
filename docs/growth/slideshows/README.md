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

## App roster (`App/people.json`, checked 2026-11-28)

Each time is the person's own words, or a reporter's account of an interview with them. Pages were opened and the
quote read (archive.org where the live page is paywalled or gone).

| Person | In the app | Source |
|---|---|---|
| Bob Iger | 04:15, bed 22:30; coffee, then about an hour of exercise | "I do get up at 4:15 every day of the week": [Vogue 2018](https://www.vogue.com/article/bob-iger-disney-ceo-interview-vogue-may-2018-issue). "I have a cup of coffee first ... I work out at the house ... about an hour every morning", "I get a chance to be alone with my thoughts", "I go to bed between 10 and 11 most nights": [In Good Company podcast 2024](https://www.youtube.com/watch?v=s5rHIot8hkk) (about 23:53 and 27:57), retold by [Fortune 2024](https://fortune.com/2024/12/02/bob-iger-disney-wakeup-workout-morning-routine/). The "about 4" in the press is a paraphrase of that podcast; he confirmed "just after 4". |
| Howard Schultz | 04:30; three dogs, workout, French press at 5:45 | "I get up at 4:30 every morning to walk my three dogs and work out. Around 5:45 a.m. I make coffee for myself and my wife, using an 8-cup Bodum French press": [Bloomberg Businessweek 2012](https://www.bloomberg.com/news/articles/2012-04-12/how-to-make-coffee-at-home-howard-schultz) ([archive](http://web.archive.org/web/20121220010330/http://www.businessweek.com:80/articles/2012-04-12/how-to-make-coffee-at-home-howard-schultz)). No "6am workout" anywhere. |
| Anna Wintour | 05:00; papers, walk to the gym, run back | "I get up really early, 4:30, five o'clock, and I read online the papers, all the English papers, and The Times. Then, I have a lovely walk through Washington Square park ... and go to the gym, and then I run back ... Then, I go to the office": [New Yorker Radio Hour 2025](https://www.wnycstudios.org/podcasts/tnyradiohour/articles/9ac3bdece94373de11c33d7a). "Between 4am and 5am", and "I don't play tennis as much as I used to": [Guardian 2019](https://www.theguardian.com/fashion/2019/feb/16/anna-wintour-a-rare-face-to-face-with-the-most-important-woman-in-fashion). The 5:45 tennis was a 2007 column, never her words. |
| Richard Branson | 05:00, bed 23:00; tennis, walk, run or bike, then breakfast and family | "usually around 5am. I get out of bed and do some exercise – play a game of tennis, go for a walk or a run, jump on my bike ... Then I eat breakfast and spend time with my family ... My bedtime is generally about 11pm": [Virgin.com 2017](https://www.virgin.com/branson-family/richard-branson-blog/my-usual-daily-routine) |
| Jeff Bezos | 06:00, bed 21:30; 8 hours, putters, first meeting at 10 | "wake up around 6" (reporter, profile of Lauren Sánchez Bezos): [New York Times 2026](https://web.archive.org/web/20260415012047/https://www.nytimes.com/2026/04/11/business/lauren-sanchez-bezos-jeff-bezos.html). "Bedtime is 9:30 p.m." (reporter, joint interview): [Vogue 2023](https://www.vogue.com/article/lauren-sanchez-december-2023-interview-profile). Habit, his words: "I like to putter in the morning ... I set my first meeting for 10:00 ... I get eight hours of sleep. I prioritize it": [Economic Club of Washington 2018](https://www.economicclub.org/sites/default/files/transcripts/Jeff_Bezos_Edited_Transcript.pdf). He never gave a clock time himself, and "doesn't set an alarm" has no source. The two reported times are 8h 30m apart; the 9:30 includes "a bit of TV". |
| Satya Nadella | 07:00; 15 minutes of stretching, 30 of cardio | Wakes at 7, sleeps eight hours: [ABC News 2015](https://web.archive.org/web/20170130204014/http://abcnews.go.com/Business/video/time-tech-titan-wake-morning-28734381). "I start my day with 15 minutes of stretching and 30 minutes of cardio": [Men's Journal 2021](https://www.magzter.com/stories/Health/Mens-Journal/What-Works-for-Me-Windows-Of-Opportunity). The old 5:30 was Jack Dorsey's jog in a 2015 Business Insider paragraph. |
| Sundar Pichai | 07:00; eggs, toast, tea, the Journal | "usually wakes up between 6:45 and 7:30 a.m.", "tries to get about six and a half to seven hours of sleep", eggs, toast and chai almost every day, "I always read the Journal in the morning": [WSJ. Magazine 2022](https://web.archive.org/web/20220228234140/https://www.wsj.com/articles/google-ceo-sundar-pichais-vision-for-return-to-work-11646055640). "6:30 to 7" in 2016: [Recode clip](https://www.youtube.com/watch?v=y9bkQ_U7dPU). |
| Mark Zuckerberg | 07:00; phone first, then about two hours of martial arts | "I probably wake up like ... 7, 7:30 ... I look at my phone ... then I ... go fight for two hours": [This Past Weekend 2025](https://www.youtube.com/watch?v=zbfOkhrgxH0) (about 2:09), retold by [Fortune 2025](https://fortune.com/well/2025/04/29/mark-zuckerberg-morning-routine-caffeine). Eight hours of sleep: [Forbes 2023](https://web.archive.org/web/20240112081604/https://www.forbes.com/sites/kerryadolan/2023/09/28/eight-hours-of-sleep-and-no-back-to-back-meetings-how-mark-zuckerberg-organizes-his-days/). He never said 8am: in the 2016 Seinfeld Q&A he woke at 6. |
| Elon Musk | 09:00, bed 03:00; about six hours, "fairly nocturnal" | "I go to sleep around ... 3:00 a.m. ... wake up ... usually about 6, 6 and a half hours later, so 9, 9:30", "I tend to be fairly nocturnal": [Full Send Podcast 2022](https://www.youtube.com/watch?v=fXS_gkWAIs0&t=4618s). 1am to 7am was his answer in 2014 (Auto Bild). |
| Bill Gates | 07:00 **not sourced**; seven hours, reads an hour at night | "I read an hour almost every night ... I like to get seven hours of sleep": [Seattle Times 1990](https://archive.seattletimes.com/archive/?date=19900731&slug=1085429). No clock time for waking or bed exists in his own words; in 2025 he said he gets up "20 minutes before my first meeting" ([WSJ video](https://www.youtube.com/watch?v=XS02Ul41UGQ)). Stay or go is Jakub's call (task 1898). |

Bedtimes without a source of their own: Schultz 22:00, Wintour 22:15 and Gates 00:00 (nothing first-hand found); Nadella, Pichai
and Zuckerberg are the wake time minus the hours of sleep they gave. Video quotes were read from captions, not heard.

The slides predate this check: show 1 and its caption say Zuckerberg at 8 (he says 7 to 7:30), and the last
slide's phone (`assets/app-detail-bezos.png`) shows Bezos at 07:00 with 8h of sleep, where the app now says 06:00.

Left off the slides on 2026-11-23: Nadella and the Gates/Musk/Bezos clock times, unsourced at the time (see the App roster table above for what the 2026-11-28 check found).
No Iger or Wintour on any slide: viewers don't know them; famous tech CEOs instead (Jakub, 2026-11-24). The last slide's phone shows the live app's Jeff Bezos screen (`assets/app-detail-bezos.png`, full height, 8h sleep as on show 2); the list screenshot can't be used, its rows show Iger, Wintour and Branson at 5:45 (his blog says about 5). Cook, Huang and Dorsey aren't in the app, so closing headlines only name people who are.

Headlines name people viewers know (Pichai, Zuckerberg, Schultz); slides lead with the role so lesser-known names still read (Jakub, 2026-11-24). Each show has its own look so the series doesn't repeat itself (Jakub, 2026-11-24, `look` in `slides.json`):
show 1 `photo` copies native TikTok photo posts (full-bleed moody Pexels photo, free license, centered white TikTok Sans);
show 2 `sunrise` is the App Store frames' look (sky warms to sunrise, serif headline, glass cards, tilted phone);
show 3 `paper` is a light text post (warm paper, black type, big orange times).
Every last slide shows the app in the same real iPhone: true screen ratio, Dynamic Island, side buttons, iOS status bar with Wi-Fi (Jakub asked for it 2026-11-23, PRs #38-#41; #45 had dropped it by mistake).

Slides and captions make no price claim: 1.1 adds a paywall, so "free" would not stay true (Jakub, 2026-11-23).
