import Foundation
import Testing
@testable import SleepLikeCEO

@MainActor
struct WakeJournalTests {

    // MARK: - Schedule expansion

    @Test func upcomingWakesEmptyWeekdaysReturnsSingleNextOccurrence() {
        // Anchor "now" at a known UTC instant: 2026-01-05 12:00 UTC (a Monday).
        // We don't assert specific date components on the *output* — those go
        // through Calendar.current internally — so we only assert "this is a
        // Date strictly in the future from `now` and it represents 06:30."
        let now = makeDate(year: 2026, month: 1, day: 5, hour: 12, minute: 0)

        let dates = WakeJournal.upcomingWakes(
            wakeHour: 6,
            wakeMinute: 30,
            weekdays: [],
            from: now
        )

        #expect(dates.count == 1)
        let comps = Calendar.current.dateComponents([.hour, .minute], from: dates[0])
        #expect(comps.hour == 6)
        #expect(comps.minute == 30)
        #expect(dates[0] > now)
    }

    @Test func upcomingWakesWeekdaysExpandsToNextSevenOccurrences() {
        // Anchor at Monday 2026-01-05 21:00. Monday's 06:30 has passed.
        let now = makeDate(year: 2026, month: 1, day: 5, hour: 21, minute: 0)

        let weekdays: Set<Locale.Weekday> = [.monday, .wednesday, .friday]
        let dates = WakeJournal.upcomingWakes(
            wakeHour: 6,
            wakeMinute: 30,
            weekdays: weekdays,
            from: now
        )

        // M, W, F — should produce M(next week), W, F sequentially. Cap at 7 in 14 days.
        // Days within 14: Wed (Jan 7), Fri (Jan 9), Mon (Jan 12), Wed (Jan 14), Fri (Jan 16),
        // Mon (Jan 19) — that's already past 14 days from Jan 5 (would be Jan 19).
        // 14 days from Jan 5 = Jan 19, so Jan 19 (Mon) is included.
        // Total: 6 dates. Cap of 7 not hit.
        #expect(dates.count >= 5)
        #expect(dates.count <= 7)

        let cal = Calendar.current
        for date in dates {
            let weekday = cal.component(.weekday, from: date)
            // Mon=2, Wed=4, Fri=6
            #expect([2, 4, 6].contains(weekday))
            #expect(date > now)
        }
    }

    // MARK: - Streak math

    @Test func streakCountsConsecutiveOnTimeFromMostRecent() async {
        let journal = makeIsolatedJournal()
        let pid = "tim_cook"
        let day0 = makeDate(year: 2026, month: 1, day: 1, hour: 6, minute: 0)
        let cal = Calendar.current

        // Three consecutive on-time days
        for offset in 0..<3 {
            let date = cal.date(byAdding: .day, value: offset, to: day0)!
            let id = UUID()
            journal.injectEntry(WakeEntry(
                id: id,
                personId: pid,
                scheduledFor: date,
                recordedAt: date,
                outcome: .onTime
            ))
        }

        let streak = journal.streak(for: pid)
        #expect(streak == 3)
    }

    @Test func streakBreaksOnMissed() async {
        let journal = makeIsolatedJournal()
        let pid = "tim_cook"
        let day0 = makeDate(year: 2026, month: 1, day: 1, hour: 6, minute: 0)
        let cal = Calendar.current

        // onTime, onTime, missed, onTime — going forward in time
        let outcomes: [WakeOutcome] = [.onTime, .onTime, .missed, .onTime]
        for (i, outcome) in outcomes.enumerated() {
            let date = cal.date(byAdding: .day, value: i, to: day0)!
            journal.injectEntry(WakeEntry(
                id: UUID(),
                personId: pid,
                scheduledFor: date,
                recordedAt: date,
                outcome: outcome
            ))
        }

        // The most-recent entry is onTime; streak counts back until the missed.
        let streak = journal.streak(for: pid)
        #expect(streak == 1)
    }

    @Test func streakIgnoresPendingEntries() async {
        let journal = makeIsolatedJournal()
        let pid = "tim_cook"
        let cal = Calendar.current
        let now = Date()

        // Two recorded onTime + one pending (in future)
        let day1 = cal.date(byAdding: .day, value: -2, to: now)!
        let day2 = cal.date(byAdding: .day, value: -1, to: now)!
        let day3 = cal.date(byAdding: .day, value: 1, to: now)! // pending future

        journal.injectEntry(WakeEntry(personId: pid, scheduledFor: day1, recordedAt: day1, outcome: .onTime))
        journal.injectEntry(WakeEntry(personId: pid, scheduledFor: day2, recordedAt: day2, outcome: .onTime))
        journal.injectEntry(WakeEntry(personId: pid, scheduledFor: day3, outcome: .pending))

        let streak = journal.streak(for: pid)
        #expect(streak == 2)
    }

    @Test func streakIsolatedPerPerson() async {
        let journal = makeIsolatedJournal()
        let now = Date()

        journal.injectEntry(WakeEntry(personId: "a", scheduledFor: now, recordedAt: now, outcome: .onTime))
        journal.injectEntry(WakeEntry(personId: "b", scheduledFor: now, recordedAt: now, outcome: .missed))

        let streakA = journal.streak(for: "a")
        let streakB = journal.streak(for: "b")
        #expect(streakA == 1)
        #expect(streakB == 0)
    }

    // MARK: - currentPrompt window

    @Test func currentPromptReturnsRecentPending() async {
        let journal = makeIsolatedJournal()
        let now = Date()

        // 1 hour ago, pending
        let pid = "tim_cook"
        let scheduledFor = now.addingTimeInterval(-3600)
        journal.injectEntry(WakeEntry(personId: pid, scheduledFor: scheduledFor, outcome: .pending))

        let prompt = journal.currentPrompt(now: now)
        #expect(prompt != nil)
        #expect(prompt?.personId == pid)
    }

    @Test func currentPromptIgnoresOldPending() async {
        let journal = makeIsolatedJournal()
        let now = Date()

        // 8 hours ago — outside 6h window
        let scheduledFor = now.addingTimeInterval(-8 * 3600)
        journal.injectEntry(WakeEntry(personId: "tim_cook", scheduledFor: scheduledFor, outcome: .pending))

        let prompt = journal.currentPrompt(now: now)
        #expect(prompt == nil)
    }

    @Test func currentPromptIgnoresFinalizedEntries() async {
        let journal = makeIsolatedJournal()
        let now = Date()

        let scheduledFor = now.addingTimeInterval(-1800) // 30 min ago
        journal.injectEntry(WakeEntry(personId: "tim_cook", scheduledFor: scheduledFor, recordedAt: now, outcome: .onTime))

        let prompt = journal.currentPrompt(now: now)
        #expect(prompt == nil)
    }

    // MARK: - cleanupExpired

    @Test func cleanupExpiredFlipsOldPendingToMissed() async {
        let journal = makeIsolatedJournal()
        let now = Date()

        // 24 hours ago — older than 18h missedAfter threshold
        let scheduledFor = now.addingTimeInterval(-24 * 3600)
        let id = UUID()
        journal.injectEntry(WakeEntry(id: id, personId: "tim_cook", scheduledFor: scheduledFor, outcome: .pending))

        journal.cleanupExpired(now: now)

        let entries = journal.snapshotEntries()
        let entry = entries.first { $0.id == id }
        #expect(entry?.outcome == .missed)
    }

    @Test func cleanupExpiredLeavesRecentPendingAlone() async {
        let journal = makeIsolatedJournal()
        let now = Date()

        // 2 hours ago — within window
        let scheduledFor = now.addingTimeInterval(-2 * 3600)
        let id = UUID()
        journal.injectEntry(WakeEntry(id: id, personId: "tim_cook", scheduledFor: scheduledFor, outcome: .pending))

        journal.cleanupExpired(now: now)

        let entries = journal.snapshotEntries()
        let entry = entries.first { $0.id == id }
        #expect(entry?.outcome == .pending)
    }

    // MARK: - Helpers

    /// Fixed Gregorian/UTC calendar so test "anchor" dates land on the same
    /// instant regardless of where the test runner's local timezone happens
    /// to be. Production code still goes through `Calendar.current`; that's
    /// fine because the inputs we hand it (`now`) are UTC-anchored instants
    /// and the *output* assertions don't depend on a specific calendar day.
    private static let utcCalendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal
    }()

    private func makeDate(year: Int, month: Int, day: Int, hour: Int = 0, minute: Int = 0) -> Date {
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        comps.day = day
        comps.hour = hour
        comps.minute = minute
        return Self.utcCalendar.date(from: comps)!
    }

    @MainActor
    private func makeIsolatedJournal() -> WakeJournal {
        // The shared singleton is fine for unit tests since we inject entries fresh
        // and the persistence file only round-trips already-recorded data. Each test
        // resets the in-memory entries to a known state.
        let j = WakeJournal.shared
        j.resetForTesting()
        return j
    }
}
