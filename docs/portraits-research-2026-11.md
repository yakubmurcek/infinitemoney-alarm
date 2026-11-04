# CEO portraits: precedent and risk (2026-11-04)

Question: do other apps show these real CEOs as cartoon or 3D portraits under their
real names, and is the Memoji-like 3D look a problem for App Review?

## Style

The look Jakub picked on 2026-09-22 is Apple Memoji-like: smooth glossy 3D, oversized
head, big eyes, soft skin, head and shoulders, transparent background. The Tim Cook and
Bob Iger portraits from September are the reference
(`~/Pictures/1f61c62c-…png`, `~/Pictures/257a724e-…png`).

- No documented App Review rejection for Memoji-style art. Moji Edit (id1119003636,
  24.8K ratings, live since 2016) ships the same glossy 3D heads without the name.
- What Apple protects: the words Memoji / Animoji / Genmoji (trademarks) and its real
  emoji assets (5.2.5, 4.5.6). A drawing style itself is not protectable.
- Rules for us: never write "Memoji" in the app, metadata or screenshots (the generation prompt is private and may use it); keep
  shoulders and clothing (not a floating sticker head); no Messages-style sticker grid.
- There is no API to make a Memoji of someone else (AvatarKit is private).

## Apps that show these CEOs

| App | People | Art | Real name | Ratings |
|---|---|---|---|---|
| Musk2Mars (iOS, id6744875265) | Musk | 2D caricature | yes | 0 |
| HFO 2: Elon Vs The President (iOS, id6747049934) | Musk, Trump | painted cartoon heads | yes | 0 |
| What Billionaires Can Buy (iOS, id6754577410) | Musk, Trump, MrBeast stand-ins | 3D Pixar-style | near-names + "fictional" line | 0 |
| How rich are the richest? (iOS, id1586855133) | Musk, Bezos, Gates, Zuckerberg | photos | yes | 52 |
| Hello History (iOS, id1659654111) | Jobs, Musk among historical figures | AI-painted | yes | 938 |
| Elon Game (Google Play only) | Musk | 2D caricatures | yes | 100K+ downloads |
| Spend Elon Musk' Money (Google Play) | Musk | photo | yes | 500K+ downloads |

- Nobody on iOS shows Bezos, Zuckerberg, Gates, Pichai, Nadella, Branson, Schultz,
  Wintour or Iger as a cartoon with their name.
- The big likeness apps (INCREDIMOJI 7.7K, Celebrity Voice Changer 32.7K, Trump's
  Empire 5.2K ratings) pass by naming nobody and adding a parody / no-affiliation line.
- The same publisher drops the name on iOS and keeps it on Play (Spend Billionaire
  Money, Idle Rocket Tycoon), which suggests iOS review is stricter.
- A 2020 movie app passed once, then had an update rejected for "celebrity images
  without the necessary authorization". The fix was taking them out of the screenshots
  (developer.apple.com/forums/thread/132576).

## What this means

- A rejected update does not touch the live 1.0. The worst case is removing the
  images and resubmitting.
- Our 1.0 review notes say "no photos or likenesses". The update that adds portraits
  has to say otherwise, and Content Rights flips to "yes".
- Keep the faces out of the store screenshots, keep the not-affiliated line, and ship
  portraits in an update of their own so a rejection is a one-step rollback.
