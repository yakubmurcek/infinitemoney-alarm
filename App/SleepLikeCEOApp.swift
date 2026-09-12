import SwiftUI

@main
struct SleepLikeCEOApp: App {
    @AppStorage(DefaultsKey.onboardingCompleted) private var hasOnboarded: Bool = false

    var body: some Scene {
        WindowGroup {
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
                    OnboardingView()
                        .transition(.opacity)
                }
            }
            .preferredColorScheme(.dark)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }
}
