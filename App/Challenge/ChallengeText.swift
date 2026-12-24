import Foundation

enum ChallengeText {
    static let appLink = "https://apps.apple.com/app/id6817108927"

    static func invite(_ challenge: WakeChallenge) -> String {
        let stake = challenge.stake.isEmpty ? "" : " At stake: \(challenge.stake)."
        return "I bet you can't wake up at \(Clock.spoken(challenge.timeText)) for 7 mornings.\(stake) Get Sleep Like CEO and enter code \(challenge.code): \(appLink)"
    }

    static func outOfDate(_ error: ChallengeError, needsSync: Bool) -> String {
        if error == .noICloud || error == .otherAccount { return error.errorDescription ?? "" }
        return needsSync
            ? "Your tap is saved and goes out when you're back online."
            : "Can't reach your friends right now. This may be out of date."
    }

    /// In the friend's own zone: up at 5:31 in New York is 5:31, wherever you read it.
    static func badge(_ morning: ChallengeMember.Morning, in zone: TimeZone) -> String {
        switch morning {
        case .up(let at): "Up \(at.formatted(Date.FormatStyle(date: .omitted, time: .shortened, timeZone: zone)))"
        case .ngmi: "NGMI"
        case .waiting: "Not up yet"
        case .ahead, .notIn: "Ready"
        }
    }

    static func spokenBadge(_ morning: ChallengeMember.Morning, in zone: TimeZone) -> String {
        morning == .ngmi ? "not gonna make it" : badge(morning, in: zone)
    }

    static func dayLabel(_ challenge: WakeChallenge, me: ChallengeMember, now: Date) -> String {
        if challenge.isOver(at: now, in: me.timeZone) { return "FINISHED" }
        let today = ChallengeDay(now, in: me.timeZone)
        guard let index = challenge.days.firstIndex(of: today) else { return "STARTS TOMORROW" }
        return "DAY \(index + 1) OF \(WakeChallenge.length)"
    }

    static func status(_ challenge: WakeChallenge, me: ChallengeMember, now: Date) -> String {
        let today = ChallengeDay(now, in: me.timeZone)
        let wake = Clock.spoken(challenge.timeText)
        let next = challenge.days.first { me.morning($0, of: challenge, at: now) == .ahead }
        // Past midnight, or before the first morning: only the next alarm matters.
        if let next, next == today || me.latest(of: challenge, at: now) == .ahead {
            return "Next: \(wake) \(next == today ? "today" : "tomorrow"). You can tap in from 30 minutes before."
        }
        if case .up = me.latest(of: challenge, at: now) {
            return next == nil ? "You made it. That was the last morning." : "You made it. Same time tomorrow."
        }
        return next == nil ? "NGMI on the last morning." : "NGMI today. Everyone can see it. Tomorrow counts again."
    }

    static func result(_ result: ChallengeResult, stake: String) -> String {
        switch result {
        case .everyoneMadeIt: return "Everyone made all 7. Nobody owes anything."
        case .owes(let names):
            let who = names.formatted(.list(type: .and))
            return stake.isEmpty ? "\(who) missed the most mornings." : "\(who) missed the most mornings. At stake: \(stake)."
        }
    }
}
