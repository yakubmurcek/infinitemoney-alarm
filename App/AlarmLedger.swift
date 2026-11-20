import Foundation
import StoreKit
import UIKit

/// What the app knows about its own alarms between launches. AlarmKit doesn't
/// tell the app when an alarm rang or was stopped while it wasn't running, so
/// the ledger keeps each scheduled ring and, at launch, works out which ones
/// have passed: `alarm_rang`, and `woke_on_time` when the app is opened within
/// an hour after the ring. The second on-time morning asks for a rating.
enum AlarmLedger {
    struct Entry: Codable, Equatable {
        let personID: String
        let hour: Int
        let minute: Int
        let repeats: Bool
        /// The next ring not yet accounted for.
        var nextRing: Date
    }

    static let onTimeWindow: TimeInterval = 60 * 60
    static let wakesBeforeRating = 2

    private static let key = "sleeplikeceo.ledger.entries"
    private static let winsKey = "sleeplikeceo.ledger.onTimeWakes"
    private static let ratedKey = "sleeplikeceo.ledger.ratingAsked"

    static func entries(_ defaults: UserDefaults = .standard) -> [Entry] {
        guard let data = defaults.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([Entry].self, from: data)) ?? []
    }

    private static func save(_ entries: [Entry], _ defaults: UserDefaults) {
        defaults.set(try? JSONEncoder().encode(entries), forKey: key)
    }

    static func recordScheduled(person: Person, wake: ResolvedWake, repeats: Bool, now: Date = Date(), defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        guard let ring = nextOccurrence(hour: wake.hour, minute: wake.minute, after: now, calendar: calendar) else { return }
        var all = entries(defaults).filter { $0.personID != person.id }
        all.append(Entry(personID: person.id, hour: wake.hour, minute: wake.minute, repeats: repeats, nextRing: ring))
        save(all, defaults)
    }

    static func recordRemoved(personID: String, defaults: UserDefaults = .standard) {
        save(entries(defaults).filter { $0.personID != personID }, defaults)
    }

    struct Ring: Equatable {
        let personID: String
        let at: Date
        let onTime: Bool
    }

    /// Rings that passed since the last launch. One-shot entries are dropped
    /// once they ring; daily ones move on to their next ring.
    static func collectRings(now: Date = Date(), defaults: UserDefaults = .standard, calendar: Calendar = .current) -> [Ring] {
        var rings: [Ring] = []
        var kept: [Entry] = []
        for var entry in entries(defaults) {
            var latest: Date?
            while entry.nextRing <= now {
                latest = entry.nextRing
                rings.append(Ring(personID: entry.personID, at: entry.nextRing, onTime: false))
                guard entry.repeats,
                      let next = nextOccurrence(hour: entry.hour, minute: entry.minute, after: entry.nextRing, calendar: calendar) else { break }
                entry.nextRing = next
                if rings.count > 400 { break }
            }
            if let latest, now.timeIntervalSince(latest) <= onTimeWindow, let i = rings.lastIndex(where: { $0.personID == entry.personID }) {
                rings[i] = Ring(personID: entry.personID, at: latest, onTime: true)
            }
            if entry.nextRing > now { kept.append(entry) }
        }
        save(kept, defaults)
        return rings
    }

    static func nextOccurrence(hour: Int, minute: Int, after date: Date, calendar: Calendar = .current) -> Date? {
        calendar.nextDate(after: date, matching: DateComponents(hour: hour, minute: minute), matchingPolicy: .nextTime)
    }

    /// Run at each launch and when the app comes back to the foreground.
    @MainActor
    static func reconcileAtLaunch(now: Date = Date(), defaults: UserDefaults = .standard) {
        let rings = collectRings(now: now, defaults: defaults)
        // Only the newest few go to analytics: a daily alarm left alone for
        // a month would otherwise send thirty events at once.
        for ring in rings.suffix(3) {
            Analytics.track(.alarmRang, ["person": ring.personID, "minutes_ago": Int(now.timeIntervalSince(ring.at) / 60)])
        }
        let wins = rings.filter(\.onTime)
        guard !wins.isEmpty else { return }
        let total = defaults.integer(forKey: winsKey) + wins.count
        defaults.set(total, forKey: winsKey)
        for win in wins {
            Analytics.track(.wokeOnTime, ["person": win.personID, "count": total])
        }
        if total >= wakesBeforeRating, !defaults.bool(forKey: ratedKey) {
            defaults.set(true, forKey: ratedKey)
            requestRating()
        }
    }

    @MainActor
    private static func requestRating() {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }) else { return }
        Analytics.track(.ratingPromptShown)
        AppStore.requestReview(in: scene)
    }
}
