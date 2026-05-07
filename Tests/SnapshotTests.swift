import Foundation
import SwiftUI
import Testing
import SnapshotTesting
@testable import SleepLikeCEO

/// Snapshot tests for static, non-animated UI components.
///
/// Animated views (Aurora, PulsingStar, MeshGradient backgrounds, parallax)
/// are intentionally excluded — they render a different frame each run.
/// To re-record baselines, delete the matching files in `__Snapshots__/`
/// and run the suite once. Then commit the new images.
@MainActor
struct SnapshotTests {

    // MARK: - PersonCard, one per accent band

    @Test func personCardViolet() {
        assertCard(makePerson(wakeTime: "03:00", name: "Jeff Bezos", role: "Founder, Amazon"))
    }

    @Test func personCardRose() {
        assertCard(makePerson(wakeTime: "04:30", name: "Tim Cook", role: "CEO, Apple"))
    }

    @Test func personCardAmber() {
        assertCard(makePerson(wakeTime: "06:30", name: "Indra Nooyi", role: "Former CEO, PepsiCo"))
    }

    @Test func personCardPeach() {
        assertCard(makePerson(wakeTime: "07:30", name: "Reid Hoffman", role: "Co-founder, LinkedIn"))
    }

    // Note: no snapshot for dynamic-offset Person cards — `displayWakeTime`
    // shifts every minute, so the rendered time isn't deterministic. The
    // sparkle-vs-moon icon swap is covered by accentMoonBadgeSparkleForDynamic.

    // MARK: - AccentMoonBadge, one per band

    @Test func accentMoonBadgeViolet() {
        assertBadge(for: makePerson(wakeTime: "02:00"))
    }

    @Test func accentMoonBadgeRose() {
        assertBadge(for: makePerson(wakeTime: "05:00"))
    }

    @Test func accentMoonBadgeAmber() {
        assertBadge(for: makePerson(wakeTime: "06:30"))
    }

    @Test func accentMoonBadgePeach() {
        assertBadge(for: makePerson(wakeTime: "07:45"))
    }

    @Test func accentMoonBadgeSparkleForDynamic() {
        // Pin the accent explicitly: `personAccent(for:)` would otherwise read
        // `wakeComponents` on a dynamic-offset person, which is `now + offset`
        // — and that makes the rendered accent band drift with the wall clock.
        // The point of this test is the sparkle-vs-moon icon swap, not the hue.
        let view = hosted(
            AccentMoonBadge(
                accent: violetAccent(),
                person: makePerson(wakeTime: "00:00", offset: 5)
            ),
            width: 80,
            height: 80
        )
        assertSnapshot(
            of: view,
            as: .image(layout: .fixed(width: 80, height: 80))
        )
    }

    // MARK: - HourBar at four progress positions

    @Test func hourBarMidnight() {
        assertHourBar(wakeFrac: 0.0, accent: violetAccent())
    }

    @Test func hourBarSixAM() {
        assertHourBar(wakeFrac: 0.25, accent: roseAccent())
    }

    @Test func hourBarSixPM() {
        assertHourBar(wakeFrac: 0.75, accent: amberAccent())
    }

    @Test func hourBarLateNight() {
        // 23:59
        assertHourBar(wakeFrac: 1439.0 / 1440.0, accent: peachAccent())
    }

    // MARK: - SearchField empty + with text

    @Test func searchFieldEmpty() {
        let view = StatefulPreviewWrapper("") { binding in
            SearchField(text: binding)
        }
        assertSnapshot(
            of: hosted(view, width: 330, height: 60),
            as: .image(layout: .fixed(width: 330, height: 60))
        )
    }

    @Test func searchFieldWithText() {
        let view = StatefulPreviewWrapper("amazon") { binding in
            SearchField(text: binding)
        }
        assertSnapshot(
            of: hosted(view, width: 330, height: 60),
            as: .image(layout: .fixed(width: 330, height: 60))
        )
    }

    // MARK: - Helpers

    private func assertCard(_ person: Person, fileID: StaticString = #fileID, file: StaticString = #filePath, testName: String = #function, line: UInt = #line, column: UInt = #column) {
        let view = hosted(PersonCard(person: person), width: 330, height: 110)
        assertSnapshot(
            of: view,
            as: .image(layout: .fixed(width: 330, height: 110)),
            fileID: fileID, file: file, testName: testName, line: line, column: column
        )
    }

    private func assertBadge(for person: Person, fileID: StaticString = #fileID, file: StaticString = #filePath, testName: String = #function, line: UInt = #line, column: UInt = #column) {
        let view = hosted(
            AccentMoonBadge(accent: personAccent(for: person), person: person),
            width: 80,
            height: 80
        )
        assertSnapshot(
            of: view,
            as: .image(layout: .fixed(width: 80, height: 80)),
            fileID: fileID, file: file, testName: testName, line: line, column: column
        )
    }

    private func assertHourBar(wakeFrac: Double, accent: AccentSignature, fileID: StaticString = #fileID, file: StaticString = #filePath, testName: String = #function, line: UInt = #line, column: UInt = #column) {
        let view = hosted(
            HourBar(wakeFrac: wakeFrac, accent: accent)
                .padding(.horizontal, 20),
            width: 330,
            height: 30
        )
        assertSnapshot(
            of: view,
            as: .image(layout: .fixed(width: 330, height: 30)),
            fileID: fileID, file: file, testName: testName, line: line, column: column
        )
    }

    // Snapshot views need a dark background and explicit size so the dark UI
    // chrome reads correctly.
    private func hosted<V: View>(_ view: V, width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            Color.nebulaVoid
            view
        }
        .frame(width: width, height: height)
    }

    private func makePerson(wakeTime: String, name: String = "T", role: String = "T", offset: Int? = nil) -> Person {
        Person(
            id: "snap-\(wakeTime)",
            name: name,
            role: role,
            wakeTime: wakeTime,
            sleepTime: "22:00",
            notes: "",
            source: nil,
            dynamicOffsetMinutes: offset
        )
    }

    private func violetAccent() -> AccentSignature { personAccent(for: makePerson(wakeTime: "02:00")) }
    private func roseAccent() -> AccentSignature { personAccent(for: makePerson(wakeTime: "04:30")) }
    private func amberAccent() -> AccentSignature { personAccent(for: makePerson(wakeTime: "06:30")) }
    private func peachAccent() -> AccentSignature { personAccent(for: makePerson(wakeTime: "07:30")) }
}

/// Lets us render a view that needs a Binding inside a snapshot test.
private struct StatefulPreviewWrapper<Value, Content: View>: View {
    @State private var value: Value
    let content: (Binding<Value>) -> Content

    init(_ initialValue: Value, @ViewBuilder content: @escaping (Binding<Value>) -> Content) {
        _value = State(wrappedValue: initialValue)
        self.content = content
    }

    var body: some View {
        content($value)
    }
}
