import Foundation
import Testing
@testable import SleepLikeCEO

private let prague = TimeZone(identifier: "Europe/Prague")!
private let newYork = TimeZone(identifier: "America/New_York")!

private func at(_ day: Int, _ hour: Int, _ minute: Int, _ zone: TimeZone = prague) -> Date {
    ChallengeDay(year: 2026, month: 12, day: day).date(hour: hour, minute: minute, in: zone)
}

/// 05:30, 24 to 30 December.
private let challenge = WakeChallenge(
    code: "ABC234", personID: "satya_nadella", hour: 5, minute: 30, stake: "Buys breakfast",
    firstDay: ChallengeDay(year: 2026, month: 12, day: 24)
)

private func member(_ name: String = "Eva", zone: TimeZone = prague, from day: Int = 24, taps: [Int] = []) -> ChallengeMember {
    ChallengeMember(
        id: name, name: name, timeZoneID: zone.identifier, firstDay: ChallengeDay(year: 2026, month: 12, day: day),
        taps: Dictionary(uniqueKeysWithValues: taps.map { (ChallengeDay(year: 2026, month: 12, day: $0).key, at($0, 5, 31, zone)) })
    )
}

struct WakeChallengeRules {
    private let day = ChallengeDay(year: 2026, month: 12, day: 24)

    @Test func aMissingTapTurnsIntoNGMIWhenTheWindowCloses() {
        let eva = member()
        #expect(eva.morning(day, of: challenge, at: at(24, 4, 59)) == .ahead)
        #expect(eva.morning(day, of: challenge, at: at(24, 5, 0)) == .waiting)
        #expect(eva.morning(day, of: challenge, at: at(24, 5, 40)) == .waiting)
        #expect(eva.morning(day, of: challenge, at: at(24, 5, 41)) == .ngmi)
        #expect(member(taps: [24]).morning(day, of: challenge, at: at(24, 9, 0)) == .up(at(24, 5, 31)))
    }

    @Test func eachFriendIsJudgedInTheirOwnTimeZone() {
        let now = at(24, 6, 0) // midnight in New York
        #expect(member(zone: prague).morning(day, of: challenge, at: now) == .ngmi)
        #expect(member(zone: newYork).morning(day, of: challenge, at: now) == .ahead)
    }

    @Test func joiningLateSkipsTheMorningsBefore() {
        #expect(challenge.firstDay(joiningAt: at(25, 5, 29), in: prague)?.day == 25)
        #expect(challenge.firstDay(joiningAt: at(25, 5, 30), in: prague)?.day == 26)
        #expect(challenge.firstDay(joiningAt: at(30, 5, 30), in: prague) == nil)
        let late = member(from: 26)
        #expect(late.morning(day, of: challenge, at: at(26, 9, 0)) == .notIn)
        #expect(late.missed(of: challenge, at: at(26, 9, 0)) == 1)
    }

    @Test func aNewChallengeStartsAtTheNextWakeTime() {
        #expect(WakeChallenge.firstDay(hour: 5, minute: 30, createdAt: at(23, 22, 0), in: prague).day == 24)
        #expect(WakeChallenge.firstDay(hour: 5, minute: 30, createdAt: at(24, 1, 0), in: prague).day == 24)
    }

    @Test func daysCrossTheYearEnd() {
        #expect(ChallengeDay(year: 2026, month: 12, day: 31).adding(1).key == "2027-01-01")
        #expect(ChallengeDay(key: "2027-01-01") == ChallengeDay(year: 2027, month: 1, day: 1))
        #expect(ChallengeDay(key: "nonsense") == nil)
    }

    @Test func theResultWaitsForTheLastTimeZone() {
        let all = Array(24...30)
        let eva = member("Eva", taps: all)
        let tom = member("Tom", zone: newYork, taps: Array(all.dropFirst(2)))
        #expect(ChallengeResult.of(challenge, members: [eva, tom], at: at(30, 6, 0)) == nil)
        #expect(ChallengeResult.of(challenge, members: [eva, tom], at: at(30, 12, 0)) == .owes(["Tom"]))
        #expect(ChallengeResult.of(challenge, members: [eva], at: at(30, 12, 0)) == .everyoneMadeIt)
    }

    @Test func codesSurviveTyping() {
        #expect(WakeChallenge.normalizedCode(" abc-234 ") == "ABC234")
        #expect(WakeChallenge.normalizedCode("ABC23") == nil)
        #expect(WakeChallenge.normalizedCode("ABC10O") == nil)
        #expect(WakeChallenge.normalizedCode(WakeChallenge.makeCode()) != nil)
    }
}
