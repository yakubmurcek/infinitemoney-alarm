import SnapshotTesting
import SwiftUI
import Testing
import UIKit
@testable import SleepLikeCEO

/// The challenge screens at a fixed instant, over a flat night color (the
/// real background is animated).
@MainActor
struct ChallengeSnapshotTests {
    /// The demo challenges sit around "now", so these put the wake time at 05:30.
    private static func at(_ minute: Int) -> Date {
        ChallengeDay(year: 2026, month: 12, day: 24).date(hour: 5, minute: minute, in: .current)
    }
    private let now = Self.at(25)

    @Test func boardWindowOpen() { assertBoard("open") }
    @Test func boardMissed() { assertBoard("missed") }
    @Test func boardFinished() { assertBoard("done") }

    @Test func startForm() {
        let store = ChallengeStore(backend: StubChallengeBackend(), defaults: UserDefaults(suiteName: UUID().uuidString)!)
        let people = Person.loadAll().filter { $0.dynamicOffsetMinutes == nil }
        assertScreen(ChallengeStart(store: store, people: people, joinOnly: false, accessOverride: true))
    }

    @Test func listCards() {
        let empty = ChallengeStore(backend: StubChallengeBackend(), defaults: UserDefaults(suiteName: UUID().uuidString)!)
        assertScreen(VStack(spacing: 12) {
            ChallengeCard(store: empty, now: now) {}
            ChallengeCard(store: .demo(state: "open", now: now), now: now) {}
            ChallengeCard(store: .demo(state: "missed", now: Self.at(50)), now: Self.at(50)) {}
        }.padding(20), height: 340)
    }

    private func assertBoard(_ state: String, function: String = #function) {
        let now = state == "missed" ? Self.at(50) : now
        assertScreen(
            ChallengeBoardContent(store: .demo(state: state, now: now), people: Person.loadAll(), now: now) {},
            function: function
        )
    }

    private func assertScreen(_ view: some View, height: CGFloat = 844, function: String = #function) {
        let host = UIHostingController(rootView: view
            .frame(width: 390, height: height)
            .background(Color.nebulaDeep)
            .environment(\.colorScheme, .dark))
        assertSnapshot(
            of: host,
            as: .image(perceptualPrecision: 0.98, size: CGSize(width: 390, height: height), traits: UITraitCollection {
                $0.displayScale = 3
                $0.userInterfaceStyle = .dark
            }),
            testName: function
        )
    }
}
