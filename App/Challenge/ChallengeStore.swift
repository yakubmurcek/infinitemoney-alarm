import Foundation
import Observation
import os
#if canImport(UIKit)
import UIKit
#endif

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
    /// Why the board may be out of date; `nil` when the last refresh worked.
    private(set) var refreshError: ChallengeError?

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

    /// The alarm has rung and the tap is still missing: opening the app, by any
    /// way, should land on the board. Before the alarm it would only nag.
    func isTapDue(at now: Date = Date()) -> Bool {
        guard let saved, let day = dayToTap(at: now) else { return false }
        return saved.challenge.wake(on: day, in: saved.me.timeZone) <= now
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
            try await serialized { try await self.enter(challenge, userID: userID, name: name, now: now) }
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
        let userID = try await backend.userID()
        try await serialized { try await self.enter(challenge, userID: userID, name: name, now: now) }
    }

    private func enter(_ challenge: WakeChallenge, userID: String, name: String, now: Date) async throws {
        let zone = TimeZone.current
        guard let firstDay = challenge.firstDay(joiningAt: now, in: zone) else { throw ChallengeError.over }
        let name = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(WakeChallenge.maxName))
        let member = ChallengeMember(id: userID, name: name, timeZoneID: zone.identifier, firstDay: firstDay)
        // Coming back to a challenge whose delete is still queued cancels it.
        pendingDeletes.removeAll { $0.code == challenge.code }
        let stored = try await backend.save(member, code: challenge.code)
        defaults.set(name, forKey: Self.nameKey)
        saved = Saved(challenge: challenge, me: stored, others: [], needsSync: false)
        persist()
        await updateAlarms(now: now)
        await sync(now: now)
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
        // People tap, lock the phone and put it down: without this iOS can
        // suspend the app before friends hear about it.
        await withBackgroundTime {
            await self.serialized {
                // Up before the alarm: today's shouldn't ring any more.
                await self.updateAlarms(now: now)
                await self.sync(now: now)
            }
        }
        return true
    }

    func refresh(now: Date = Date()) async {
        await serialized { await self.sync(now: now) }
    }

    /// The bet's alarms: every morning of mine still ahead. Also run when the
    /// app opens, which repairs them after the permission was switched on.
    func scheduleAlarms(now: Date = Date()) async {
        await serialized { await self.updateAlarms(now: now) }
    }

    private func sync(now: Date) async {
        await sendPendingDeletes(now: now)
        guard let before = saved else { return }
        let code = before.challenge.code
        do {
            if before.needsSync {
                let stored = try await backend.save(before.me, code: code)
                // Another tap may have happened during the upload.
                guard let current = saved else { return }
                saved?.needsSync = current.me.taps != before.me.taps
                saved?.me = current.me.merging(stored)
                persist()
            }
            let all = try await backend.members(code: code)
            guard let current = saved else { return }
            // The query index can trail a save by a few seconds, so my own row
            // is always the local one with the server's taps added.
            if let mine = all.first(where: { $0.id == current.me.id }) { saved?.me = current.me.merging(mine) }
            var others = all.filter { $0.id != current.me.id }
            // Once it's over, someone deleting themselves must not change who owes.
            if ChallengeResult.of(current.challenge, members: [current.me] + current.others, at: now) != nil {
                others += current.others.filter { known in !others.contains { $0.id == known.id } }
            }
            saved?.others = others
            persist()
            refreshError = nil
        } catch {
            refreshError = error as? ChallengeError ?? .failed
            challengeLog.warning("refresh failed: \(String(describing: error), privacy: .public)")
        }
    }

    private func updateAlarms(now: Date) async {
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

    /// Leaves a running challenge: alarms off first, then my name and taps are
    /// deleted from the group. If that can't happen now (offline, signed out)
    /// it is queued and retried; returns whether it is already gone.
    /// Throws, and stays in, only when an alarm couldn't be cancelled: without
    /// the challenge nothing would know how to stop it.
    @discardableResult
    func leave() async throws -> Bool {
        try await serialized {
            guard let saved = self.saved else { return true }
            try await self.setAlarms(saved.challenge, self.mornings(saved), [])
            self.queueDelete(saved, notBefore: .distantPast)
            self.forget()
            await self.sendPendingDeletes(now: Date())
            return !self.pendingDeletes.contains { $0.code == saved.challenge.code }
        }
    }

    /// Clears a finished challenge from this phone. My row stays online for two
    /// weeks so friends still see how it ended, then it deletes itself.
    func finish(now: Date = Date()) async {
        await serialized {
            guard let saved = self.saved else { return }
            try? await self.setAlarms(saved.challenge, self.mornings(saved), [])
            self.queueDelete(saved, notBefore: now.addingTimeInterval(Self.keepAfterEnd))
            self.forget()
        }
    }

    static let keepAfterEnd: TimeInterval = 14 * 86400
    static let deletesKey = "sleeplikeceo.challenge.deletes"

    struct PendingDelete: Codable, Equatable {
        let code: String
        let memberID: String
        let notBefore: Date
    }

    private(set) var pendingDeletes: [PendingDelete] {
        get { defaults.data(forKey: Self.deletesKey).flatMap { try? JSONDecoder().decode([PendingDelete].self, from: $0) } ?? [] }
        set { defaults.set(try? JSONEncoder().encode(newValue), forKey: Self.deletesKey) }
    }

    private func queueDelete(_ saved: Saved, notBefore: Date) {
        pendingDeletes.append(PendingDelete(code: saved.challenge.code, memberID: saved.me.id, notBefore: notBefore))
    }

    private func sendPendingDeletes(now: Date) async {
        for item in pendingDeletes where item.notBefore <= now {
            do {
                try await backend.remove(memberID: item.memberID, code: item.code)
                pendingDeletes.removeAll { $0 == item }
            } catch {
                challengeLog.warning("delete still pending: \(String(describing: error), privacy: .public)")
            }
        }
    }

    private func forget() {
        saved = nil
        alarmProblem = nil
        refreshError = nil
        persist()
    }

    // MARK: Plumbing

    /// One operation at a time. Interleaved, a refresh could re-create a record
    /// that leaving had just deleted, or set alarms it had just cancelled.
    private var lastOperation: Task<Void, Never>?

    private func serialized<T: Sendable>(_ work: @escaping @MainActor () async throws -> T) async rethrows -> T {
        let previous = lastOperation
        let mine = Task { @MainActor () -> Result<T, Error> in
            await previous?.value
            do { return .success(try await work()) } catch { return .failure(error) }
        }
        lastOperation = Task { _ = await mine.value }
        switch await mine.value {
        case .success(let value): return value
        case .failure(let error): return try { throw error }()
        }
    }

    private func withBackgroundTime(_ work: () async -> Void) async {
        #if canImport(UIKit)
        var id = UIBackgroundTaskIdentifier.invalid
        id = UIApplication.shared.beginBackgroundTask {
            UIApplication.shared.endBackgroundTask(id)
            id = .invalid
        }
        await work()
        if id != .invalid { UIApplication.shared.endBackgroundTask(id) }
        #else
        await work()
        #endif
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
