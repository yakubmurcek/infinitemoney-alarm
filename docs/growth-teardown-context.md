# App Dossier: Sleep Like CEO

*Comprehensive technical, UI/UX, and architectural overview prepared directly from the codebase for downstream product and growth analysis.*

---

## 1. Product Identity & The Core Loop

- **Name:** Sleep Like CEO
- **Platform:** Native iOS 26+ (built with SwiftUI, zero third-party UI dependencies).
- **Core Concept:** A minimalist, highly aesthetic utility that lets users schedule their morning alarm to match the real-world wake-up time of prominent CEOs and cultural figures (Tim Cook, Bob Iger, Anna Wintour, Elon Musk, etc.) with a single tap.
- **The Core Loop:**
  1. Open app $\rightarrow$ browse editorial directory of figures.
  2. Tap a person $\rightarrow$ inspect their 24-hour sleep/wake clock arc and routine quote.
  3. Tap *"Set Alarm for [HH:MM]"* $\rightarrow$ iOS AlarmKit creates a system alarm titled *"Wake up like [Person Name]"*.
  4. Next morning: iOS rings at the scheduled time using native system alarm UI.

---

## 2. Visual Aesthetic, Design Language & Vibe

The app is built around a nocturnal, contemplative, and premium aesthetic (implemented in [`App/NightTheme.swift`](file:///Users/yakub/Projects/infinitemoney-alarm/App/NightTheme.swift)):

- **Atmosphere & Depth:**
  - Dynamic multi-stop mesh gradients mimicking deep space (`nebulaVoid`, `nebulaDeep`, `nebulaPlum`, `nebulaMagenta`).
  - Starfield background rendering 120 pseudorandom twinkling stars and ambient particle dust.
  - Multi-layer glassmorphism: translucent cards using `.ultraThinMaterial`, subtle white borders (0.08–0.12 opacity), and continuous 22pt rounded corners.
- **Typography & Tone:**
  - Heavy use of New York-style serif italics for names and headlines (`font(.system(size: 34–40, design: .serif).italic())`), paired with ultra-wide tracking uppercase eyebrows (`tracking(3.8)`).
  - Digital clock displays use ultra-light, monospaced rounded digits with soft ambient glows.
  - Copy tone is quiet, reverent, and aspirational rather than aggressive "hustle culture" (e.g., *"First hour belongs to you"*, *"the ones who built the future"*, *"Ready when you are"*).
- **Tactile Micro-Interactions:**
  - Spring-damped press states (`scaleEffect: 0.985`, spring response 0.30, damping 0.75).
  - Haptic feedback (`.sensoryFeedback(.success)`) on alarm scheduling and onboarding completion.
  - Custom 24-hour radial dials (`SleepClockFace`, `OrbitRing`) that draw an illuminated trigonometric arc from bedtime to wake-up time, terminating in a pulsing star.
  - Person-specific color bands: each figure is assigned an ambient accent palette (e.g. violet, rose, amber, peach) reflected in their card glow, icon badges, and alarm tint.

---

## 3. Screen-by-Screen User Journey & Routing

Root routing is governed by a single boolean in [`App/SleepLikeCEOApp.swift`](file:///Users/yakub/Projects/infinitemoney-alarm/App/SleepLikeCEOApp.swift):
`@AppStorage("sleeplikeceo.onboarding.completed")`.

```
[Launch]
   │
   ├── hasOnboarded == false ──▶ OnboardingView (3-page carousel)
   │                               └── Tap "Begin" or "Skip" ──▶ Requests AlarmKit Permission
   │                                                                    │
   └── hasOnboarded == true  ───────────────────────────────────────────┴──▶ NavigationStack
                                                                               │
                                                                               ├── PeopleListView (Search + Cards)
                                                                               │      │
                                                                               │      ▼ (Tap Card)
                                                                               └── PersonDetailView (Dial + Set Alarm)
```

### Screen 1: Onboarding Carousel (`App/OnboardingView.swift`)
- **Page 1 (Evening):** Orbit ring dial anchored at 21:30 (`"EVENING"`). Headline: *"First hour belongs to you"*.
- **Page 2 (How It Works):** Three step cards:
  1. *"Pick a routine"* — Curated wake times from public interviews.
  2. *"Real wake alarm"* — Uses Apple's new AlarmKit to ring like a native alarm.
  3. *"Wake like they do"* — Carry the same first hour.
- **Page 3 (Dawn / Permission Gate):** Orbit ring dial anchored at 05:30 (`"DAWN"`). Headline: *"Ready when you are"*. Primer text: *"When you continue, iOS will ask once for alarm permission. Manage them in the Clock app any time."*
- **Interaction & Permission Trigger:**
  - Tapping **"Begin"** invokes `AlarmService.shared.requestAuthorization()`, displaying the native iOS system dialog, then transitions to the main list.
  - Tapping **"Skip"** (top right) also triggers `finish(askPermission: true)`, which surfaces the same system permission modal before navigating to the list.
  - If permission is denied, onboarding completes regardless, but setting alarms later triggers an inline error prompt linking to iOS Settings.

### Screen 2: Directory List (`App/PeopleListView.swift`)
- **Header:** Eyebrow `"WAKE LIKE"` above headline `"the ones who built the future"` in large serif italics.
- **Search:** Instant client-side search filtering by person name or company/role.
- **Card Feed:** Vertical scroll of glass cards. Each displays:
  - Ambient moon badge (or sparkle for dynamic offset profiles).
  - Person name and role/company (e.g., *"Tim Cook"*, *"CEO, Apple"*).
  - Large wake time with accent color (`"03:45 WAKE"`).
  - 24-hour horizontal timeline bar illustrating where the wake time falls relative to a full day.

### Screen 3: Detail & Schedule View (`App/PersonDetailView.swift`)
- **Hero:** Person's role and name in serif italics, centered over an animated 24-hour circular dial (`SleepClockFace`). The dial renders a colored arc from their reported sleep time to wake time with a pulsing star marker.
- **Stats Row:** Three columns separated by vertical hairlines:
  - *Sleep:* Reported bedtime (e.g., `21:30`).
  - *Wake:* Wake time (e.g., `03:45`).
  - *Window:* Computed sleep duration (e.g., `6h 15m`).
- **Routine Notes:** An editorial quote block detailing how the figure spends their morning (e.g., reading emails, gym, tennis) followed by the interview source attribution (e.g., *"Time, Bloomberg interviews"*).
- **Scheduling CTA Bar (Floating Bottom Stack):**
  - High-contrast glass button: `"Set Alarm for [HH:MM]"`.
  - Tapping schedules the alarm via AlarmKit. Upon success, triggers haptic feedback and displays a status pill (`"Alarm set for [HH:MM]"`).
  - If the alarm is already set, displays an `"Alarm set"` state with an active `"Remove"` button.
  - If permission was denied, presents an inline button: `"Open Settings"`.
  - A background 5-second timer checks the actual iOS alarm daemon to ensure the UI state stays synchronized if the alarm fires or is modified outside the app.

### Post-Alarm Experience
- **Zero in-app wake flow:** The alarm fires via iOS system lock screen UI. When dismissed, the user is left on their phone's home/lock screen. There is currently no in-app wake check-in, habit tracker, or alarm completion callback.

---

## 4. Data Layer & Content Inventory (`App/people.json`)

The app runs on a bundled, read-only JSON dataset. There is no user-generated content (users cannot add custom routines or edit times).

- **Data Schema (`Person.swift`):**
  ```swift
  struct Person: Identifiable, Hashable, Codable {
      let id: String
      let name: String
      let role: String
      let wakeTime: String       // "HH:mm"
      let sleepTime: String      // "HH:mm"
      let notes: String          // Short routine description
      let source: String?        // Public interview citation
      let dynamicOffsetMinutes: Int? // Used for testing
  }
  ```

- **Bundled Profiles (12 Total Production Figures):**
  1. **Tim Cook** (CEO, Apple) — Wake: `03:45` | Sleep: `21:30` (6h 15m) — *Reads work emails before sunrise, gym.*
  2. **Bob Iger** (CEO, Disney) — Wake: `04:15` | Sleep: `22:00` (6h 15m) — *Workout, music, news, quiet hour.*
  3. **Indra Nooyi** (Former CEO, PepsiCo) — Wake: `04:00` | Sleep: `00:00` (4h 00m) — *Four hours of sleep during CEO years.*
  4. **Howard Schultz** (Former CEO, Starbucks) — Wake: `04:30` | Sleep: `22:00` (6h 30m) — *Walks dogs, brews coffee, 6am workout.*
  5. **Anna Wintour** (Editor-in-chief, Vogue) — Wake: `05:00` | Sleep: `22:15` (6h 45m) — *Tennis at 5:45am, hair-and-makeup.*
  6. **Satya Nadella** (CEO, Microsoft) — Wake: `05:30` | Sleep: `22:00` (7h 30m) — *Treadmill run, reading and reflection.*
  7. **Richard Branson** (Founder, Virgin Group) — Wake: `05:45` | Sleep: `22:45` (7h 00m) — *Tennis or swim, family breakfast.*
  8. **Sundar Pichai** (CEO, Alphabet) — Wake: `06:30` | Sleep: `23:00` (7h 30m) — *Physical newspapers, tea, overnight emails.*
  9. **Bill Gates** (Co-founder, Microsoft) — Wake: `07:00` | Sleep: `00:00` (7h 00m) — *Reads for an hour every night before bed.*
  10. **Jeff Bezos** (Founder, Amazon) — Wake: `07:00` | Sleep: `23:00` (8h 00m) — *Prioritizes 8h sleep; notes explicitly say "doesn't set an alarm."*
  11. **Elon Musk** (CEO, Tesla & SpaceX) — Wake: `07:00` | Sleep: `01:00` (6h 00m) — *Roughly six hours of sleep, back-to-back meetings.*
  12. **Mark Zuckerberg** (CEO, Meta) — Wake: `08:00` | Sleep: `00:00` (8h 00m) — *Checks Facebook/WhatsApp first thing; gray T-shirt.*

- **Debug Entry:**
  - `test_two_minutes`: Sets wake time to `current_time + 2 minutes` for testing. Filtered out in release builds via `#if DEBUG` in [`Person.swift`](file:///Users/yakub/Projects/infinitemoney-alarm/App/Person.swift).

---

## 5. Technical Architecture & System Constraints

- **Local & Private:** No backend, no API keys, no user accounts, no telemetry. Declares zero data collection in `PrivacyInfo.xcprivacy`.
- **Native AlarmKit Framework (`AlarmService.swift`):**
  - Creates genuine system alarms via `AlarmManager.shared.schedule(id:configuration:)`.
  - Alarms cut through the physical mute switch, silent mode, and Focus/Do Not Disturb modes.
  - Alarms appear directly inside the iOS Clock app.
- **Key OS & API Constraints in Code:**
  - **One-Shot Scheduling:** Uses `repeats: .never`. Alarms fire once and expire. The current build does not offer auto-repeating daily or weekday schedules.
  - **Standard System Sounds Only:** AlarmKit does not accept custom audio files or voice recordings. Alarms ring with iOS default alert tones.
  - **No Wake-up Callbacks:** iOS does not notify the app when an alarm rings, snoozes, or is stopped. The app cannot verify whether the user actually woke up.
  - **Lock Screen Dismissal:** Tapping Stop dismisses the alarm at the lock screen level; iOS does not reopen or redirect into the app.
  - **iOS Version Requirement:** Target is `iOS 26.0+`. On iOS 26.1+, Apple deprecated custom stop button styling, so the system draws its standard Stop button.

---

## 6. Current Monetization & Staged Roadmap State

- **Current Production Build (`dev` branch):**
  - **Completely Free ($0.00):** No StoreKit integration, no paywalls, no in-app purchases, no advertisements. All 12 profiles are immediately accessible.
- **Unmerged Feature Branch (`origin/feat/community-and-habit-suite`):**
  - Contains completed but unmerged code for:
    - Daily streak tracking ("DAY N with Tim Cook").
    - 9:16 vertical shareable wake cards (`WakeCardView`) for social stories.
    - Local bedtime push reminders (30 minutes prior to target sleep).
    - Repeating weekday schedule pickers.
    - 8 additional personas across broader categories.
- **Notes in Repository Documentation:**
  - Internal launch documents explored a potential $2.99 one-time unlock for extra personas (athletes, writers, scientists) and a tip jar, while noting that subscriptions would be high-churn without ongoing content updates.
