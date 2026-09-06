# Launch Posts — copy/paste, lead with value

Golden rule: in dev communities, **give first, sell last**. Each post links the free
`AlarmService.swift` gist + write-up; the paid kit is a single line at the end.

---

## 1. X / Twitter thread (Day 5)
**Hook (tweet 1):**
> AlarmKit (iOS 26) lets your app schedule alarms that ring through silent mode + Focus — like the system Clock app. Apple's docs barely cover it. I built a full alarm app with it. The 5 gotchas that cost me a weekend 🧵 (free code at the end)

**2:** Authorization isn't one-and-done. Cache the result and de-dupe concurrent requests, or you'll spam the system prompt. [code snippet]
**3:** Rescheduling the *same* alarm stacks duplicates unless you derive a deterministic ID. I hash the entity id → UUID. [snippet]
**4:** Users revoke permission in Settings *after* granting it. Your cached "authorized" goes stale — re-verify on schedule failure. [snippet]
**5:** `.relative` schedules + presentation/metadata wiring — the part with no clear example anywhere. [snippet]
**6 (CTA):** Free `AlarmService.swift` gist 👉 [link]. If you'd rather skip the whole weekend, I packaged the full app — UI, onboarding, tests — as a starter kit: [Gumroad link]

Hashtags: #iOSDev #SwiftUI #iOS26

---

## 2. Show HN (Day 8–10, Tue–Thu ~8am ET)
**Title:** Show HN: I built an iOS 26 alarm app with AlarmKit — write-up + starter kit
**Body:**
> AlarmKit shipped in iOS 26 but the docs are sparse, so I wrote up the integration gotchas (auth caching, dedup, permission-revocation recovery) with code. The free wrapper is in the post; I also packaged the full SwiftUI app (premium UI, onboarding, tests) as a paid starter kit for anyone building alarm/sleep/habit apps. Happy to answer AlarmKit questions.
> Write-up: [link] · Code: [gist]

(Answer every comment. HN rewards genuine technical engagement.)

---

## 3. r/SwiftUI (Day 5) and r/iOSProgramming (Day 8)
**Title:** A clean AlarmKit (iOS 26) wrapper + a full demo app — free code inside
**Body:**
> Spent a weekend wrestling AlarmKit into shape. Sharing the wrapper (auth caching, deterministic alarm IDs to avoid duplicates, stale-permission recovery) for free: [gist]. Built it inside a small "wake up on a routine" app — demo GIF below. If it's useful I packaged the whole thing (UI + onboarding + tests) as a starter kit, link in comments (mods permitting).

(Post the demo GIF. Put the commercial link in a comment, not the body — respects subreddit norms.)

---

## 4. Newsletter submissions (Day 6)
- **iOS Dev Weekly** — submit the write-up via iosdevweekly.com/submit. One line: "AlarmKit integration gotchas (iOS 26) with free code + a starter kit."
- **Swift Weekly Brief / Awesome iOS** — same.
- **Indie Hackers / r/SideProject** — angle: "I turned my finished app into a starter kit instead of fighting App Store discovery — selling the code to other devs. Here's the experiment + day-by-day numbers." (Build-in-public posts pull their own traffic.)

---

## 5. Day-22 closing push (flash urgency)
> Closing the launch price this week. The AlarmKit SwiftUI kit goes from $39 → regular price Friday. [N] devs have it so far. [link]
