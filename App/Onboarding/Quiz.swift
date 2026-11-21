import Foundation

/// The onboarding quiz: what the person wants from earlier mornings, when
/// they wake now, the hour they want, and what gets in the way. The answers
/// pick their match on the roster and personalise the plan and the paywall.
struct QuizAnswers: Codable, Equatable {
    var goals: Set<String> = []
    var currentWake: String?
    var targetPersonID: String?
    var obstacle: String?
}

enum Quiz {
    struct Option: Identifiable, Hashable {
        let id: String
        let title: String
        var detail: String?
        var symbol: String?
        /// The title is a time range, set in SF Rounded.
        var isTime = false
    }

    static let goals: [Option] = [
        Option(id: "workout", title: "Train before work", symbol: "figure.run"),
        Option(id: "deep_work", title: "Deep work, no messages", symbol: "brain.head.profile"),
        Option(id: "side_project", title: "Build something of my own", symbol: "hammer"),
        Option(id: "read", title: "Read and think", symbol: "book"),
        Option(id: "calm", title: "A calm, unrushed start", symbol: "cup.and.saucer"),
        Option(id: "family", title: "Time with family", symbol: "house"),
    ]

    /// Short names for the plan's "your extra time" row.
    private static let goalShort: [String: String] = [
        "workout": "Training", "deep_work": "Deep work", "side_project": "Your project",
        "read": "Reading", "calm": "A calm start", "family": "Family",
    ]

    static let currentWake: [Option] = [
        Option(id: "before_6", title: "Before \(Clock.spoken("06:00"))", isTime: true),
        Option(id: "6_7", title: "\(Clock.spoken("06:00")) to \(Clock.spoken("07:00"))", isTime: true),
        Option(id: "7_8", title: "\(Clock.spoken("07:00")) to \(Clock.spoken("08:00"))", isTime: true),
        Option(id: "after_8", title: "After \(Clock.spoken("08:00"))", isTime: true),
        Option(id: "varies", title: "It changes every day"),
    ]

    static let obstacles: [Option] = [
        Option(id: "snooze", title: "I hit snooze", detail: "One more time, every time", symbol: "zzz"),
        Option(id: "late_nights", title: "I go to bed too late", detail: "The morning is lost the night before", symbol: "moon.stars"),
        Option(id: "phone", title: "My phone keeps me up", detail: "Scrolling in bed", symbol: "iphone"),
        Option(id: "no_reason", title: "No reason to get up", detail: "Nothing pulls me out of bed", symbol: "questionmark.circle"),
    ]

    /// Each distinct wake hour on the roster, with the people who keep it.
    static func targetHours(from people: [Person]) -> [(time: String, people: [Person])] {
        let real = people.filter { $0.dynamicOffsetMinutes == nil }
        var order: [String] = []
        var byTime: [String: [Person]] = [:]
        for person in Person.inWakeOrder(real) {
            if byTime[person.wakeTime] == nil { order.append(person.wakeTime) }
            byTime[person.wakeTime, default: []].append(person)
        }
        return order.map { ($0, byTime[$0] ?? []) }
    }

    /// The person the plan is built around: the one they picked, or the
    /// earliest riser after their current wake band as a gentle default.
    static func match(_ answers: QuizAnswers, people: [Person]) -> Person? {
        let real = Person.inWakeOrder(people.filter { $0.dynamicOffsetMinutes == nil })
        if let id = answers.targetPersonID, let picked = real.first(where: { $0.id == id }) {
            return picked
        }
        return real.first { $0.id == "satya_nadella" } ?? real.first
    }

    /// Minutes between bedtime and wake time for a roster entry, if both parse.
    static func sleepMinutes(for person: Person) -> Int? {
        guard let wake = Person.components(from: person.wakeTime),
              let bed = Person.components(from: person.sleepTime) else { return nil }
        let wakeMin = wake.hour * 60 + wake.minute
        let bedMin = bed.hour * 60 + bed.minute
        return (wakeMin - bedMin + 1440) % 1440
    }

    /// "+30m", "+1h", "+1h 45m": small chips.
    static func shortDuration(minutes: Int) -> String {
        let h = minutes / 60, m = minutes % 60
        if h == 0 { return "\(m)m" }
        return m == 0 ? "\(h)h" : "\(h)h \(m)m"
    }

    static func durationText(minutes: Int) -> String {
        let h = minutes / 60, m = minutes % 60
        return m == 0 ? "\(h) hours" : "\(h)h \(m)m"
    }

    /// How much earlier the target is than the middle of their current band.
    static func minutesEarlier(target: Person, currentWake: String?) -> Int? {
        let mid: Int
        switch currentWake {
        case "before_6": mid = 5 * 60 + 45
        case "6_7": mid = 6 * 60 + 30
        case "7_8": mid = 7 * 60 + 30
        case "after_8": mid = 8 * 60 + 30
        default: return nil
        }
        guard let wake = Person.components(from: target.wakeTime) else { return nil }
        let diff = mid - (wake.hour * 60 + wake.minute)
        return diff > 0 ? diff : nil
    }

    /// "Train before work · Deep work": what the extra time is for, from
    /// the first question. Nil when they skipped it.
    static func goalsLine(_ goals: Set<String>) -> String? {
        let picked = Self.goals.filter { goals.contains($0.id) }.compactMap { goalShort[$0.id] }
        guard !picked.isEmpty else { return nil }
        return picked.prefix(2).joined(separator: " · ")
    }

    /// Someone on the roster who wakes at least an hour earlier than their
    /// current band, for a plan whose pick gains them nothing.
    static func earlierSuggestion(currentWake: String?, people: [Person], excluding id: String) -> Person? {
        let real = Person.inWakeOrder(people.filter { $0.dynamicOffsetMinutes == nil && $0.id != id })
        return real.last { minutesEarlier(target: $0, currentWake: currentWake).map { $0 >= 60 } ?? false }
    }

    /// One line that answers their obstacle with what the app actually does.
    static func obstacleAnswer(_ obstacle: String?) -> String {
        switch obstacle {
        case "snooze": return "One alarm at their exact minute, through silent mode and Focus. No snooze to bargain with."
        case "late_nights": return "You get their bedtime too, so the early alarm starts the night before."
        case "phone": return "Their bedtime tells you when to put the phone down."
        case "no_reason": return "Their first hour is on the card: copy it until you have your own."
        default: return "A real alarm at their hour, and their bedtime to make it work."
        }
    }
}
