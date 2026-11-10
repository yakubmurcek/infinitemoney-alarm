# Why the App Store page looks dull, and the fix (2026-11-10)

Source: live listing https://apps.apple.com/app/id6817108927, iTunes lookup API and App Store
Connect API, pulled 2026-11-10. Compared with the first screenshot of Alarmy (251K ratings),
Erly (16K) and Sleep Cycle (32K), same day. Image: `docs/img/store-compare-2026-11.jpg`
(ours on the left).

## What is live

- Version 1.0 is the only version (READY_FOR_SALE). 0 ratings.
- Screenshots are the raw 1.0 captures, no captions: onboarding, list, Bob Iger, Jeff Bezos.
- Subtitle is set: "Wake up on a CEO's schedule".
- Icon: a thin clock ring and a glowing dot on a dark purple starfield.

## Why it looks dull and "AI"

1. **Screenshot 1 says nothing.** It is the onboarding screen: an empty dial, "Good evening",
   a Continue button. In search people see screenshots 1 to 3 at about 230 px wide, so they see
   three nearly identical dark purple rectangles and no promise.
2. **No headline on any frame.** Every competitor leads with 3 to 5 huge, heavy words that read
   at thumbnail size ("You'll wake up. Always.", "Wake up early, every day").
3. **Stock AI look.** Dark purple nebula, stars, a glowing orb and thin light type on every
   screen and the icon. This is the default look of generated sleep apps, so it reads as cheap.
   Competitors use one bold brand color, white or bright space and heavy type.
4. **Icon vanishes when small.** At 60 px the thin ring disappears and it reads as a dark square
   with a dot. Good icons are one thick shape with high contrast.
5. **The hook is invisible.** The app is about famous people's mornings, but nothing in the
   thumbnails shows that.
6. **The fixes exist but never shipped.** Captioned frames (PR #19), new icon and redesign
   (#23), portraits (#28), bug fixes (#29, #30) are all unmerged. Even the #19 frames are pale
   beige with thin italic type and would still look weak in search.

## The fix, in order

1. **Pick the new look for frame 1.** Mock 2 directions of screenshot 1 at real search size:
   a big heavy headline ("Wake up like a CEO." style), one warm dawn color instead of the purple
   night, the phone large and cropped. He picks one.
2. **Redo all frames in that look.** Order: promise (the list of wake times), one person's
   screen, "rings through silent mode", "no ads, no account". Onboarding is dropped.
   Different background tint per frame so the three in search don't blur together.
3. **Bolder icon.** One thick sunrise or clock shape, high contrast, tested at 60 px next to
   Alarmy and Erly.
4. **Ship with 1.0.1.** iOS screenshots and the icon only change with a new version, so this
   goes in with the redesign build: merge #23, #24, #29, #30, then build, then upload.
5. **Later: app preview video** (15 to 30 s, autoplays in search). `docs/` already has an App
   Review recording to start from.

## Rules the new frames keep

- No names in headlines, no prices (Guideline 2.3.7), claims only from `marketing-assets.md`.
- No faces in store screenshots until Content Rights is switched to third-party content (#28).
- Serif only for titles, short plain sentences, no em-dash.
- Judge every frame at 230 px wide next to competitors, not at full size.

## Picked direction (2026-11-10)

Jakub picked the sunrise poster in the app's own look, after rejecting a purple
gradient (too "2024 AI") and three off-brand styles (paper, departures board, flat
poster): "doesn't fit the design of our app". Kept the tilted split phone and the dial
arc. Result: `docs/img/store-frames-sunrise-glass-2026-11.jpg`, built by
`scripts/app-store-frames.sh` from `scripts/store-frames/sunrise.html`. The first icon mock
(`docs/img/icon-sunrise-2026-11.jpg`) read as "2024 AI". The final icon is the polished
version 6 in PR #33 (crisp sun, thin rings, ticks, rim light), approved on the iPhone 2026-11-10.

Copy targets the routine and discipline crowd (launch-plan.md audience table); the
strongest hook is the bedtime cost ("Early starts at night", up at 04:15 = in bed 22:00).

Final 2026-11-10: 3 Liquid Glass cards (alarm 04:15, sleep 6h 15m, privacy panel) and
one-line captions. More glass and text was "too much". The icon stays flat, because iOS 26
adds Liquid Glass to every icon by itself. The icon is in the app via PR #33 (stacked on #30).

Release steps for 1.0.1:
1. Merge #23, #24, #28, #29, #30, #33, #32.
2. Re-capture the raw screenshots from the new build (`app-store-screenshots.sh`). The
   portraits in #28 put faces on the list, so either capture with portraits hidden or
   switch Content Rights first (#28 README). No faces in store frames until then.
3. Run `scripts/app-store-frames.sh` and upload frames 1 to 5 with the 1.0.1 build.
