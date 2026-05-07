import SwiftUI

@main
struct SleepLikeCEOApp: App {
    @AppStorage(DefaultsKey.onboardingCompleted) private var hasOnboarded: Bool = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                NebulaBackground()

                if hasOnboarded {
                    PeopleListView()
                        .transition(.opacity)
                } else {
                    OnboardingView()
                        .transition(.opacity)
                }
            }
            .preferredColorScheme(.dark)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }
}
