# Gumroad Listing — SwiftUI AlarmKit Starter Kit

> Paste-ready. Everything below is verified against the shipped kit as of 2026-09-06.
> Pricing: **$39 Personal** (1 app) · **$99 Commercial** (unlimited apps / team).
> Add discount code `LAUNCH25` (25% off, expires in 10 days) for urgency.
> Upload: `dist/AlarmKitStarterKit.zip` (build it with `scripts/package-kit.sh`).

---

## Product name

```
AlarmKit SwiftUI Starter Kit — ship an iOS 26 alarm app this weekend
```

## Summary / tagline

```
The working AlarmKit integration and premium UI Apple's docs forgot to give you.
```

## Description

AlarmKit (iOS 26) finally lets your app schedule alarms that ring through silent
mode and Focus, exactly like the system Clock app. The catch: the documentation
is thin, the authorization flow has several ways to get it subtly wrong, and
getting a production-quality alarm app standing takes a frustrating weekend of
trial and error.

This kit hands you that weekend back.

**What you get — ~2,300 lines of app source, ~840 lines of tests, builds clean from a fresh clone:**

- ✅ An `actor`-isolated **AlarmKit wrapper** — authorization caching, in-flight
  request de-duplication, deterministic alarm IDs (no duplicate alarms on
  reschedule), atomic cancel-then-schedule replace, and graceful recovery when
  the user revokes permission in Settings.
- ✅ A complete **premium UI layer** — nebula/aurora gradients, animated
  starfield, glassmorphism cards, an animated 24-hour sleep-clock face.
- ✅ A **three-screen onboarding flow** with the AlarmKit permission request
  handled correctly.
- ✅ List and detail screens, inline search, a JSON-driven content model.
- ✅ **Unit + snapshot tests** — including a testing seam that makes the
  scheduling policy testable without a device.
- ✅ **XcodeGen** project spec — regenerable, no merge-conflict `.xcodeproj`.

**The six gotchas it already solves** (all documented inline in the source):
`notDetermined` is not `denied` · random alarm UUIDs stack duplicate alarms ·
cancel-then-schedule can leave the user with *zero* alarms · a cached
"authorized" goes stale when permission is revoked · concurrent authorization
requests hit the daemon twice · `AlarmKit.Alarm` has no public initializer, so
scheduling is untestable without a seam.

**Requirements:** Xcode 26+, iOS 26+ (AlarmKit's minimum), Swift 5.10, XcodeGen.
Verified on Xcode 26.3.

**Who it's for:** indie iOS devs and studios building alarm, sleep, habit,
reminder, or routine apps who want to ship the interesting part and skip the
framework plumbing.

**License:** Personal = one app you own. Commercial = unlimited apps + team use.
You ship the compiled binary; you never redistribute the source. Full terms in
`LICENSE` inside the kit.

**Bundled profile data is generic sample content** — no real person's name or
likeness ships with the kit. Bring your own content.

> 30-day refund, no questions asked. If it doesn't build clean from a fresh
> clone on the stated toolchain, I'll fix it or refund you.

### What buyers say

> _[Add the first buyer's one-line quote here — ask every early buyer.]_

---

## Free lead magnet (post publicly, link the kit at the end)

Publish **`AlarmService.swift`** as a public gist plus a write-up:

**"I integrated AlarmKit in SwiftUI (iOS 26). Here are the 6 gotchas Apple's docs skip."**

Each of the six gotchas in the list above is a real bug with a real fix in that
one file — the post writes itself, and it proves the code is good. The kit is
"everything else, assembled, themed, and tested."

Post to: r/iOSProgramming, r/SwiftUI, X (#iOSDev #SwiftUI), Indie Hackers,
iOS Dev Weekly (submit link). Lead with the value, mention the kit at the end.
