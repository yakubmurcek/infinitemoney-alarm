import AlarmKit
import CryptoKit
import Foundation
import os
import SwiftUI

private let alarmLog = Logger(subsystem: "com.infinitemoney.sleeplikeceo", category: "alarm")

struct CEOMetadata: AlarmMetadata {
    let personId: String
    let personName: String
    let personRole: String
}

enum AlarmServiceError: LocalizedError, Equatable {
    /// Permission is genuinely off — the only case where sending the user to
    /// Settings is the right guidance.
    case notAuthorized
    /// The alarm system couldn't be reached or its state is undetermined.
    /// A transient condition; retrying is the right guidance, not Settings.
    case unavailable

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Alarms aren't allowed yet. Turn them on in Settings to wake up."
        case .unavailable:
            return "Couldn't reach the alarm system. Try again in a moment."
        }
    }
}

/// Why a scheduling attempt may proceed or not. `unknown` deliberately exists
/// so a transient daemon error is never misreported as "permission denied".
enum AuthorizationOutcome: Equatable {
    case authorized
    case denied
    case unknown
}

/// Seam over AlarmManager so scheduling policy is unit-testable without a
/// device. Closures always run inside AlarmService's actor.
struct AlarmOperations {
    var cancel: (UUID) throws -> Void
    /// Schedules an alarm under `id`, replacing any existing one. The returned
    /// `Alarm` carries no information callers rely on, so the seam drops it —
    /// this also keeps the type constructible in tests (`Alarm` itself has no
    /// public initializer).
    var schedule: (UUID, AlarmManager.AlarmConfiguration<CEOMetadata>) async throws -> Void
    /// Current alarms, reduced to what the app reasons about. A snapshot type
    /// because `AlarmKit.Alarm` cannot be constructed in tests.
    var fetchAll: () throws -> [AlarmSnapshot]

    /// Silences an alarm that is ringing right now.
    var stop: (UUID) throws -> Void = { try AlarmManager.shared.stop(id: $0) }

    #if DEBUG
    /// `-StubAlarms` (device screenshot runs): alarms live in memory only, so
    /// a run that dies mid-test can never leave a real alarm on the phone.
    nonisolated(unsafe) static var stubStore: [UUID: AlarmSnapshot] = [:]
    static let stub = AlarmOperations(
        cancel: { stubStore[$0] = nil },
        schedule: { _, _ in },
        fetchAll: { Array(stubStore.values) },
        stop: { _ in }
    )
    static var isStubbed: Bool { ProcessInfo.processInfo.arguments.contains("-StubAlarms") }
    #endif

    static let live = AlarmOperations(
        cancel: { try AlarmManager.shared.cancel(id: $0) },
        schedule: {
            _ = try await AlarmManager.shared.schedule(id: $0, configuration: $1)
        },
        fetchAll: {
            try AlarmManager.shared.alarms.map(AlarmSnapshot.init)
        }
    )
}

/// The subset of `AlarmKit.Alarm` the app needs for state checks.
struct AlarmSnapshot: Equatable, Sendable {
    let id: UUID
    /// Wall-clock time of a relative schedule; `nil` for any other schedule.
    var hour: Int? = nil
    var minute: Int? = nil
    /// Whether the schedule recurs. The app only ever schedules every day of
    /// the week, so any recurrence reads as "daily".
    var repeats = false

    /// The next moment this alarm rings after `now`, or `nil` when it has no
    /// wall-clock time.
    func nextRing(after now: Date, calendar: Calendar = .current) -> Date? {
        guard let hour, let minute else { return nil }
        return calendar.nextDate(
            after: now,
            matching: DateComponents(hour: hour, minute: minute, second: 0),
            matchingPolicy: .nextTime
        )
    }

    /// The alarm's own wall-clock time, or `nil` when it has none. What the
    /// screen must show for an alarm that already exists: the person's wake
    /// time can differ from it (a dynamic entry, or a time corrected in a
    /// later release).
    var wake: ResolvedWake? {
        guard let hour, let minute else { return nil }
        return ResolvedWake(hour: hour, minute: minute, display: String(format: "%02d:%02d", hour, minute))
    }

    /// Whether this wall-clock alarm rings at exactly `date`. The challenge's
    /// own dated alarms have no wall-clock time, so they never match.
    func rings(on date: Date, now: Date, calendar: Calendar = .current) -> Bool {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        guard hour == parts.hour, minute == parts.minute, hour != nil else { return false }
        return repeats || nextRing(after: now, calendar: calendar) == date
    }

    /// Whether this alarm rings at `wake`.
    func rings(at wake: ResolvedWake) -> Bool {
        hour == wake.hour && minute == wake.minute
    }

    /// "Rings in 2h 40m", the way the Clock app confirms an alarm. Rounds up
    /// so an alarm 30 seconds out never reads as "0m".
    func countdownText(now: Date, calendar: Calendar = .current) -> String? {
        guard let ring = nextRing(after: now, calendar: calendar) else { return nil }
        let minutes = Int((ring.timeIntervalSince(now) / 60).rounded(.up))
        let h = minutes / 60, m = minutes % 60
        switch (h, m) {
        case (0, _): return "Rings in \(max(m, 1))m"
        case (_, 0): return "Rings in \(h)h"
        default: return "Rings in \(h)h \(m)m"
        }
    }
}

extension AlarmSnapshot {
    init(_ alarm: Alarm) {
        self.id = alarm.id
        if case .relative(let relative)? = alarm.schedule {
            self.hour = relative.time.hour
            self.minute = relative.time.minute
            self.repeats = relative.repeats != .never
        }
    }
}

/// Whether a person currently has an alarm scheduled. `unknown` covers a
/// failed lookup — the UI treats it as "don't claim either way".
enum AlarmSetState: Equatable {
    case set(AlarmSnapshot)
    case notSet
    case unknown

    var isSet: Bool {
        if case .set = self { return true }
        return false
    }
}

actor AlarmService {
    #if DEBUG
    static let shared = AlarmOperations.isStubbed
        ? AlarmService(ops: .stub, provideAuthState: { .authorized }, readAuthState: { .authorized })
        : AlarmService()
    #else
    static let shared = AlarmService()
    #endif

    private let ops: AlarmOperations
    private let provideAuthState: () async throws -> AlarmManager.AuthorizationState
    /// The current permission, read without ever showing a prompt.
    private let readAuthState: () -> AlarmManager.AuthorizationState
    private var cachedAuthorized = false
    private var pendingAuth: Task<AuthorizationOutcome, Never>?

    init(
        ops: AlarmOperations = .live,
        provideAuthState: @escaping () async throws -> AlarmManager.AuthorizationState = {
            try await AlarmManager.shared.requestAuthorization()
        },
        readAuthState: @escaping () -> AlarmManager.AuthorizationState = {
            AlarmManager.shared.authorizationState
        }
    ) {
        self.ops = ops
        self.provideAuthState = provideAuthState
        self.readAuthState = readAuthState
    }

    /// The permission as it stands right now, without prompting. For screens
    /// that need to notice a change made in Settings.
    func currentAuthorization() -> AuthorizationOutcome {
        switch readAuthState() {
        case .authorized: return .authorized
        case .denied: return .denied
        default: return .unknown
        }
    }

    /// Triggers the iOS authorization prompt on first call. Later calls trust
    /// the cached grant only after a prompt-free re-read confirms it: the
    /// permission can be revoked in Settings at any time, and a stale grant
    /// let `scheduleWakeAlarm` cancel the existing alarm before finding out.
    /// Concurrent callers share a single in-flight request.
    @discardableResult
    func requestAuthorization() async -> AuthorizationOutcome {
        if cachedAuthorized {
            if readAuthState() == .authorized { return .authorized }
            cachedAuthorized = false
        }
        if let pending = pendingAuth { return await pending.value }

        let provideAuthState = self.provideAuthState
        let task = Task<AuthorizationOutcome, Never> {
            do {
                switch try await provideAuthState() {
                case .authorized:
                    return .authorized
                case .denied:
                    return .denied
                case .notDetermined:
                    // The prompt was surfaced but no decision came back.
                    return .unknown
                @unknown default:
                    // A state Apple added after this was written. Treat it as
                    // indeterminate rather than guessing "denied" and sending
                    // the user to Settings for no reason.
                    return .unknown
                }
            } catch {
                alarmLog.error("authorization check failed: \(String(describing: error), privacy: .public)")
                return .unknown
            }
        }
        pendingAuth = task
        let outcome = await task.value
        pendingAuth = nil
        if outcome == .authorized { cachedAuthorized = true }
        return outcome
    }

    /// Replaces any existing alarm for `person` with one at `wake`, ringing
    /// once or every day.
    ///
    /// The destructive cancel and the replacement schedule deliberately run as
    /// ONE uncancelled unit inside an unstructured task: caller cancellation
    /// cannot land between them and leave zero alarms behind. If the first schedule
    /// fails after the old alarm was already removed (transient daemon error),
    /// one automatic retry runs before surfacing the failure.
    func scheduleWakeAlarm(
        for person: Person,
        at resolved: ResolvedWake? = nil,
        repeatsDaily: Bool = false
    ) async throws {
        switch await requestAuthorization() {
        case .authorized:
            break
        case .denied:
            throw AlarmServiceError.notAuthorized
        case .unknown:
            throw AlarmServiceError.unavailable
        }

        let wake = resolved ?? person.resolvedWake()
        let id = Self.alarmID(for: person)
        #if DEBUG
        if AlarmOperations.isStubbed {
            AlarmOperations.stubStore[id] = AlarmSnapshot(id: id, hour: wake.hour, minute: wake.minute, repeats: repeatsDaily)
            return
        }
        #endif
        let config = Self.makeConfiguration(for: person, wake: wake, repeatsDaily: repeatsDaily)

        let outcome = await performReplace(id: id, config: config, personName: person.name)
        if let failure = outcome {
            // The cache may be stale (e.g. permission revoked in Settings since
            // the last schedule). Re-verify so a revoked-permission failure gets
            // the friendly guidance instead of a raw daemon error.
            cachedAuthorized = false
            if await requestAuthorization() == .denied {
                throw AlarmServiceError.notAuthorized
            }
            // Old alarm may be gone; surface honestly so the UI shows the error
            // instead of leaving the user with silent false confidence.
            throw failure
        }
        refreshChallengeAlarms()
    }

    /// A personal alarm came or went: the challenge may now need its own, or
    /// need it no longer.
    private func refreshChallengeAlarms() {
        Task { @MainActor in await ChallengeStore.shared.scheduleAlarms() }
    }

    /// Whether this person currently has an alarm scheduled.
    func alarmState(for person: Person) async -> AlarmSetState {
        let id = Self.alarmID(for: person)
        do {
            let alarms = try ops.fetchAll()
            return alarms.first { $0.id == id }.map(AlarmSetState.set) ?? .notSet
        } catch {
            alarmLog.warning("alarm lookup failed for \(id.uuidString, privacy: .public): \(String(describing: error), privacy: .public)")
            return .unknown
        }
    }

    /// Every scheduled alarm keyed by id, for screens that show several people
    /// at once. `nil` when the lookup fails, so callers keep what they had
    /// instead of wiping every "alarm on" marker on a transient error.
    func scheduledAlarms() async -> [UUID: AlarmSnapshot]? {
        do {
            let alarms = try ops.fetchAll()
            return Dictionary(alarms.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        } catch {
            alarmLog.warning("alarm list lookup failed: \(String(describing: error), privacy: .public)")
            return nil
        }
    }

    /// Removes the person's alarm. Idempotent: cancelling an alarm that is
    /// already gone is success, verified by re-checking the actual state.
    func removeAlarm(for person: Person) async -> AlarmSetState {
        let id = Self.alarmID(for: person)
        do {
            try ops.cancel(id)
            alarmLog.info("removed alarm \(id.uuidString, privacy: .public)")
        } catch {
            // Absent alarm is the expected already-removed case; anything else
            // is caught by the state check below.
            alarmLog.info("remove cancel failed for \(id.uuidString, privacy: .public): \(String(describing: error), privacy: .public)")
        }
        let state = await alarmState(for: person)
        if state.isSet {
            alarmLog.fault("remove FAILED — alarm \(id.uuidString, privacy: .public) still scheduled")
        }
        refreshChallengeAlarms()
        return state
    }

    /// The wake-up challenge's alarms (docs/wake-challenge.md). `all` is every
    /// morning of the challenge, `keep` the ones that should ring: the rest are
    /// cancelled, missing ones are scheduled, ones already there are left alone
    /// (also the one ringing right now). One-shot dates rather than a weekly
    /// repeat, so they end by themselves even if the app is never opened again.
    ///
    /// A personal alarm at the same minute already does the waking: two at once
    /// ring twice. That morning gets no second alarm.
    func setChallengeAlarms(for challenge: WakeChallenge, all: [Date], keep: Set<Date>, now: Date = Date()) async throws {
        let alarms = try ops.fetchAll()
        let wanted = keep.filter { date in date <= now || !alarms.contains { $0.rings(on: date, now: now) } }
        let existing = Set(alarms.map(\.id))
        // Every cancel is tried: one failure must not leave the rest ringing.
        var failure: Error?
        for date in all where !wanted.contains(date) {
            let id = Self.challengeAlarmID(code: challenge.code, date: date)
            guard existing.contains(id) else { continue }
            if date <= now { try? ops.stop(id) }
            do { try ops.cancel(id) } catch { failure = error }
        }
        if let failure, try ops.fetchAll().contains(where: { alarm in
            all.contains { !wanted.contains($0) && Self.challengeAlarmID(code: challenge.code, date: $0) == alarm.id }
        }) { throw failure }
        let missing = wanted.filter { $0 > now && !existing.contains(Self.challengeAlarmID(code: challenge.code, date: $0)) }
        guard !missing.isEmpty else { return }
        switch await requestAuthorization() {
        case .authorized: break
        case .denied: throw AlarmServiceError.notAuthorized
        case .unknown: throw AlarmServiceError.unavailable
        }
        for date in missing.sorted() {
            let id = Self.challengeAlarmID(code: challenge.code, date: date)
            #if DEBUG
            if AlarmOperations.isStubbed {
                AlarmOperations.stubStore[id] = AlarmSnapshot(id: id)
                continue
            }
            #endif
            try await ops.schedule(id, Self.makeChallengeConfiguration(for: challenge, at: date))
        }
    }

    static func challengeAlarmID(code: String, date: Date) -> UUID {
        stableID("challenge|\(code)|\(Int(date.timeIntervalSince1970))")
    }

    /// Stop silences it; "Check in" also opens the challenge, where the tap is.
    private static func makeChallengeConfiguration(
        for challenge: WakeChallenge,
        at date: Date
    ) -> AlarmManager.AlarmConfiguration<CEOMetadata> {
        let closes = date.addingTimeInterval(WakeChallenge.closesAfter)
        let alert = makeAlert(
            title: "Check in by \(closes.formatted(date: .omitted, time: .shortened)) or NGMI",
            secondaryButton: AlarmButton(text: "Check in", textColor: .white, systemImageName: "hand.tap.fill"),
            secondaryButtonBehavior: .custom
        )
        let attributes = AlarmAttributes(
            presentation: AlarmPresentation(alert: alert),
            metadata: CEOMetadata(personId: challenge.personID, personName: "", personRole: ""),
            tintColor: AccentSignature.dawnBand.primary
        )
        return .alarm(schedule: .fixed(date), attributes: attributes, secondaryIntent: OpenChallengeIntent())
    }

    /// Runs cancel→schedule as an uncancelled unit. Returns `nil` on success,
    /// otherwise the error that survived the single retry.
    private func performReplace(
        id: UUID,
        config: AlarmManager.AlarmConfiguration<CEOMetadata>,
        personName: String
    ) async -> Error? {
        let ops = self.ops
        return await withCheckedContinuation { (continuation: CheckedContinuation<Error?, Never>) in
            Task {
                do {
                    try ops.cancel(id)
                    alarmLog.info("cancelled previous alarm \(id.uuidString, privacy: .public)")
                } catch {
                    // Missing alarm is the normal first-schedule case; other
                    // failures are logged but must not block the replacement.
                    alarmLog.warning("pre-replace cancel failed for \(id.uuidString, privacy: .public): \(String(describing: error), privacy: .public)")
                }

                var lastError: Error?
                for attempt in 1...2 {
                    do {
                        try await ops.schedule(id, config)
                        alarmLog.info("alarm set for '\(personName, privacy: .public)' at id=\(id.uuidString, privacy: .public) (attempt \(attempt))")
                        continuation.resume(returning: nil)
                        return
                    } catch {
                        lastError = error
                        alarmLog.error("schedule attempt \(attempt)/2 failed for '\(personName, privacy: .public)': \(String(describing: error), privacy: .public)")
                    }
                }

                alarmLog.fault("REPLACE FAILED — '\(personName, privacy: .public)' may currently have NO alarm (id=\(id.uuidString, privacy: .public))")
                continuation.resume(returning: lastError)
            }
        }
    }

    /// `AlarmPresentation.Alert`'s `stopButton` was deprecated in iOS 26.1 and is
    /// ignored from that release on — the system draws its own Stop button, so any
    /// text, colour or icon passed to it is silently discarded. The initializer
    /// that takes one is still the only one available on iOS 26.0, which is the
    /// deployment target, so both paths are kept rather than dropping the button
    /// there. No warning fires either way, because the target is 26.0.
    static func makeAlert(
        title: LocalizedStringResource,
        secondaryButton: AlarmButton? = nil,
        secondaryButtonBehavior: AlarmPresentation.Alert.SecondaryButtonBehavior? = nil
    ) -> AlarmPresentation.Alert {
        if #available(iOS 26.1, *) {
            return AlarmPresentation.Alert(
                title: title,
                secondaryButton: secondaryButton,
                secondaryButtonBehavior: secondaryButtonBehavior
            )
        }
        return AlarmPresentation.Alert(
            title: title,
            stopButton: AlarmButton(text: "Stop", textColor: .white, systemImageName: "stop.fill"),
            secondaryButton: secondaryButton,
            secondaryButtonBehavior: secondaryButtonBehavior
        )
    }

    /// A wall-clock schedule at the wake time. Daily means all seven weekdays.
    static func makeSchedule(wake: ResolvedWake, repeatsDaily: Bool) -> Alarm.Schedule {
        let time = Alarm.Schedule.Relative.Time(hour: wake.hour, minute: wake.minute)
        let repeats: Alarm.Schedule.Relative.Recurrence = repeatsDaily
            ? .weekly([.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday])
            : .never
        return .relative(.init(time: time, repeats: repeats))
    }

    private static func makeConfiguration(
        for person: Person,
        wake: ResolvedWake,
        repeatsDaily: Bool
    ) -> AlarmManager.AlarmConfiguration<CEOMetadata> {
        let schedule = makeSchedule(wake: wake, repeatsDaily: repeatsDaily)

        let title: LocalizedStringResource = "Wake up like \(person.name)"
        let alert = makeAlert(title: title)

        let attributes = AlarmAttributes(
            presentation: AlarmPresentation(alert: alert),
            metadata: CEOMetadata(
                personId: person.id,
                personName: person.name,
                personRole: person.role
            ),
            tintColor: personAccent(for: person).primary
        )

        return AlarmManager.AlarmConfiguration.alarm(
            schedule: schedule,
            attributes: attributes
        )
    }

    /// Deterministic UUID derived from `person.id` so re-scheduling the same
    /// person targets the same alarm slot instead of stacking duplicates.
    static func alarmID(for person: Person) -> UUID { stableID(person.id) }

    private static func stableID(_ key: String) -> UUID {
        let digest = SHA256.hash(data: Data(key.utf8))
        var bytes = [UInt8](digest.prefix(16))
        // RFC 4122 v5-ish: stamp version (5) and variant bits.
        bytes[6] = (bytes[6] & 0x0F) | 0x50
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        let tuple: uuid_t = (
            bytes[0], bytes[1], bytes[2], bytes[3],
            bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11],
            bytes[12], bytes[13], bytes[14], bytes[15]
        )
        return UUID(uuid: tuple)
    }
}
