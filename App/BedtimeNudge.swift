import Foundation
import UserNotifications

/// An optional, silent nightly nudge half an hour before the person's
/// bedtime, offered once the first alarm is set.
enum BedtimeNudge {
    static let identifier = "sleeplikeceo.bedtime.nudge"
    static let leadMinutes = 30

    /// "23:30" for a 00:00 bedtime.
    static func nudgeTime(for person: Person) -> (hour: Int, minute: Int)? {
        guard let bed = Person.components(from: person.sleepTime) else { return nil }
        let total = (bed.hour * 60 + bed.minute - leadMinutes + 1440) % 1440
        return (total / 60, total % 60)
    }

    static func nudgeText(for person: Person) -> String? {
        nudgeTime(for: person).map { String(format: "%02d:%02d", $0.hour, $0.minute) }
    }

    /// Asks for notification permission, then repeats every night. Returns
    /// whether it is on.
    @discardableResult
    static func schedule(for person: Person) async -> Bool {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert])) ?? false
        guard granted, let time = nudgeTime(for: person) else { return false }
        let content = UNMutableNotificationContent()
        content.title = "Bedtime in \(leadMinutes) minutes"
        content.body = "In bed by \(Bedtime.spoken(person.sleepTime)) to wake at \(person.wakeTime) like \(person.name)."
        content.sound = nil
        var parts = DateComponents()
        parts.hour = time.hour
        parts.minute = time.minute
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: true)
        )
        do { try await center.add(request); return true } catch { return false }
    }

    static func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}

/// "midnight" reads better than "00:00" in a sentence.
enum Bedtime {
    static func spoken(_ hhmm: String) -> String {
        hhmm == "00:00" ? "midnight" : hhmm
    }
}
