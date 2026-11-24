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
> What time 6 famous CEOs say they wake up, earliest first. Disney's CEO at 4:15, Zuckerberg at 8. Which one could you keep for a week? The alarm app on the last slide is Sleep Like CEO (iPhone).
> #ceomorningroutine #morningroutine #wakeup #productivity

**2. Sleep hours** (`2-sleep-hours/`)
> Bezos sleeps 8 hours, Gates 7, Musk about 6, and Musk says sleeping less hurt his work. How many do you really get? The last slide is Sleep Like CEO, an iPhone alarm app that rings at a CEO's wake time.
> #sleep #sleepschedule #billionaire #productivity

**3. First hour** (`3-first-hour/`)
> Four CEOs up before 6, and all four start by moving: a workout, a dog walk, tennis. Which first hour would you try tomorrow? The alarm app on the last slide is Sleep Like CEO (iPhone).
> #ceomorningroutine #morningroutine #discipline #productivity

## Sources (checked 2026-11-23)

| Person | Claim on the slide | Source |
|---|---|---|
| Bob Iger | 4:15, workout; ~4 lately | [Bloomberg 2019](https://www.bloomberg.com/news/features/2019-11-07/inside-disney-bob-iger-on-star-wars-pixar-and-more), [Fortune 2024](https://fortune.com/2024/12/02/bob-iger-disney-wakeup-workout-morning-routine/) |
| Howard Schultz | 4:30, dogs, French press, bike ride | [CNBC 2017](https://www.cnbc.com/2017/06/06/8-things-ridiculously-successful-people-do-before-8-am.html) |
| Anna Wintour | "between 4am and 5am", tennis | [CNBC 2019](https://www.cnbc.com/2019/10/08/inside-vogue-editor-in-chief-anna-wintours-daily-routine.html) |
| Richard Branson | ~5am, exercise, then breakfast | [Virgin.com](https://www.virgin.com/branson-family/richard-branson-blog/my-usual-daily-routine) |
| Sundar Pichai | 6:30, tea, omelette, print WSJ | [CNBC 2018](https://www.cnbc.com/2018/08/09/the-morning-routine-of-google-ceo-sundar-pichai-might-surprise-you.html) |
| Mark Zuckerberg | ~8am, checks his apps first | [SCMP](https://www.scmp.com/magazines/style/news-trends/article/3048449/what-does-facebook-ceo-mark-zuckerberg-do-every-day) |
| Jeff Bezos | 8 h, up and to bed early, first meeting 10am | [CNBC 2020](https://www.cnbc.com/2020/12/25/why-jeff-bezos-makes-a-pointto-putter-every-day.html) |
| Bill Gates | 7 h, reads an hour before bed | [CNBC 2019](https://www.cnbc.com/2019/12/18/microsoft-co-founder-bill-gates-once-thought-sleeping-a-lot-was-lazy.html) |
| Elon Musk | ~6 h, "brain pain" | [CNBC 2023](https://www.cnbc.com/2023/05/18/elon-musk-sacrificing-sleep-for-productivity-gave-me-brain-pain.html) |

Left out on purpose: Nadella (5:30 vs 7am in different interviews), Gates/Musk/Bezos clock times (no first-hand source).
Iger and Wintour aren't billionaires, so the "billionaires" slideshow uses only Bezos, Gates and Musk.

Headlines name people viewers know (Wintour, Zuckerberg); slides lead with the role so lesser-known names still read (Jakub, 2026-11-24). Look copies native TikTok photo posts, not the App Store frames (Jakub, 2026-11-24): a full-bleed moody Pexels photo (free license, no credit needed; `assets/photos`, picked per slide in `slides.json`), centered white TikTok Sans, a plain app screenshot on the last slide.

Slides and captions make no price claim: 1.1 adds a paywall, so "free" would not stay true (Jakub, 2026-11-23).
