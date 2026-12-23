import Foundation
import Observation
import os

private let challengeLog = Logger(subsystem: "com.infinitemoney.sleeplikeceo", category: "challenge")

/// The one challenge this phone is in, its board, and the taps still to send.
@MainActor
@Observable
final class ChallengeStore {
    #if DEBUG
    static let shared = ProcessInfo.processInfo.arguments.contains("-StubChallenges")
        ? ChallengeStore.demo()
        : ChallengeStore(backend: CloudKitChallengeBackend())
    #else
    static let shared = ChallengeStore(backend: CloudKitChallengeBackend())
    #endif

    private struct Saved: Codable {
        var challenge: WakeChallenge
        var me: ChallengeMember
        var others: [ChallengeMember]
        /// My record has a tap the server hasn't confirmed.
        var needsSync: Bool
    }

    /// (challenge, every morning of it, the mornings that should ring)
    typealias SetAlarms = @Sendable (WakeChallenge, [Date], Set<Date>) async throws -> Void

    static let savedKey = "sleeplikeceo.challenge.current"
    static let nameKey = "sleeplikeceo.challenge.name"

    private var saved: Saved?
    /// Set when the alarms couldn't be scheduled: the bet is on, but nothing rings.
    private(set) var alarmProblem: String?
    private(set) var refreshFailed = false

    private let backend: ChallengeBackend
    private let defaults: UserDefaults
    private let setAlarms: SetAlarms

    init(
        backend: ChallengeBackend,
        defaults: UserDefaults = .standard,
        setAlarms: @escaping SetAlarms = { try await AlarmService.shared.setChallengeAlarms(for: $0, all: $1, keep: $2) }
    ) {
        self.backend = backend
        self.defaults = defaults
        self.setAlarms = setAlarms
        saved = defaults.data(forKey: Self.savedKey).flatMap { try? JSONDecoder().decode(Saved.self, from: $0) }
    }

    var challenge: WakeChallenge? { saved?.challenge }
    var me: ChallengeMember? { saved?.me }
    /// Me first, then friends by name, so rows don't jump on a refresh.
    var members: [ChallengeMember] {
        guard let saved else { return [] }
        return [saved.me] + saved.others.sorted { ($0.name, $0.id) < ($1.name, $1.id) }
    }
    var needsSync: Bool { saved?.needsSync ?? false }
    var savedName: String { defaults.string(forKey: Self.nameKey) ?? "" }

    /// The morning a tap would count for right now; `nil` when the window is
    /// shut or the tap is already in.
    func dayToTap(at now: Date = Date()) -> ChallengeDay? {
        guard let saved, let day = saved.challenge.openDay(at: now, in: saved.me.timeZone),
              saved.me.morning(day, of: saved.challenge, at: now) == .waiting else { return nil }
        return day
    }

    // MARK: Starting and joining

    func create(person: Person, stake: String, name: String, now: Date = Date()) async throws {
        let userID = try await backend.userID()
        let wake = person.resolvedWake(now: now)
        let zone = TimeZone.current
        for attempt in 1...3 {
            let challenge = WakeChallenge(
                code: WakeChallenge.makeCode(),
                personID: person.id,
                hour: wake.hour,
                minute: wake.minute,
                stake: String(stake.trimmingCharacters(in: .whitespacesAndNewlines).prefix(WakeChallenge.maxStake)),
                firstDay: WakeChallenge.firstDay(hour: wake.hour, minute: wake.minute, createdAt: now, in: zone)
            )
            do {
                try await backend.create(challenge)
            } catch ChallengeError.codeTaken where attempt < 3 {
                continue
            }
            try await enter(challenge, userID: userID, name: name, now: now)
            return
        }
    }

    /// Looks a code up without joining, so people see what they agree to.
    func preview(code: String, now: Date = Date()) async throws -> (WakeChallenge, [ChallengeMember]) {
        let challenge = try await backend.challenge(code: code)
        guard challenge.firstDay(joiningAt: now, in: .current) != nil else { throw ChallengeError.over }
        return (challenge, try await backend.members(code: code))
    }

    func join(_ challenge: WakeChallenge, name: String, now: Date = Date()) async throws {
        try await enter(challenge, userID: try await backend.userID(), name: name, now: now)
    }

    private func enter(_ challenge: WakeChallenge, userID: String, name: String, now: Date) async throws {
        let zone = TimeZone.current
        guard let firstDay = challenge.firstDay(joiningAt: now, in: zone) else { throw ChallengeError.over }
        let name = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(WakeChallenge.maxName))
        let member = ChallengeMember(id: userID, name: name, timeZoneID: zone.identifier, firstDay: firstDay)
        let stored = try await backend.save(member, code: challenge.code)
        defaults.set(name, forKey: Self.nameKey)
        saved = Saved(challenge: challenge, me: stored, others: [], needsSync: false)
        persist()
        await scheduleAlarms(now: now)
        await refresh(now: now)
    }

    // MARK: Mornings

    /// Counts at once on this phone, then goes to friends. A tap made offline
    /// is kept and sent by the next refresh.
    @discardableResult
    func tapUp(now: Date = Date()) async -> Bool {
        guard let day = dayToTap(at: now) else { return false }
        saved?.me.taps[day.key] = now
        saved?.needsSync = true
        persist()
        // Up before the alarm: today's shouldn't ring any more.
        await scheduleAlarms(now: now)
        await refresh(now: now)
        return true
    }

    func refresh(now: Date = Date()) async {
        guard let before = saved else { return }
        let code = before.challenge.code
        do {
            if before.needsSync {
                let stored = try await backend.save(before.me, code: code)
                // Another tap or a leave may have happened during the upload.
                guard let current = saved, current.challenge.code == code else { return }
                saved?.needsSync = current.me.taps != before.me.taps
                saved?.me = current.me.merging(stored)
                persist()
            }
            let all = try await backend.members(code: code)
            guard let current = saved, current.challenge.code == code else { return }
            // The query index can trail a save by a few seconds, so my own row
            // is always the local one with the server's taps added.
            if let mine = all.first(where: { $0.id == current.me.id }) { saved?.me = current.me.merging(mine) }
            saved?.others = all.filter { $0.id != current.me.id }
            persist()
            refreshFailed = false
        } catch {
            refreshFailed = true
            challengeLog.warning("refresh failed: \(String(describing: error), privacy: .public)")
        }
    }

    /// The bet's alarms: every morning of mine still ahead. Also run when the
    /// app opens, which repairs them after the permission was switched on.
    func scheduleAlarms(now: Date = Date()) async {
        guard let saved else { return }
        let zone = saved.me.timeZone
        // A window still open keeps its alarm: opening the app must not
        // silence it, only the tap does.
        let ringing = saved.challenge.days
            .filter { $0 >= saved.me.firstDay && saved.me.taps[$0.key] == nil }
            .filter { saved.challenge.window(on: $0, in: zone).upperBound > now }
            .map { saved.challenge.wake(on: $0, in: zone) }
        do {
            try await setAlarms(saved.challenge, mornings(saved), Set(ringing))
            alarmProblem = nil
        } catch {
            alarmProblem = (error as? LocalizedError)?.errorDescription ?? "The alarm couldn't be set. Try again in a moment."
        }
    }

    private func mornings(_ saved: Saved) -> [Date] {
        saved.challenge.days.map { saved.challenge.wake(on: $0, in: saved.me.timeZone) }
    }

    // MARK: Leaving

    /// Deletes my name and taps from the group. Fails loudly: "left" must mean
    /// the data is gone.
    func leave() async throws {
        guard let saved else { return }
        try await backend.remove(memberID: saved.me.id, code: saved.challenge.code)
        do {
            try await setAlarms(saved.challenge, mornings(saved), [])
        } catch {
            challengeLog.error("challenge alarms not cancelled: \(String(describing: error), privacy: .public)")
        }
        self.saved = nil
        alarmProblem = nil
        persist()
    }

    private func persist() {
        defaults.set(saved.flatMap { try? JSONEncoder().encode($0) }, forKey: Self.savedKey)
    }
}

#if DEBUG
extension ChallengeStore {
    /// `-StubChallenges`, optionally with `-ChallengeDemo open|missed|done`: a
    /// challenge already running, placed around the current time.
    static func demo(now: Date = Date()) -> ChallengeStore {
        UserDefaults.standard.removeObject(forKey: savedKey)
        let arguments = ProcessInfo.processInfo.arguments
        guard let flag = arguments.firstIndex(of: "-ChallengeDemo"), arguments.indices.contains(flag + 1) else {
            return ChallengeStore(backend: StubChallengeBackend())
        }
        return demo(state: arguments[flag + 1], now: now)
    }

    static func demo(state: String, now: Date) -> ChallengeStore {
        let zone = TimeZone.current
        let wake = now.addingTimeInterval(state == "missed" ? -20 * 60 : 5 * 60)
        let clock = Calendar.current.dateComponents([.hour, .minute], from: wake)
        let challenge = WakeChallenge(
            code: "DEMQ24", personID: "satya_nadella", hour: clock.hour!, minute: clock.minute!,
            stake: "Loser buys breakfast", firstDay: ChallengeDay(wake, in: zone).adding(state == "done" ? -8 : -3)
        )
        func member(_ id: String, _ name: String, missing: Set<Int>) -> ChallengeMember {
            let taps = challenge.days.enumerated().filter { !missing.contains($0.offset) }.map { ($0.element.key, challenge.wake(on: $0.element, in: zone).addingTimeInterval(-60)) }
            return ChallengeMember(id: id, name: name, timeZoneID: zone.identifier, firstDay: challenge.firstDay,
                                   taps: Dictionary(uniqueKeysWithValues: taps.filter { state == "done" || $0.1 < now.addingTimeInterval(5 * 60) }))
        }
        let running = state == "done"
        let me = member("me", "Jakub", missing: running ? [1] : [3])
        let friends = [member("eva", "Eva", missing: []), member("tom", "Tom", missing: running ? [1, 4] : [1, 3])]
        let store = ChallengeStore(backend: StubChallengeBackend(challenge: challenge, members: [me] + friends))
        store.saved = Saved(challenge: challenge, me: me, others: friends, needsSync: false)
        return store
    }
}
#endif
