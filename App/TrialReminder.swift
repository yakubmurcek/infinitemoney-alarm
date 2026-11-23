import Foundation
import UserNotifications

/// The "your trial ends soon" notification the paywall promises: one local
/// notification, two days before a free trial turns into a charge.
enum TrialReminder {
    static let identifier = "sleeplikeceo.trial.reminder"

    /// Asks for notification permission once, then schedules the reminder.
    @discardableResult
    static func schedule(trialDays: Int = 3, price: String? = nil, from start: Date = Date()) async -> Bool {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .badge])) ?? false
        guard granted, let fire = fireDate(trialDays: trialDays, from: start) else { return false }
        let content = UNMutableNotificationContent()
        let end = start.addingTimeInterval(TimeInterval(trialDays) * 86_400)
        let day = end.formatted(.dateTime.weekday(.wide))
        content.title = "Your free trial ends \(day)"
        content.body = price.map { "Then it's \($0). Cancel in Settings before then to pay nothing." }
            ?? "Cancel in Settings before then to pay nothing."
        // Silent on purpose: a reminder, not an alarm.
        content.sound = nil
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        )
        do { try await center.add(request); return true } catch { return false }
    }

    /// The day the paywall's timeline names (`reminderDay`), at 10:00 local
    /// time, never in the past.
    static func fireDate(trialDays: Int, from start: Date, calendar: Calendar = .current) -> Date? {
        let daysBefore = reminderDay(trialDays: trialDays) - 1
        guard let day = calendar.date(byAdding: .day, value: daysBefore, to: start),
              let fire = calendar.date(bySettingHour: 10, minute: 0, second: 0, of: day) else { return nil }
        if fire > start { return fire }
        // A 1- or 2-day trial: an hour before it would end is still a reminder.
        let end = start.addingTimeInterval(TimeInterval(trialDays) * 86_400)
        let fallback = end.addingTimeInterval(-3_600)
        return fallback > start ? fallback : nil
    }

    /// Day 2 of a 3-day trial, day 5 of a 7-day one (today is day 1).
    static func reminderDay(trialDays: Int) -> Int {
        min(max(trialDays - 2, 2), trialDays)
    }

    static func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
