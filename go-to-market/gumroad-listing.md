# Gumroad Listing — SwiftUI AlarmKit Starter Kit

> Paste this into the Gumroad product description. Replace [bracketed] bits.
> Pricing: **$39 Personal** (1 app) · **$99 Commercial** (unlimited apps / team).
> Add a launch discount code `LAUNCH25` (25% off, expires in 10 days) for urgency.

---

## Title
**AlarmKit SwiftUI Starter Kit — ship an iOS 26 alarm app this weekend**

## Tagline
The working AlarmKit integration + premium UI Apple's docs forgot to give you.

## Description

AlarmKit (iOS 26) finally lets your app schedule alarms that ring through silent mode and Focus — exactly like the system Clock app. The catch: Apple's documentation is thin, the authorization flow is fiddly, and getting a *production-quality* alarm app standing takes a frustrating weekend of trial and error.

This kit hands you that weekend back.

**What you get (production-tested Swift, ~2,000 lines):**
- ✅ A clean, `actor`-isolated **AlarmKit wrapper** — authorization caching, in-flight request de-duplication, deterministic alarm IDs (no duplicate alarms on reschedule), and graceful "permission revoked in Settings" recovery.
- ✅ A complete **premium UI layer** — nebula/aurora gradients, glassmorphism cards, an animated 24-hour sleep-clock face, and tasteful motion.
- ✅ A **3-screen onboarding flow** with the AlarmKit permission request handled correctly.
- ✅ List + detail screens, inline search, JSON-driven content model.
- ✅ **Snapshot + unit tests** so you can refactor with confidence.
- ✅ **XcodeGen** project spec — clean, regenerable, no merge-conflict `.xcodeproj`.

**Requirements:** Xcode 26+, iOS 26+ (AlarmKit's minimum). Swift 5.10.

**Who it's for:** indie iOS devs and studios building alarm, sleep, habit, reminder, or routine apps who want to ship the *interesting* part and skip the framework plumbing.

**License:** Personal = use in one app you own. Commercial = unlimited apps + team use. You ship the binary; you don't resell the source. (Full terms in LICENSE.)

**Bundled sample data uses generic/sample profiles** — bring your own content; no third-party likeness shipped.

> 30-day no-questions refund. If it doesn't build clean from a fresh clone, I'll fix it or refund you.

### What buyers say
> _[Add the first buyer's one-line quote here — ask every early buyer.]_

---

## Free lead magnet (post publicly, link the kit at the end)
Give away **`AlarmService.swift`** as a public gist + a short write-up:
**"How I integrated AlarmKit in SwiftUI (iOS 26) — 5 gotchas Apple's docs skip."**
The gist proves the code is real and good; the kit is "everything else, assembled and tested."
