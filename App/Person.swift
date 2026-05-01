import Foundation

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

extension Person {
    static func loadAll() -> [Person] {
        guard let url = Bundle.main.url(forResource: "people", withExtension: "json") else {
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([Person].self, from: data)
        } catch {
            print("Failed to load people.json: \(error)")
            return []
        }
    }

    var displayWakeTime: String {
        if let offset = dynamicOffsetMinutes {
            let target = Date().addingTimeInterval(TimeInterval(offset * 60))
            let f = DateFormatter()
            f.dateFormat = "HH:mm"
            return f.string(from: target)
        }
        return wakeTime
    }

    var wakeComponents: (hour: Int, minute: Int) {
        if let offset = dynamicOffsetMinutes {
            let target = Date().addingTimeInterval(TimeInterval(offset * 60))
            let cal = Calendar.current
            return (cal.component(.hour, from: target), cal.component(.minute, from: target))
        }
        return Self.parse(wakeTime)
    }

    private static func parse(_ hhmm: String) -> (Int, Int) {
        let parts = hhmm.split(separator: ":")
        guard parts.count == 2,
              let h = Int(parts[0]),
              let m = Int(parts[1]) else {
            return (7, 0)
        }
        return (h, m)
    }
}
