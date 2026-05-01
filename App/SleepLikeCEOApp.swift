import SwiftUI

@main
struct SleepLikeCEOApp: App {
    var body: some Scene {
        WindowGroup {
            PeopleListView()
                .preferredColorScheme(.dark)
        }
    }
}
