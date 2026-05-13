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
            return decoded
            #else
            return decoded.filter { $0.dynamicOffsetMinutes == nil }
            #endif
        } catch {
            personLog.error("Failed to load people.json: \(String(describing: error), privacy: .public)")
            return []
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
        let (h, m) = Self.parse(wakeTime)
        return ResolvedWake(hour: h, minute: m, display: wakeTime)
    }

    var displayWakeTime: String { resolvedWake().display }

    var wakeComponents: (hour: Int, minute: Int) {
        let r = resolvedWake()
        return (r.hour, r.minute)
    }

    /// Parses an `"HH:MM"` string into validated components. Returns `nil` if the
    /// string is malformed or contains out-of-range values. Callers that need a
    /// concrete fallback should provide one explicitly.
    static func parseHHMM(_ hhmm: String) -> (hour: Int, minute: Int)? {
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

    private static func parse(_ hhmm: String) -> (Int, Int) {
        parseHHMM(hhmm) ?? (7, 0)
    }
}
