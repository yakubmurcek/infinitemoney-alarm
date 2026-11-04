import Foundation
import Testing
@testable import SleepLikeCEO

struct AlarmSnapshotTests {

    // MARK: - nextRing

    @Test func ringsLaterTodayWhenTheTimeIsStillAhead() throws {
        let alarm = AlarmSnapshot(id: UUID(), hour: 3, minute: 45)
        let ring = try #require(alarm.nextRing(after: at(1, 5)))
        #expect(ring == at(3, 45))
    }

    @Test func ringsTomorrowWhenTheTimeHasPassed() throws {
        let alarm = AlarmSnapshot(id: UUID(), hour: 3, minute: 45)
        let ring = try #require(alarm.nextRing(after: at(22, 0)))
        #expect(ring == at(3, 45, dayOffset: 1))
    }

    @Test func noRingWithoutAWallClockTime() {
        #expect(AlarmSnapshot(id: UUID()).nextRing(after: at(1, 0)) == nil)
        #expect(AlarmSnapshot(id: UUID()).countdownText(now: at(1, 0)) == nil)
    }

    // MARK: - countdownText

    @Test func countdownShowsHoursAndMinutes() {
        let alarm = AlarmSnapshot(id: UUID(), hour: 3, minute: 45)
        #expect(alarm.countdownText(now: at(1, 5)) == "Rings in 2h 40m")
    }

    @Test func countdownDropsZeroMinutes() {
        let alarm = AlarmSnapshot(id: UUID(), hour: 5, minute: 0)
        #expect(alarm.countdownText(now: at(22, 0)) == "Rings in 7h")
    }

    @Test func countdownUnderAnHourShowsMinutesOnly() {
        let alarm = AlarmSnapshot(id: UUID(), hour: 6, minute: 30)
        #expect(alarm.countdownText(now: at(6, 5)) == "Rings in 25m")
    }

    /// Rounds up, so an alarm seconds away never reads "Rings in 0m".
    @Test func countdownRoundsPartialMinutesUp() {
        let alarm = AlarmSnapshot(id: UUID(), hour: 6, minute: 30)
        #expect(alarm.countdownText(now: at(6, 29, second: 30)) == "Rings in 1m")
        #expect(alarm.countdownText(now: at(6, 0, second: 1)) == "Rings in 30m")
    }

    // MARK: - The alarm's own time

    /// The detail screen keeps a repeat flip on the alarm's own time and only
    /// says "Alarm on for 04:15" when the alarm really rings then.
    @Test func wakeIsTheAlarmsOwnTime() throws {
        let wake = try #require(AlarmSnapshot(id: UUID(), hour: 4, minute: 5).wake)
        #expect(wake == ResolvedWake(hour: 4, minute: 5, display: "04:05"))
        #expect(AlarmSnapshot(id: UUID()).wake == nil)
    }

    @Test func ringsAtMatchesOnlyTheSameMinute() {
        let alarm = AlarmSnapshot(id: UUID(), hour: 4, minute: 15)
        #expect(alarm.rings(at: ResolvedWake(hour: 4, minute: 15, display: "04:15")))
        #expect(!alarm.rings(at: ResolvedWake(hour: 4, minute: 30, display: "04:30")))
        #expect(!alarm.rings(at: ResolvedWake(hour: 5, minute: 15, display: "05:15")))
        #expect(!AlarmSnapshot(id: UUID()).rings(at: ResolvedWake(hour: 4, minute: 15, display: "04:15")))
    }

    /// The list badge names the alarm's own time when it isn't the card's.
    @Test func listBadgeNamesTheAlarmsTimeOnlyWhenItDiffers() {
        let person = Person(
            id: "badge", name: "B", role: "R", wakeTime: "04:30", sleepTime: "22:00",
            notes: "", source: nil, dynamicOffsetMinutes: nil
        )
        let same = PersonCard(person: person)
        #expect(same.badgeText(for: AlarmSnapshot(id: UUID(), hour: 4, minute: 30)) == "ON")
        #expect(same.badgeText(for: AlarmSnapshot(id: UUID(), hour: 4, minute: 30, repeats: true)) == "DAILY")
        #expect(same.badgeText(for: AlarmSnapshot(id: UUID(), hour: 4, minute: 15)) == "ON 04:15")
        #expect(same.badgeAccessibilityLabel(for: AlarmSnapshot(id: UUID(), hour: 4, minute: 15, repeats: true))
            == "Alarm on, every day, at 04:15")
        #expect(same.badgeText(for: AlarmSnapshot(id: UUID())) == "ON")
    }

    // MARK: - Helper

    private func at(_ hour: Int, _ minute: Int, second: Int = 0, dayOffset: Int = 0) -> Date {
        var comps = DateComponents()
        comps.year = 2026; comps.month = 9; comps.day = 10 + dayOffset
        comps.hour = hour; comps.minute = minute; comps.second = second
        return Calendar.current.date(from: comps)!
    }
}
