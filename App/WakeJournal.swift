import Foundation
import os

private let journalLog = Logger(subsystem: "com.infinitemoney.sleeplikeceo", category: "journal")

enum WakeOutcome: String, Codable, Sendable {
    case pending
    case onTime
    case snoozed
    case missed
}

struct WakeEntry: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    let personId: String
    let scheduledFor: Date
    var recordedAt: Date?
    var outcome: WakeOutcome

    init(
        id: UUID = UUID(),
        personId: String,
        scheduledFor: Date,
        recordedAt: Date? = nil,
        outcome: WakeOutcome = .pending
    ) {
        self.id = id
        self.personId = personId
        self.scheduledFor = scheduledFor
        self.recordedAt = recordedAt
        self.outcome = outcome
    }
}

@MainActor
@Observable
final class WakeJournal {
    static let shared = WakeJournal()

    /// Surface a "did you wake?" prompt for any pending entry whose scheduled time
    /// falls in [now-promptWindow, now+5min].
    static let promptWindow: TimeInterval = 6 * 3600

    /// Pending entries older than this auto-resolve to `.missed` on cleanup.
    static let missedAfter: TimeInterval = 18 * 3600

    private(set) var entries: [WakeEntry] = []

    private let url: URL

    init() {
        let fm = FileManager.default
        let dir = (try? fm.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? fm.temporaryDirectory
        url = dir.appendingPathComponent("WakeJournal.json")
        load()
    }

    /// Records (or replaces) a pending entry for this person + scheduled wake.
    /// If a pending entry already exists for the same person on the same calendar day,
    /// it's replaced (the most recent intent wins).
    func recordPending(personId: String, scheduledFor: Date) {
        let cal = Calendar.current
        entries.removeAll { entry in
            entry.outcome == .pending &&
            entry.personId == personId &&
            cal.isDate(entry.scheduledFor, inSameDayAs: scheduledFor)
        }
        entries.append(WakeEntry(personId: personId, scheduledFor: scheduledFor))
        save()
    }

    func finalize(id: UUID, outcome: WakeOutcome, now: Date = Date()) {
        guard let i = entries.firstIndex(where: { $0.id == id }) else { return }
        entries[i].outcome = outcome
        entries[i].recordedAt = now
        save()
    }

    /// Returns the most-recent pending entry whose scheduled time is within the prompt window.
    /// Caller surfaces the "Did you wake on time?" prompt for this entry.
    func currentPrompt(now: Date = Date()) -> WakeEntry? {
        entries
            .filter { $0.outcome == .pending }
            .filter { entry in
                let elapsed = now.timeIntervalSince(entry.scheduledFor)
                return elapsed >= -300 && elapsed <= Self.promptWindow
            }
            .max(by: { $0.scheduledFor < $1.scheduledFor })
    }

    /// Streak = consecutive `.onTime` entries since the most recent non-onTime
    /// outcome (or all-time, if none). Counts days the user actually had a
    /// scheduled alarm — gaps from "no alarm scheduled" don't break the streak.
    func streak(for personId: String) -> Int {
        let recorded = entries
            .filter { $0.personId == personId && $0.outcome != .pending }
            .sorted { $0.scheduledFor > $1.scheduledFor }

        var count = 0
        for entry in recorded {
            if entry.outcome == .onTime {
                count += 1
            } else {
                break
            }
        }
        return count
    }

    /// Marks any pending entry older than `missedAfter` as `.missed`.
    func cleanupExpired(now: Date = Date()) {
        var changed = false
        for i in entries.indices where entries[i].outcome == .pending &&
            now.timeIntervalSince(entries[i].scheduledFor) > Self.missedAfter {
            entries[i].outcome = .missed
            entries[i].recordedAt = now
            changed = true
        }
        if changed { save() }
    }

    private func load() {
        guard let data = try? Data(contentsOf: url) else { return }
        do {
            entries = try JSONDecoder().decode([WakeEntry].self, from: data)
        } catch {
            journalLog.error("Failed to decode journal: \(String(describing: error), privacy: .public)")
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(entries)
            try data.write(to: url, options: .atomic)
        } catch {
            journalLog.error("Failed to save journal: \(String(describing: error), privacy: .public)")
        }
    }

    #if DEBUG
    /// Reset in-memory entries; used by unit tests to start from a clean slate.
    /// Does not clear the on-disk file — tests that exercise persistence should
    /// inject entries themselves.
    func resetForTesting() {
        entries = []
    }

    /// Insert an entry directly without going through the recordPending path.
    /// Used by tests to set up fixtures with specific outcomes/timestamps.
    func injectEntry(_ entry: WakeEntry) {
        entries.append(entry)
    }

    /// Read-only snapshot of current entries, for assertions.
    func snapshotEntries() -> [WakeEntry] {
        entries
    }
    #endif
}

// MARK: - Schedule expansion

extension WakeJournal {
    /// Computes the next datetime matching `wake` HH:MM, considering optional
    /// weekday recurrence. If `weekdays` is empty, returns just the next occurrence.
    /// If non-empty, returns up to 7 upcoming dates (one per occurrence in the
    /// next 14 days that matches the schedule).
    nonisolated static func upcomingWakes(
        wakeHour: Int,
        wakeMinute: Int,
        weekdays: Set<Locale.Weekday>,
        from now: Date = Date()
    ) -> [Date] {
        let cal = Calendar.current

        if weekdays.isEmpty {
            return [nextOccurrence(hour: wakeHour, minute: wakeMinute, after: now)]
        }

        let allowedCalendarWeekdays = Set(weekdays.map(calendarWeekday))
        var result: [Date] = []
        for offset in 0..<14 {
            guard let day = cal.date(byAdding: .day, value: offset, to: now) else { continue }
            let weekday = cal.component(.weekday, from: day)
            guard allowedCalendarWeekdays.contains(weekday) else { continue }
            guard let candidate = cal.date(
                bySettingHour: wakeHour,
                minute: wakeMinute,
                second: 0,
                of: day
            ) else { continue }
            if candidate > now {
                result.append(candidate)
                if result.count >= 7 { break }
            }
        }
        return result
    }

    nonisolated private static func nextOccurrence(hour: Int, minute: Int, after now: Date) -> Date {
        let cal = Calendar.current
        let candidate = cal.date(bySettingHour: hour, minute: minute, second: 0, of: now) ?? now
        return candidate > now
            ? candidate
            : (cal.date(byAdding: .day, value: 1, to: candidate) ?? candidate)
    }

    nonisolated private static func calendarWeekday(_ d: Locale.Weekday) -> Int {
        switch d {
        case .sunday: return 1
        case .monday: return 2
        case .tuesday: return 3
        case .wednesday: return 4
        case .thursday: return 5
        case .friday: return 6
        case .saturday: return 7
        @unknown default: return 1
        }
    }
}
