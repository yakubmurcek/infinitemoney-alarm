import AlarmKit
import XCTest

@testable import SleepLikeCEO

// MARK: - Test doubles

/// Thread-safe record of which destructive operations ran, so tests can assert
/// on the exact cancel/schedule interleaving without touching real AlarmKit.
final class OpTracer: @unchecked Sendable {
    enum Op: Equatable {
        case cancel
        case schedule
    }

    private let lock = NSLock()
    private var _ops: [Op] = []

    var ops: [Op] {
        lock.lock()
        defer { lock.unlock() }
        return _ops
    }

    func record(_ op: Op) {
        lock.lock()
        defer { lock.unlock() }
        _ops.append(op)
    }
}

/// Mutable flag safe to capture from concurrent test closures.
final class LockBox: @unchecked Sendable {
    private let lock = NSLock()
    private var _value: Bool

    init(_ value: Bool) {
        _value = value
    }

    var value: Bool {
        lock.lock()
        defer { lock.unlock() }
        return _value
    }

    func set(_ newValue: Bool) {
        lock.lock()
        _value = newValue
        lock.unlock()
    }
}

/// One-shot gate: `wait()` suspends until `open()` is called.
final class Gate: @unchecked Sendable {
    private let lock = NSLock()
    private var isOpen = false
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func open() {
        lock.lock()
        isOpen = true
        let toResume = waiters
        waiters = []
        lock.unlock()
        toResume.forEach { $0.resume() }
    }

    func wait() async {
        await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
            lock.lock()
            if isOpen {
                lock.unlock()
                cont.resume()
            } else {
                waiters.append(cont)
                lock.unlock()
            }
        }
    }
}

private enum TestScheduleError: Error, Equatable {
    case transient
    case persistent
}

// MARK: - Tests

final class AlarmServiceTests: XCTestCase {
    private let timeout: TimeInterval = 5

    // MARK: Helpers

    private func makePerson() -> Person {
        Person(
            id: "test-person",
            name: "Tim Cook",
            role: "CEO, Apple",
            wakeTime: "04:30",
            sleepTime: "21:30",
            notes: "",
            source: nil,
            dynamicOffsetMinutes: nil
        )
    }

    private func makeService(
        ops: AlarmOperations,
        authState: AlarmManager.AuthorizationState
    ) -> AlarmService {
        AlarmService(
            ops: ops,
            provideAuthState: { authState },
            readAuthState: { authState }
        )
    }

    private func makeService(
        ops: AlarmOperations,
        authError: Error
    ) -> AlarmService {
        AlarmService(
            ops: ops,
            provideAuthState: { throw authError },
            readAuthState: { .notDetermined }
        )
    }

    /// Polls `condition` until true, failing the test after `timeout`.
    private func waitUntil(
        _ description: String,
        timeout: TimeInterval,
        _ condition: () -> Bool
    ) async {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() > deadline {
                XCTFail("Timed out waiting for: \(description)")
                return
            }
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
    }

    // MARK: - The critical bug: caller cancellation must not break the replace

    /// Regression test for the silent-deletion race: cancelling the caller
    /// while the replace was in flight used to swallow the replacement schedule
    /// after the old alarm was already cancelled — leaving zero alarms.
    func testCallerCancellationDoesNotAbortReplacePair() async {
        let tracer = OpTracer()
        let holdSchedule = Gate()

        let ops = AlarmOperations(
            cancel: { _ in tracer.record(.cancel) },
            schedule: { _, _ in
                tracer.record(.schedule)
                await holdSchedule.wait()
            },
            fetchAll: { [] }
        )

        let service = makeService(ops: ops, authState: .authorized)

        let task = Task {
            try await service.scheduleWakeAlarm(for: makePerson())
        }

        // Wait until the destructive cancel has run, i.e. we are mid-replace.
        await waitUntil("cancel to run", timeout: timeout) {
            tracer.ops.contains(.cancel)
        }

        // Cancel the caller exactly while the replacement is in flight.
        task.cancel()
        holdSchedule.open()

        do {
            try await task.value
        } catch {
            // A cancelled caller may observe cancellation at the await site;
            // what matters is that the pair itself completed.
            XCTAssertTrue(error is CancellationError, "Unexpected error: \(error)")
        }

        XCTAssertEqual(tracer.ops, [.cancel, .schedule])
    }

    /// The old alarm must survive a failed authorization check: no destructive
    /// op may run unless the user is allowed to schedule at all.
    func testDeniedAuthorizationNeverCancelsExistingAlarm() async {
        let tracer = OpTracer()
        let ops = AlarmOperations(
            cancel: { _ in tracer.record(.cancel) },
            schedule: { _, _ in tracer.record(.schedule) },
            fetchAll: { [] }
        )

        let service = makeService(ops: ops, authState: .denied)

        do {
            try await service.scheduleWakeAlarm(for: makePerson())
            XCTFail("Expected notAuthorized")
        } catch let error as AlarmServiceError {
            XCTAssertEqual(error, .notAuthorized)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        XCTAssertEqual(tracer.ops, [], "Destructive ops must not run when unauthorized")
    }

    /// Regression test: permission revoked in Settings after a successful
    /// schedule. The cached grant used to wave the next replace through, so
    /// the existing alarm was cancelled before the denial surfaced.
    func testRevokedPermissionNeverCancelsExistingAlarm() async {
        let tracer = OpTracer()
        let granted = LockBox(true)
        let ops = AlarmOperations(
            cancel: { _ in tracer.record(.cancel) },
            schedule: { _, _ in
                tracer.record(.schedule)
                if !granted.value { throw TestScheduleError.persistent }
            },
            fetchAll: { [] }
        )
        let service = AlarmService(
            ops: ops,
            provideAuthState: { granted.value ? .authorized : .denied },
            readAuthState: { granted.value ? .authorized : .denied }
        )

        do {
            try await service.scheduleWakeAlarm(for: makePerson())
        } catch {
            XCTFail("First schedule should succeed, got: \(error)")
        }
        XCTAssertEqual(tracer.ops, [.cancel, .schedule])

        granted.set(false)
        do {
            try await service.scheduleWakeAlarm(for: makePerson())
            XCTFail("Expected notAuthorized")
        } catch let error as AlarmServiceError {
            XCTAssertEqual(error, .notAuthorized)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        XCTAssertEqual(tracer.ops, [.cancel, .schedule], "No destructive op may run after revocation")
    }

    /// The re-check must not bring back the prompt: a still-valid grant is
    /// confirmed by the prompt-free read alone.
    func testCachedGrantSkipsThePromptWhenStillValid() async {
        let prompts = OpTracer()
        let service = AlarmService(
            ops: AlarmOperations(cancel: { _ in }, schedule: { _, _ in }, fetchAll: { [] }),
            provideAuthState: {
                prompts.record(.schedule)
                return .authorized
            },
            readAuthState: { .authorized }
        )

        _ = await service.requestAuthorization()
        _ = await service.requestAuthorization()
        XCTAssertEqual(prompts.ops.count, 1)
    }

    func testCurrentAuthorizationReadsWithoutPrompting() async {
        let prompts = OpTracer()
        func service(_ state: AlarmManager.AuthorizationState) -> AlarmService {
            AlarmService(
                ops: AlarmOperations(cancel: { _ in }, schedule: { _, _ in }, fetchAll: { [] }),
                provideAuthState: {
                    prompts.record(.schedule)
                    return state
                },
                readAuthState: { state }
            )
        }

        let authorized = await service(.authorized).currentAuthorization()
        let denied = await service(.denied).currentAuthorization()
        let undetermined = await service(.notDetermined).currentAuthorization()
        XCTAssertEqual(authorized, .authorized)
        XCTAssertEqual(denied, .denied)
        XCTAssertEqual(undetermined, .unknown)
        XCTAssertEqual(prompts.ops, [], "Reading the state must never prompt")
    }

    // MARK: - Retry after the destructive cancel

    /// A transient failure right after the old alarm was cancelled gets one
    /// automatic retry before surfacing, so a daemon hiccup doesn't leave the
    /// user alarmless.
    func testTransientScheduleFailureIsRetriedOnceAndSucceeds() async {
        let tracer = OpTracer()
        let shouldThrow = LockBox(true)

        let ops = AlarmOperations(
            cancel: { _ in tracer.record(.cancel) },
            schedule: { _, _ in
                tracer.record(.schedule)
                if shouldThrow.value {
                    shouldThrow.set(false)
                    throw TestScheduleError.transient
                }
            },
            fetchAll: { [] }
        )

        let service = makeService(ops: ops, authState: .authorized)

        do {
            try await service.scheduleWakeAlarm(for: makePerson())
        } catch {
            XCTFail("Retry should have succeeded, got: \(error)")
        }

        XCTAssertEqual(tracer.ops, [.cancel, .schedule, .schedule])
    }

    /// Both attempts failing surfaces the error instead of looping forever.
    func testPersistentScheduleFailureSurfacesAfterSingleRetry() async {
        let tracer = OpTracer()

        let ops = AlarmOperations(
            cancel: { _ in tracer.record(.cancel) },
            schedule: { _, _ in
                tracer.record(.schedule)
                throw TestScheduleError.persistent
            },
            fetchAll: { [] }
        )

        let service = makeService(ops: ops, authState: .authorized)

        do {
            try await service.scheduleWakeAlarm(for: makePerson())
            XCTFail("Expected the underlying error to surface")
        } catch let error as TestScheduleError {
            XCTAssertEqual(error, .persistent)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        XCTAssertEqual(tracer.ops, [.cancel, .schedule, .schedule], "Exactly one retry, no more")
    }

    // MARK: - Tri-state authorization

    /// A transient authorization failure must NOT be reported as "go to
    /// Settings" — the user's permission may be perfectly fine. It maps to
    /// `.unavailable`, and no destructive op may run on an unknown state.
    func testAuthFailureMapsToUnavailableAndSkipsDestructiveOps() async {
        let tracer = OpTracer()
        let ops = AlarmOperations(
            cancel: { _ in tracer.record(.cancel) },
            schedule: { _, _ in tracer.record(.schedule) },
            fetchAll: { [] }
        )

        let service = makeService(ops: ops, authError: TestScheduleError.transient)

        do {
            try await service.scheduleWakeAlarm(for: makePerson())
            XCTFail("Expected unavailable")
        } catch let error as AlarmServiceError {
            XCTAssertEqual(error, .unavailable)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        XCTAssertEqual(tracer.ops, [], "Destructive ops must not run on unknown auth state")
    }

    /// An undetermined permission state is likewise unknown, not "denied".
    func testNotDeterminedAuthMapsToUnavailable() async {
        let tracer = OpTracer()
        let ops = AlarmOperations(
            cancel: { _ in tracer.record(.cancel) },
            schedule: { _, _ in tracer.record(.schedule) },
            fetchAll: { [] }
        )

        let service = makeService(ops: ops, authState: .notDetermined)

        do {
            try await service.scheduleWakeAlarm(for: makePerson())
            XCTFail("Expected unavailable")
        } catch let error as AlarmServiceError {
            XCTAssertEqual(error, .unavailable)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        XCTAssertEqual(tracer.ops, [])
    }

    // MARK: - Alarm state lookup and removal

    func testAlarmStateReportsSetWhenIdMatches() async {
        let snapshot = AlarmSnapshot(
            id: AlarmService.alarmID(for: makePerson()),
            hour: 4,
            minute: 30,
            repeats: true
        )
        let service = AlarmService(
            ops: AlarmOperations(
                cancel: { _ in },
                schedule: { _, _ in },
                fetchAll: { [snapshot] }
            ),
            provideAuthState: { .authorized }
        )

        let state = await service.alarmState(for: makePerson())
        XCTAssertEqual(state, .set(snapshot), "The state carries the alarm's time and recurrence")
    }

    // MARK: - Every alarm at once (the list's "alarm on" markers)

    func testScheduledAlarmsAreKeyedById() async {
        let a = AlarmSnapshot(id: UUID(), hour: 4, minute: 0)
        let b = AlarmSnapshot(id: UUID(), hour: 5, minute: 30, repeats: true)
        let service = AlarmService(
            ops: AlarmOperations(cancel: { _ in }, schedule: { _, _ in }, fetchAll: { [a, b] }),
            provideAuthState: { .authorized }
        )

        let alarms = await service.scheduledAlarms()
        XCTAssertEqual(alarms, [a.id: a, b.id: b])
    }

    /// `nil`, not an empty map: an empty map would clear every marker in the
    /// list on a transient daemon error.
    func testScheduledAlarmsIsNilWhenLookupFails() async {
        let service = AlarmService(
            ops: AlarmOperations(
                cancel: { _ in },
                schedule: { _, _ in },
                fetchAll: { throw TestScheduleError.transient }
            ),
            provideAuthState: { .authorized }
        )

        let alarms = await service.scheduledAlarms()
        XCTAssertNil(alarms)
    }

    // MARK: - Daily repeat

    func testDailyScheduleRepeatsEveryWeekday() {
        let wake = ResolvedWake(hour: 4, minute: 30, display: "04:30")
        guard case .relative(let relative) = AlarmService.makeSchedule(wake: wake, repeatsDaily: true) else {
            return XCTFail("Expected a relative schedule")
        }
        XCTAssertEqual(relative.time, .init(hour: 4, minute: 30))
        guard case .weekly(let days) = relative.repeats else {
            return XCTFail("Expected a weekly recurrence")
        }
        XCTAssertEqual(Set(days), [.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday])
    }

    func testOneShotScheduleNeverRepeats() {
        let wake = ResolvedWake(hour: 4, minute: 30, display: "04:30")
        XCTAssertEqual(
            AlarmService.makeSchedule(wake: wake, repeatsDaily: false),
            .relative(.init(time: .init(hour: 4, minute: 30), repeats: .never))
        )
    }

    func testAlarmStateReportsNotSetWhenAbsent() async {
        let service = AlarmService(
            ops: AlarmOperations(
                cancel: { _ in },
                schedule: { _, _ in },
                fetchAll: { [AlarmSnapshot(id: UUID())] }
            ),
            provideAuthState: { .authorized }
        )

        let state = await service.alarmState(for: makePerson())
        XCTAssertEqual(state, .notSet)
    }

    func testAlarmStateReportsUnknownWhenLookupFails() async {
        let service = AlarmService(
            ops: AlarmOperations(
                cancel: { _ in },
                schedule: { _, _ in },
                fetchAll: { throw TestScheduleError.transient }
            ),
            provideAuthState: { .authorized }
        )

        let state = await service.alarmState(for: makePerson())
        XCTAssertEqual(state, .unknown)
    }

    /// Removing when nothing is scheduled is still success — the cancel call
    /// may fail on an absent id, and the verified state is what counts.
    func testRemoveIsIdempotentWhenNoAlarmExists() async {
        let tracer = OpTracer()
        let service = AlarmService(
            ops: AlarmOperations(
                cancel: { _ in tracer.record(.cancel) },
                schedule: { _, _ in },
                fetchAll: { [] }
            ),
            provideAuthState: { .authorized }
        )

        let state = await service.removeAlarm(for: makePerson())
        XCTAssertEqual(state, .notSet)
        XCTAssertEqual(tracer.ops, [.cancel])
    }
}
