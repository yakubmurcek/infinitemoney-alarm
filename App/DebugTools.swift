#if DEBUG
import AlarmKit
import SwiftUI
import UserNotifications

/// Debug-only launch arguments for unattended device runs.
///
/// - `-AlarmAudit`: a tiny, nearly invisible label (`alarmAudit`) lists every
///   alarm this app has scheduled, for UI tests to read. Changes nothing.
/// - `-ResetState`: wipes this app's settings before launch (fresh install
///   without reinstalling).
/// - `-CancelAllAlarms`: cancels every alarm and pending notification of this
///   debug app at launch. The device runs end with it, so nothing can ring.
/// - `-ChallengeCheck`: runs a wake-up bet against the real iCloud development
///   database and prints each step (`devicectl … launch --console`). Sets no alarm.
/// - `-ChallengeRing <minutes>`: a real bet, real alarm, waking that soon.
enum DebugTools {
    static let arguments = ProcessInfo.processInfo.arguments
    static var isAudit: Bool { arguments.contains("-AlarmAudit") }

    /// Runs before the first view reads its settings.
    static func applyLaunchArguments() {
        if arguments.contains("-ResetState"), let domain = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: domain)
        }
        if arguments.contains("-SkipOnboarding") {
            UserDefaults.standard.set(true, forKey: DefaultsKey.onboardingCompleted)
        }
        if arguments.contains("-CancelAllAlarms") {
            cancelEverything()
        }
        if arguments.contains("-ChallengeCheck") {
            Task { @MainActor in await checkChallenge() }
        }
        if let flag = arguments.firstIndex(of: "-ChallengeRing"), arguments.indices.contains(flag + 1),
           let minutes = Int(arguments[flag + 1]) {
            Task { @MainActor in await ringChallenge(inMinutes: minutes) }
        }
    }

    private static func challenge(wakingInMinutes minutes: Int, now: Date) -> WakeChallenge {
        let wake = now.addingTimeInterval(Double(minutes) * 60)
        let clock = Calendar.current.dateComponents([.hour, .minute], from: wake)
        return WakeChallenge(
            code: WakeChallenge.makeCode(), personID: "satya_nadella", hour: clock.hour!, minute: clock.minute!,
            stake: "Loser buys breakfast", firstDay: ChallengeDay(wake, in: .current)
        )
    }

    @MainActor
    private static func ringChallenge(inMinutes minutes: Int) async {
        let bet = challenge(wakingInMinutes: minutes, now: Date())
        do {
            // Its alarms would keep ringing with nothing left to stop them.
            _ = try await ChallengeStore.shared.leave()
            try await CloudKitChallengeBackend().create(bet)
            try await ChallengeStore.shared.join(bet, name: "Test")
            print("RING \(bet.code) at \(bet.timeText), alarm problem: \(ChallengeStore.shared.alarmProblem ?? "none")")
        } catch {
            print("RING FAILED \(error)")
        }
    }

    @MainActor
    private static func checkChallenge() async {
        let suite = "sleeplikeceo.challenge-check"
        UserDefaults.standard.removePersistentDomain(forName: suite)
        let backend = CloudKitChallengeBackend()
        let store = ChallengeStore(backend: backend, defaults: UserDefaults(suiteName: suite)!, setAlarms: { _, _, _ in })
        let bet = challenge(wakingInMinutes: 10, now: Date())
        var failed = false
        func step(_ name: String, _ work: () async throws -> String) async {
            do { print("CHECK \(name): \(try await work())") } catch {
                failed = true
                print("CHECK \(name) FAILED: \(error)")
            }
        }
        await step("account") { try await backend.userID().isEmpty ? "empty id" : "signed in" }
        await step("create") { try await backend.create(bet); return bet.code }
        await step("same code twice") {
            do { try await backend.create(bet); return "WRONG, accepted" } catch ChallengeError.codeTaken { return "refused" }
        }
        await step("unknown code") {
            do { _ = try await backend.challenge(code: "ZZZZZZ"); return "WRONG, found" } catch { return "refused (\(error))" }
        }
        await step("join") { try await store.join(bet, name: "Test"); return "in" }
        await step("friend") {
            let friend = ChallengeMember(id: "check-friend", name: "Friend", timeZoneID: TimeZone.current.identifier, firstDay: bet.firstDay)
            _ = try await backend.save(friend, code: bet.code)
            return "saved"
        }
        await step("tap") { await store.tapUp() ? "counted, needs sync: \(store.needsSync)" : "WRONG, refused" }
        await step("read back") {
            for attempt in 1...10 {
                let rows = try await backend.members(code: bet.code)
                if rows.count == 2 {
                    await store.refresh()
                    return "2 people after \(attempt) tries, taps \(rows.map { "\($0.name) \($0.taps.count)" }.sorted()), board \(store.members.count)"
                }
                try await Task.sleep(for: .seconds(2))
            }
            return "WRONG, friend never appeared"
        }
        await step("leave") { "gone: \(try await store.leave())" }
        await step("clean up") {
            try await backend.remove(memberID: "check-friend", code: bet.code)
            for _ in 1...10 where try await !backend.members(code: bet.code).isEmpty { try await Task.sleep(for: .seconds(2)) }
            return "people left: \(try await backend.members(code: bet.code).count)"
        }
        print("CHECK END \(failed ? "with failures" : "ok")")
    }

    static func cancelEverything() {
        for alarm in (try? AlarmManager.shared.alarms) ?? [] {
            try? AlarmManager.shared.cancel(id: alarm.id)
        }
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    static func auditText() -> String {
        // Real AlarmKit alarms, plus the in-memory ones of a -StubAlarms run.
        guard let alarms = try? AlarmManager.shared.alarms else { return "ALARMS: error" }
        let stubbed = Array(AlarmOperations.stubStore.values)
        if alarms.isEmpty && stubbed.isEmpty { return "ALARMS: 0" }
        var lines = alarms.map { alarm -> String in
            var when = "?"
            if case .relative(let r)? = alarm.schedule {
                when = String(format: "%02d:%02d", r.time.hour, r.time.minute)
            }
            return "\(alarm.id.uuidString.prefix(8)) \(when) \(String(describing: alarm.state))"
        }
        lines += stubbed.map { "\($0.id.uuidString.prefix(8)) \(String(format: "%02d:%02d", $0.hour ?? 0, $0.minute ?? 0)) stub" }
        return "ALARMS: \(alarms.count + stubbed.count) REAL: \(alarms.count) " + lines.joined(separator: " | ")
    }
}

struct AlarmAuditOverlay: View {
    @State private var text = "ALARMS: loading"

    var body: some View {
        Text(text)
            .font(.system(size: 2))
            .foregroundStyle(.white.opacity(0.05))
            .frame(width: 2, height: 2)
            .accessibilityIdentifier("alarmAudit")
            .accessibilityLabel(text)
            .task {
                while !Task.isCancelled {
                    var next = DebugTools.auditText()
                    let pending = await UNUserNotificationCenter.current().pendingNotificationRequests()
                    next += " NOTIFICATIONS: \(pending.count)"
                    let store = Store.shared
                    next += " ACCESS: \(store.hasAccess)"
                    text = next
                    try? await Task.sleep(for: .milliseconds(500))
                }
            }
    }
}
#endif
