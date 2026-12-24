import Foundation
import SwiftUI
import Testing
import UIKit
import SnapshotTesting
@testable import SleepLikeCEO

/// Snapshot tests for static, non-animated UI components.
///
/// Animated views (Aurora, PulsingStar, MeshGradient backgrounds, parallax)
/// are intentionally excluded — they render a different frame each run.
/// The baselines are recorded on CI's simulator (iPhone 17, iOS 26.2, `.github/workflows/check.yml`): to re-record,
/// push with `TEST_RUNNER_SNAPSHOT_TESTING_RECORD: failed` in that job's env and commit the PNGs the failed run keeps
/// as its artifact. By hand: add `record: .all` to the `assertSnapshot` calls and
/// run the suite once, then remove it and run again to confirm green. Do NOT
/// delete the PNGs first: XcodeGen declares everything under `Tests/` as bundle
/// resources, so a missing file fails the build before any test runs.
///
/// Every assertion pins `displayScale: 3` and compares with
/// `perceptualPrecision: 0.98`. Without the pin the baselines only match a @3x
/// simulator, and byte-exact matching turns a harmless renderer difference into
/// a red suite. The tolerance absorbs point-release drift, not a major-version
/// bump — moving the baselines to a new iOS major needs a re-record.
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

    /// A card whose person has a daily alarm: bell + DAILY, brighter rim.
    @Test func personCardAlarmDaily() {
        let person = makePerson(wakeTime: "04:30", name: "Tim Cook", role: "CEO, Apple")
        let alarm = AlarmSnapshot(id: AlarmService.alarmID(for: person), hour: 4, minute: 30, repeats: true)
        let view = hosted(PersonCard(person: person, alarm: alarm), width: 330, height: 110)
        assertSnapshot(
            of: view,
            as: .image(perceptualPrecision: 0.98, layout: .fixed(width: 330, height: 110), traits: .init(displayScale: 3))
        )
    }

    // MARK: - AlarmPanel (detail screen, above the CTA)

    @Test func alarmPanelWithoutAlarm() {
        assertPanel(alarm: nil, repeatsDaily: false)
    }

    @Test func alarmPanelWithDailyAlarm() {
        assertPanel(alarm: AlarmSnapshot(id: UUID(), hour: 4, minute: 30, repeats: true), repeatsDaily: true)
    }

    // Note: no snapshot for dynamic-offset Person cards — `displayWakeTime`
    // shifts every minute, so the rendered time isn't deterministic. The
    // sparkle-vs-monogram swap is covered by monogramBadgeSparkleForDynamic.

    // MARK: - MonogramBadge, one per band

    @Test func monogramBadgeViolet() {
        assertBadge(for: makePerson(wakeTime: "02:00"))
    }

    @Test func monogramBadgeRose() {
        assertBadge(for: makePerson(wakeTime: "05:00"))
    }

    @Test func monogramBadgeAmber() {
        assertBadge(for: makePerson(wakeTime: "06:30"))
    }

    @Test func monogramBadgePeach() {
        assertBadge(for: makePerson(wakeTime: "07:45"))
    }

    @Test func monogramBadgeSparkleForDynamic() {
        assertBadge(for: makePerson(wakeTime: "00:00", offset: 5))
    }

    // MARK: - PersonAvatar with a portrait (list + detail sizes)
    //
    // Without a portrait PersonAvatar renders MonogramBadge, which the badge
    // snapshots above already cover.

    @Test func personAvatarPortraitList() {
        assertAvatar(size: 48, accent: roseAccent())
    }

    @Test func personAvatarPortraitDetail() {
        assertAvatar(size: 92, accent: violetAccent())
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
            as: .image(perceptualPrecision: 0.98, layout: .fixed(width: 330, height: 60), traits: .init(displayScale: 3))
        )
    }

    @Test func searchFieldWithText() {
        let view = StatefulPreviewWrapper("amazon") { binding in
            SearchField(text: binding)
        }
        assertSnapshot(
            of: hosted(view, width: 330, height: 60),
            as: .image(perceptualPrecision: 0.98, layout: .fixed(width: 330, height: 60), traits: .init(displayScale: 3))
        )
    }

    // MARK: - Helpers

    private func assertCard(_ person: Person, fileID: StaticString = #fileID, file: StaticString = #filePath, testName: String = #function, line: UInt = #line, column: UInt = #column) {
        let view = hosted(PersonCard(person: person), width: 330, height: 110)
        assertSnapshot(
            of: view,
            as: .image(perceptualPrecision: 0.98, layout: .fixed(width: 330, height: 110), traits: .init(displayScale: 3)),
            fileID: fileID, file: file, testName: testName, line: line, column: column
        )
    }

    /// Resolves the accent at a fixed instant. A dynamic-offset person's band
    /// follows the clock, so resolving against `Date()` made the sparkle
    /// baseline (recorded in the peach band) fail whenever the suite ran
    /// before 07:00 or so. 10:00 + any small offset stays peach.
    private func assertBadge(for person: Person, fileID: StaticString = #fileID, file: StaticString = #filePath, testName: String = #function, line: UInt = #line, column: UInt = #column) {
        let view = hosted(
            MonogramBadge(accent: personAccent(for: person, now: Self.fixedMorning), person: person),
            width: 80,
            height: 80
        )
        assertSnapshot(
            of: view,
            as: .image(perceptualPrecision: 0.98, layout: .fixed(width: 80, height: 80), traits: .init(displayScale: 3)),
            fileID: fileID, file: file, testName: testName, line: line, column: column
        )
    }

    private func assertAvatar(size: CGFloat, accent: AccentSignature, fileID: StaticString = #fileID, file: StaticString = #filePath, testName: String = #function, line: UInt = #line, column: UInt = #column) {
        let person = makePerson(wakeTime: "05:00")
        let view = hosted(
            PersonAvatar(person: person, accent: accent, size: size, image: stubPortrait()),
            width: 120,
            height: 120
        )
        assertSnapshot(
            of: view,
            as: .image(perceptualPrecision: 0.98, layout: .fixed(width: 120, height: 120), traits: .init(displayScale: 3)),
            fileID: fileID, file: file, testName: testName, line: line, column: column
        )
    }

    /// A head-and-shoulders silhouette on a transparent background, the same
    /// framing the real portraits use, so the crop and glow are exercised
    /// without depending on which avatars are bundled.
    private func stubPortrait() -> UIImage {
        let side: CGFloat = 384
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        return UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { _ in
            UIColor(white: 0.85, alpha: 1).setFill()
            UIBezierPath(ovalIn: CGRect(x: 122, y: 60, width: 140, height: 170)).fill()
            UIColor(white: 0.35, alpha: 1).setFill()
            UIBezierPath(roundedRect: CGRect(x: 52, y: 250, width: 280, height: 200), cornerRadius: 110).fill()
        }
    }

    /// The countdown resolves against 01:50, so a 04:30 alarm reads "Rings in 2h 40m".
    private func assertPanel(alarm: AlarmSnapshot?, repeatsDaily: Bool, fileID: StaticString = #fileID, file: StaticString = #filePath, testName: String = #function, line: UInt = #line, column: UInt = #column) {
        var comps = DateComponents()
        comps.year = 2026; comps.month = 9; comps.day = 1
        comps.hour = 1; comps.minute = 50
        let now = Calendar.current.date(from: comps)!
        let view = hosted(
            AlarmPanel(
                alarm: alarm,
                now: now,
                repeatsDaily: .constant(repeatsDaily),
                isBusy: false,
                isRemoving: false,
                accent: roseAccent(),
                onRemove: {}
            )
            .padding(.horizontal, 20),
            width: 360,
            height: 120
        )
        assertSnapshot(
            of: view,
            as: .image(perceptualPrecision: 0.98, layout: .fixed(width: 360, height: 120), traits: .init(displayScale: 3)),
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
            as: .image(perceptualPrecision: 0.98, layout: .fixed(width: 330, height: 30), traits: .init(displayScale: 3)),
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

    private static let fixedMorning: Date = {
        var comps = DateComponents()
        comps.year = 2026; comps.month = 9; comps.day = 1
        comps.hour = 10; comps.minute = 0
        return Calendar.current.date(from: comps)!
    }()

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
