import Foundation
import os

private let personLog = Logger(subsystem: "com.infinitemoney.sleeplikeceo", category: "data")

private let hhmmFormatter: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "HH:mm"
    f.locale = Locale(identifier: "en_US_POSIX")
    return f
}()

struct Person: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let role: String
    let wakeTime: String
    let sleepTime: String
    let notes: String
    let source: String?
    let dynamicOffsetMinutes: Int?
}

struct ResolvedWake: Equatable {
    let hour: Int
    let minute: Int
    let display: String
}

extension Person {
    static func loadAll() -> [Person] {
        guard let url = Bundle.main.url(forResource: "people", withExtension: "json") else {
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode([Person].self, from: data)
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-HideTestEntry") {
                return inWakeOrder(decoded.filter { $0.dynamicOffsetMinutes == nil })
            }
            return inWakeOrder(decoded)
            #else
            return inWakeOrder(decoded.filter { $0.dynamicOffsetMinutes == nil })
            #endif
        } catch {
            personLog.error("Failed to load people.json: \(String(describing: error), privacy: .public)")
            return []
        }
    }

    /// Earliest riser first, which is how the list reads. Sorting here rather
    /// than trusting the file order, which has put a 04:00 riser below a 04:15
    /// one before. Dynamic entries have no fixed time and stay
    /// pinned on top; ties keep their file order (the sort is stable).
    static func inWakeOrder(_ people: [Person]) -> [Person] {
        people.sorted { a, b in
            switch (a.dynamicOffsetMinutes != nil, b.dynamicOffsetMinutes != nil) {
            case (true, false): return true
            case (false, true): return false
            default:
                let wa = parseHHMM(a.wakeTime), wb = parseHHMM(b.wakeTime)
                return wa.hour * 60 + wa.minute < wb.hour * 60 + wb.minute
            }
        }
    }

    /// Returns the wake time as both display string and components, computed
    /// from a single `Date()` snapshot so callers cannot drift across a minute
    /// boundary between reading the label and scheduling the alarm.
    func resolvedWake(now: Date = Date()) -> ResolvedWake {
        if let offset = dynamicOffsetMinutes {
            let target = now.addingTimeInterval(TimeInterval(offset * 60))
            let cal = Calendar.current
            let hour = cal.component(.hour, from: target)
            let minute = cal.component(.minute, from: target)
            return ResolvedWake(hour: hour, minute: minute, display: hhmmFormatter.string(from: target))
        }
        let (h, m) = Self.parseHHMM(wakeTime)
        return ResolvedWake(hour: h, minute: m, display: wakeTime)
    }

    var displayWakeTime: String { resolvedWake().display }

    var wakeComponents: (hour: Int, minute: Int) {
        let r = resolvedWake()
        return (r.hour, r.minute)
    }

    /// Single HH:MM parser for the whole app; falls back to 07:00 (a wake
    /// time) unless the caller passes a more plausible fallback for its
    /// context — sleep-time callers use 22:00.
    ///
    /// Out-of-range values take the fallback too. "25:70" parses as two
    /// integers but is not a time, and handing it to
    /// `Alarm.Schedule.Relative.Time` produces a schedule the daemon rejects —
    /// a typo in `people.json` must not become a silently failing alarm.
    static func parseHHMM(
        _ hhmm: String,
        fallback: (hour: Int, minute: Int) = (7, 0)
    ) -> (hour: Int, minute: Int) {
        components(from: hhmm) ?? fallback
    }

    /// The same parse, but `nil` instead of a fallback when the string is not a
    /// time. Anything that *displays* a derived value needs this: a profile
    /// with no sleep time must show "--", not a sleep window silently computed
    /// from the 22:00 fallback, which looks like a real measurement.
    static func components(from hhmm: String) -> (hour: Int, minute: Int)? {
        let parts = hhmm.split(separator: ":")
        guard parts.count == 2,
              let h = Int(parts[0]),
              let m = Int(parts[1]),
              (0...23).contains(h),
              (0...59).contains(m) else {
            return nil
        }
        return (h, m)
    }
}
