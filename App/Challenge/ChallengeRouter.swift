import AppIntents
import Observation

/// Lets the alarm's button and onboarding ask the list screen to open the challenge.
@MainActor
@Observable
final class ChallengeRouter {
    static let shared = ChallengeRouter()
    var wantsChallenge = false
    /// A paywall somewhere is up. SwiftUI shows one sheet at a time, so the
    /// board has to wait for it to close.
    var paywallIsUp = false
}

/// The "Check in" button on a ringing challenge alarm. It only opens the
/// board: the tap that counts is made there, awake enough to read it.
struct OpenChallengeIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Open the wake-up challenge"
    static let openAppWhenRun = true
    static let isDiscoverable = false

    @MainActor
    func perform() async throws -> some IntentResult {
        ChallengeRouter.shared.wantsChallenge = true
        return .result()
    }
}
