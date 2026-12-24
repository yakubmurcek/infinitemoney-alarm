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

@MainActor
struct ChallengeStoreTests {
    /// Records which mornings were asked to ring.
    private final class Alarms: @unchecked Sendable { var keep: Set<Date> = []; var fails = false }

    private let person = Person(id: "satya_nadella", name: "Satya Nadella", role: "CEO", wakeTime: "05:30", sleepTime: "22:30", notes: "", source: nil, dynamicOffsetMinutes: nil)

    private func make(_ backend: StubChallengeBackend, defaults: UserDefaults? = nil, alarms: Alarms = Alarms()) -> ChallengeStore {
        ChallengeStore(backend: backend, defaults: defaults ?? UserDefaults(suiteName: UUID().uuidString)!) { _, _, keep in
            if alarms.fails { throw AlarmServiceError.notAuthorized }
            alarms.keep = keep
        }
    }

    /// 04:00 today in the phone's own zone, so the first morning is today.
    private var early: Date { ChallengeDay(Date(), in: .current).date(hour: 4, minute: 0, in: .current) }
    private func morning(_ minute: Int) -> Date { ChallengeDay(early, in: .current).date(hour: 5, minute: minute, in: .current) }

    @Test func creatingSetsSevenAlarmsAndATapCancelsTodays() async throws {
        let alarms = Alarms()
        let backend = StubChallengeBackend(withFriends: false)
        let store = make(backend, alarms: alarms)
        try await store.create(person: person, stake: " Buys breakfast ", name: " Jakub ", now: early)
        #expect(alarms.keep.count == 7)
        #expect(store.me?.name == "Jakub")
        #expect(store.challenge?.stake == "Buys breakfast")

        #expect(await store.tapUp(now: early) == false)
        #expect(await store.tapUp(now: morning(20)))
        #expect(alarms.keep.count == 6)
        #expect(await store.tapUp(now: morning(21)) == false)
        let stored = try await backend.members(code: store.challenge!.code)
        #expect(stored.first?.taps.count == 1)
    }

    @Test func openingTheAppWhileItRingsKeepsTheAlarm() async throws {
        let alarms = Alarms()
        let store = make(StubChallengeBackend(withFriends: false), alarms: alarms)
        try await store.create(person: person, stake: "", name: "Jakub", now: early)
        await store.scheduleAlarms(now: morning(31))
        #expect(alarms.keep.contains(morning(30)))
    }

    @Test func theBoardOpensOnlyWhileARungAlarmWaitsForItsTap() async throws {
        let store = make(StubChallengeBackend(withFriends: false))
        #expect(!store.isTapDue(at: morning(31)))
        try await store.create(person: person, stake: "", name: "Jakub", now: early)
        #expect(!store.isTapDue(at: morning(20)), "the window is open, but nothing rang yet")
        #expect(store.isTapDue(at: morning(31)))
        #expect(!store.isTapDue(at: morning(45)), "too late to tap")
        #expect(await store.tapUp(now: morning(32)))
        #expect(!store.isTapDue(at: morning(33)))
    }

    @Test func anOfflineTapIsKeptAndSentLater() async throws {
        let backend = StubChallengeBackend(withFriends: false)
        let defaults = UserDefaults(suiteName: UUID().uuidString)!
        let store = make(backend, defaults: defaults)
        try await store.create(person: person, stake: "", name: "Jakub", now: early)
        let code = store.challenge!.code
        await backend.setOffline(true)
        #expect(await store.tapUp(now: morning(31)))
        #expect(store.needsSync && store.refreshError == .offline)

        // The app is killed and opened again online.
        await backend.setOffline(false)
        let reopened = make(backend, defaults: defaults)
        #expect(reopened.me?.taps.count == 1)
        await reopened.refresh(now: morning(50))
        #expect(!reopened.needsSync)
        #expect(try await backend.members(code: code).first?.taps.count == 1)
    }

    @Test func leavingOfflineStopsTheAlarmsAndDeletesLater() async throws {
        let backend = StubChallengeBackend(withFriends: false)
        let alarms = Alarms()
        let store = make(backend, alarms: alarms)
        try await store.create(person: person, stake: "", name: "Jakub", now: early)
        let code = store.challenge!.code
        await backend.setOffline(true)
        #expect(try await store.leave() == false)
        #expect(store.challenge == nil && alarms.keep.isEmpty)
        await backend.setOffline(false)
        #expect(try await backend.members(code: code).count == 1)
        await store.refresh()
        #expect(try await backend.members(code: code).isEmpty)
        #expect(store.pendingDeletes.isEmpty)
    }

    @Test func anAlarmThatWontCancelKeepsTheChallenge() async throws {
        let alarms = Alarms()
        let store = make(StubChallengeBackend(withFriends: false), alarms: alarms)
        try await store.create(person: person, stake: "", name: "Jakub", now: early)
        alarms.fails = true
        await #expect(throws: AlarmServiceError.notAuthorized) { try await store.leave() }
        #expect(store.challenge != nil)
    }

    @Test func leavingDuringATapDoesNotBringTheRecordBack() async throws {
        let backend = StubChallengeBackend(withFriends: false)
        let store = make(backend)
        try await store.create(person: person, stake: "", name: "Jakub", now: early)
        let code = store.challenge!.code
        async let tap = store.tapUp(now: morning(20))
        async let left = store.leave()
        _ = await tap
        _ = try await left
        #expect(try await backend.members(code: code).isEmpty)
    }

    @Test func theLoserCantWipeAFinishedResult() async throws {
        let backend = StubChallengeBackend()
        let store = make(backend)
        try await store.create(person: person, stake: "", name: "Jakub", now: early)
        let code = store.challenge!.code
        let after = early.addingTimeInterval(9 * 86400)
        try await backend.remove(memberID: "tom", code: code)
        await store.refresh(now: after)
        #expect(store.members.contains { $0.id == "tom" })

        await store.finish(now: after)
        #expect(store.challenge == nil)
        await store.refresh(now: after.addingTimeInterval(13 * 86400))
        #expect(try await backend.members(code: code).contains { $0.id == "me" })
        await store.refresh(now: after.addingTimeInterval(15 * 86400))
        #expect(try await !backend.members(code: code).contains { $0.id == "me" })
    }

    @Test func deniedAlarmsAreSaidOutLoud() async throws {
        let alarms = Alarms()
        alarms.fails = true
        let store = make(StubChallengeBackend(withFriends: false), alarms: alarms)
        try await store.create(person: person, stake: "", name: "Jakub", now: early)
        #expect(store.alarmProblem == AlarmServiceError.notAuthorized.errorDescription)
    }

    @Test func anUnknownCodeIsRefused() async {
        await #expect(throws: ChallengeError.notFound) { _ = try await make(StubChallengeBackend()).preview(code: "ZZZ999") }
    }
}
