import Foundation
import PostHog

/// Product analytics (PostHog, EU cloud). Anonymous: a random install id, no
/// name, email, IDFA or location, no session replay, no autocapture.
///
/// The project key comes from the build (`POSTHOG_API_KEY` build setting, read
/// from the vault by the release script). No key means every call is a no-op,
/// so a build without it sends nothing at all.
enum Analytics {
    enum Event: String {
        case appOpened = "app_opened"
        case returned = "returned"
        case onboardingStep = "onboarding_step_viewed"
        case onboardingAnswer = "onboarding_answered"
        case onboardingCompleted = "onboarding_completed"
        case alarmPermission = "alarm_permission"
        case paywallShown = "paywall_shown"
        case planSelected = "plan_selected"
        case purchaseStarted = "purchase_started"
        case purchaseCompleted = "purchase_completed"
        case purchaseFailed = "purchase_failed"
        case purchaseCancelled = "purchase_cancelled"
        case trialStarted = "trial_started"
        case restoreTapped = "restore_tapped"
        case restoreFinished = "restore_finished"
        case personViewed = "person_viewed"
        case alarmSet = "alarm_set"
        case alarmRemoved = "alarm_removed"
        case alarmRang = "alarm_rang"
        case wokeOnTime = "woke_on_time"
        case ratingPromptShown = "rating_prompt_shown"
        case bedtimeNudge = "bedtime_nudge"
        case challengeCreated = "challenge_created"
        case challengeJoined = "challenge_joined"
        case challengeTapped = "challenge_tapped"
        case challengeLeft = "challenge_left"
    }

    static let host = "https://eu.i.posthog.com"

    private(set) static var isEnabled = false

    static var apiKey: String? {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "PostHogAPIKey") as? String else { return nil }
        let trimmed = key.trimmingCharacters(in: .whitespaces)
        return trimmed.hasPrefix("phc_") ? trimmed : nil
    }

    static func start() {
        guard !isEnabled, let key = apiKey else { return }
        #if DEBUG
        // Debug builds never report, so test runs stay out of the numbers.
        if !ProcessInfo.processInfo.arguments.contains("-AnalyticsInDebug") { return }
        #endif
        let config = PostHogConfig(apiKey: key, host: host)
        config.captureApplicationLifecycleEvents = false
        config.captureScreenViews = false
        config.captureElementInteractions = false
        config.sessionReplay = false
        config.personProfiles = .never
        config.preloadFeatureFlags = false
        config.sendFeatureFlagEvent = false
        // No location: PostHog would otherwise look up city and country from
        // the IP even with "discard IP" on, and the privacy policy says none.
        config.disableGeoIp = true
        config.surveys = false
        config.capturePushNotificationSubscriptions = false
        config.capturePushNotificationOpened = false
        PostHogSDK.shared.setup(config)
        isEnabled = true
    }

    static func track(_ event: Event, _ properties: [String: Any] = [:]) {
        guard isEnabled else { return }
        PostHogSDK.shared.capture(event.rawValue, properties: properties)
    }

    // MARK: - Retention

    /// Sends `app_opened` and, once each, `returned` on day 2 and day 7
    /// (counted in calendar days since the first open).
    static func trackOpen(now: Date = Date(), defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        if defaults.object(forKey: DefaultsKey.firstOpen) == nil {
            defaults.set(now, forKey: DefaultsKey.firstOpen)
        }
        let first = defaults.object(forKey: DefaultsKey.firstOpen) as? Date ?? now
        let day = (calendar.dateComponents([.day], from: calendar.startOfDay(for: first), to: calendar.startOfDay(for: now)).day ?? 0) + 1
        track(.appOpened, ["day": day])
        for milestone in returnMilestones(day: day) {
            let key = DefaultsKey.returnedPrefix + "\(milestone)"
            guard !defaults.bool(forKey: key) else { continue }
            defaults.set(true, forKey: key)
            track(.returned, ["day": milestone])
        }
    }

    /// Opened again on exactly calendar day 2 or day 7.
    static func returnMilestones(day: Int) -> [Int] {
        [2, 7].filter { day == $0 }
    }
}
