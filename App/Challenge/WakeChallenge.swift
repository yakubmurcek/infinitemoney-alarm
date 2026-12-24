import Foundation

/// A wake-up bet between friends: one wake time, seven mornings. Everyone who
/// joined taps "I'm up" each morning; no tap in time reads NGMI to the group.
///
/// Pure rules, no UI, no network. A missed morning is never stored anywhere:
/// each phone derives it from a tap that isn't there, so it still shows when
/// the sleeper's phone is off. See docs/wake-challenge.md.
struct WakeChallenge: Codable, Equatable, Sendable {
    static let length = 7
    /// The tap counts from this long before the wake time…
    static let opensBefore: TimeInterval = 30 * 60
    /// …until this long after it.
    static let closesAfter: TimeInterval = 10 * 60
    static let maxStake = 60
    static let maxName = 20

    let code: String
    let personID: String
    let hour: Int
    let minute: Int
    /// What the loser owes, in the group's own words. Never money handled by the app.
    let stake: String
    let firstDay: ChallengeDay

    var days: [ChallengeDay] { (0..<Self.length).map { firstDay.adding($0) } }

    var timeText: String { String(format: "%02d:%02d", hour, minute) }

    func wake(on day: ChallengeDay, in zone: TimeZone) -> Date {
        day.date(hour: hour, minute: minute, in: zone)
    }

    /// The span in which a tap counts for `day`.
    func window(on day: ChallengeDay, in zone: TimeZone) -> ClosedRange<Date> {
        let wake = wake(on: day, in: zone)
        return wake.addingTimeInterval(-Self.opensBefore)...wake.addingTimeInterval(Self.closesAfter)
    }

    /// The day whose window is open right now, if any.
    func openDay(at now: Date, in zone: TimeZone) -> ChallengeDay? {
        days.first { window(on: $0, in: zone).contains(now) }
    }

    /// First morning someone joining now can still make: its alarm has yet to
    /// ring. `nil` once the last alarm has rung.
    func firstDay(joiningAt now: Date, in zone: TimeZone) -> ChallengeDay? {
        days.first { wake(on: $0, in: zone) > now }
    }

    func isOver(at now: Date, in zone: TimeZone) -> Bool {
        guard let last = days.last else { return true }
        return now > window(on: last, in: zone).upperBound
    }

    /// The next morning with this wake time, for a challenge created now.
    static func firstDay(hour: Int, minute: Int, createdAt now: Date, in zone: TimeZone) -> ChallengeDay {
        let today = ChallengeDay(now, in: zone)
        return today.date(hour: hour, minute: minute, in: zone) > now ? today : today.adding(1)
    }

    // MARK: Codes

    /// No 0/O, 1/I/L: codes get read out loud and typed by hand.
    static let codeAlphabet = Array("ABCDEFGHJKMNPQRSTUVWXYZ23456789")
    static let codeLength = 6

    static func makeCode() -> String {
        var generator = SystemRandomNumberGenerator()
        return String((0..<codeLength).map { _ in codeAlphabet.randomElement(using: &generator)! })
    }

    /// What someone typed or pasted, as a code; `nil` when it can't be one.
    static func normalizedCode(_ text: String) -> String? {
        let code = text.uppercased().filter { !$0.isWhitespace && $0 != "-" }
        guard code.count == codeLength, code.allSatisfy(codeAlphabet.contains) else { return nil }
        return code
    }
}

/// A calendar day with no time zone: "24 December" is the same challenge day
/// for a friend in Prague and one in New York.
struct ChallengeDay: Codable, Hashable, Comparable, Sendable {
    let year: Int
    let month: Int
    let day: Int

    init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    init(_ date: Date, in zone: TimeZone) {
        let parts = Self.calendar(zone).dateComponents([.year, .month, .day], from: date)
        self.init(year: parts.year!, month: parts.month!, day: parts.day!)
    }

    /// "2026-12-24", the stored form.
    init?(key: String) {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, (1...12).contains(parts[1]), (1...31).contains(parts[2]) else { return nil }
        self.init(year: parts[0], month: parts[1], day: parts[2])
    }

    var key: String { String(format: "%04d-%02d-%02d", year, month, day) }

    func adding(_ count: Int) -> ChallengeDay {
        let utc = TimeZone(identifier: "UTC")!
        let noon = date(hour: 12, minute: 0, in: utc)
        return ChallengeDay(Self.calendar(utc).date(byAdding: .day, value: count, to: noon)!, in: utc)
    }

    func date(hour: Int, minute: Int, in zone: TimeZone) -> Date {
        Self.calendar(zone).date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    static func < (a: ChallengeDay, b: ChallengeDay) -> Bool {
        (a.year, a.month, a.day) < (b.year, b.month, b.day)
    }

    private static func calendar(_ zone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        return calendar
    }
}

/// One friend in the challenge, with the mornings they tapped.
struct ChallengeMember: Codable, Equatable, Identifiable, Sendable {
    let id: String
    let name: String
    /// Fixed when they joined, like their alarms: their mornings are counted
    /// there even if they travel.
    let timeZoneID: String
    let firstDay: ChallengeDay
    /// Day key to the moment they tapped.
    var taps: [String: Date] = [:]

    var timeZone: TimeZone { TimeZone(identifier: timeZoneID) ?? .current }

    enum Morning: Equatable {
        /// Before they joined.
        case notIn
        case ahead
        /// The window is open and they haven't tapped yet.
        case waiting
        case up(Date)
        case ngmi
    }

    func morning(_ day: ChallengeDay, of challenge: WakeChallenge, at now: Date) -> Morning {
        if let tap = taps[day.key] { return .up(tap) }
        guard day >= firstDay else { return .notIn }
        let window = challenge.window(on: day, in: timeZone)
        if now < window.lowerBound { return .ahead }
        return now <= window.upperBound ? .waiting : .ngmi
    }

    /// The latest morning that has started for them: what the board says next
    /// to their name.
    func latest(of challenge: WakeChallenge, at now: Date) -> Morning {
        let started = challenge.days.map { morning($0, of: challenge, at: now) }.filter { $0 != .ahead && $0 != .notIn }
        return started.last ?? .ahead
    }

    func missed(of challenge: WakeChallenge, at now: Date) -> Int {
        challenge.days.filter { morning($0, of: challenge, at: now) == .ngmi }.count
    }

    func made(of challenge: WakeChallenge) -> Int {
        challenge.days.filter { taps[$0.key] != nil }.count
    }

    /// Both sides' taps, keeping the earlier moment: a tap made offline must
    /// survive a refresh that doesn't know it yet.
    func merging(_ other: ChallengeMember) -> ChallengeMember {
        var merged = self
        merged.taps.merge(other.taps) { min($0, $1) }
        return merged
    }
}

/// How a finished challenge ended.
enum ChallengeResult: Equatable {
    /// Nobody missed a morning.
    case everyoneMadeIt
    /// Whoever missed the most owes the stake.
    case owes([String])

    /// `nil` until the last window has closed for everyone, in every zone.
    static func of(_ challenge: WakeChallenge, members: [ChallengeMember], at now: Date) -> ChallengeResult? {
        guard !members.isEmpty, members.allSatisfy({ challenge.isOver(at: now, in: $0.timeZone) }) else { return nil }
        let worst = members.map { $0.missed(of: challenge, at: now) }.max() ?? 0
        guard worst > 0 else { return .everyoneMadeIt }
        return .owes(members.filter { $0.missed(of: challenge, at: now) == worst }.map(\.name))
    }
}
