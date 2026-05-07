import Foundation
import UserNotifications
import os

private let nudgeLog = Logger(subsystem: "com.infinitemoney.sleeplikeceo", category: "nudge")

/// Schedules wind-down notifications via `UNUserNotificationCenter`.
///
/// AlarmKit handles the wake alarm; this service handles the *evening* side —
/// a one-shot nudge fired N minutes before the role model's reported sleep time.
actor NudgeService {
    static let shared = NudgeService()
    static let leadMinutes = 30

    private let center = UNUserNotificationCenter.current()
    private var cachedAuthorized = false

    /// Only the granted result is cached — a denied or errored response is
    /// re-checked on every call so a user who flips the Settings switch back
    /// on doesn't get stuck no-ops for the actor's lifetime.
    @discardableResult
    func requestAuthorization() async -> Bool {
        if cachedAuthorized { return true }
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound])
            if granted { cachedAuthorized = true }
            return granted
        } catch {
            nudgeLog.error("Notification auth failed: \(String(describing: error), privacy: .public)")
            return false
        }
    }

    func scheduleBedtimeNudge(for person: Person) async {
        guard person.sleepTime != "--:--" else { return }
        guard let triggerDate = Self.nextNudgeDate(for: person) else { return }
        guard await requestAuthorization() else { return }

        let identifier = Self.identifier(for: person)
        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        let content = UNMutableNotificationContent()
        content.title = "\(person.name) is winding down"
        content.body = "Lights out in \(Self.leadMinutes) minutes. To rise at \(person.displayWakeTime), you start now."
        content.sound = .default
        content.threadIdentifier = "bedtime-nudges"
        content.userInfo = ["personId": person.id]

        let comps = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: triggerDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        do {
            try await center.add(request)
        } catch {
            nudgeLog.error("Failed to schedule bedtime nudge: \(String(describing: error), privacy: .public)")
        }
    }

    func cancelBedtimeNudge(for person: Person) {
        center.removePendingNotificationRequests(withIdentifiers: [Self.identifier(for: person)])
    }

    /// Removes every pending bedtime nudge regardless of person. Called when the
    /// global toggle flips off, since the per-person cancel would leak nudges
    /// scheduled for other people from prior sessions.
    func cancelAllBedtimeNudges() async {
        let pending = await center.pendingNotificationRequests()
        let toCancel = pending.map(\.identifier).filter { $0.hasPrefix("bedtime-") }
        if !toCancel.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: toCancel)
        }
    }

    private static func identifier(for person: Person) -> String {
        "bedtime-\(person.id)"
    }

    /// Returns the next absolute datetime matching (sleepTime − leadMinutes).
    /// Wraps across midnight; returns the next future occurrence.
    static func nextNudgeDate(for person: Person, now: Date = Date()) -> Date? {
        let parts = person.sleepTime.split(separator: ":")
        guard parts.count == 2,
              let h = Int(parts[0]),
              let m = Int(parts[1]),
              (0...23).contains(h),
              (0...59).contains(m) else {
            return nil
        }

        var totalMinutes = h * 60 + m - leadMinutes
        if totalMinutes < 0 { totalMinutes += 24 * 60 }
        let nudgeHour = totalMinutes / 60
        let nudgeMinute = totalMinutes % 60

        let cal = Calendar.current
        guard var candidate = cal.date(
            bySettingHour: nudgeHour,
            minute: nudgeMinute,
            second: 0,
            of: now
        ) else { return nil }

        if candidate <= now {
            candidate = cal.date(byAdding: .day, value: 1, to: candidate) ?? candidate
        }
        return candidate
    }
}
