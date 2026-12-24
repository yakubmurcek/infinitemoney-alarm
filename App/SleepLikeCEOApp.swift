import SwiftUI

@main
struct SleepLikeCEOApp: App {
    init() {
        #if DEBUG
        DebugTools.applyLaunchArguments()
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

/// The onboarding flag is read here, in a `View`, not on the `App` type.
/// `@AppStorage` on an `App` does not reliably re-evaluate the scene when the
/// value changes from another view, so the app finished onboarding, wrote the
/// flag, and stayed on the last onboarding page until it was relaunched. Only
/// a real `View` re-renders on the change.
struct RootView: View {
    @AppStorage(DefaultsKey.onboardingCompleted) private var hasOnboarded: Bool = false
    @Environment(\.scenePhase) private var scenePhase
    private static let isCapturingScreenshots = ProcessInfo.processInfo.arguments.contains("-AppStoreScreenshots")

    var body: some View {
        // The background lives on each screen, not here. `PeopleListView`
        // is wrapped in a `NavigationStack`, which draws its own opaque
        // background over anything behind it — a root-level `NebulaBackground`
        // was invisible under the list while still animating a mesh
        // gradient, a starfield and a particle layer every frame.
        ZStack {
            if hasOnboarded {
                PeopleListView()
                    .transition(.opacity)
            } else {
                OnboardingFlow()
                    .transition(.opacity)
            }
        }
        #if DEBUG
        .overlay(alignment: .bottomTrailing) {
            if DebugTools.isAudit { AlarmAuditOverlay() }
        }
        #endif
        .task {
            Analytics.start()
            Analytics.trackOpen()
            Store.shared.start()
            AlarmLedger.reconcileAtLaunch()
            await refreshChallenge()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                AlarmLedger.reconcileAtLaunch()
                Task { await Store.shared.refreshOnForeground() }
                Task { await refreshChallenge() }
            }
        }
        .preferredColorScheme(.dark)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        // App Store captures run on a real iPhone, whose status bar shows
        // whatever the time and battery happen to be. The screenshot UI test
        // passes this flag to leave it out.
        .statusBarHidden(Self.isCapturingScreenshots)
    }

    /// Sends a tap made offline and repairs the challenge's alarms.
    /// With the tap still due it also opens the board: "Check in" on a locked
    /// phone is lost when the passcode screen times out, and Stop opens nothing.
    private func refreshChallenge() async {
        if hasOnboarded, ChallengeStore.shared.isTapDue() { ChallengeRouter.shared.wantsChallenge = true }
        await ChallengeStore.shared.scheduleAlarms()
        await ChallengeStore.shared.refresh()
    }
}
