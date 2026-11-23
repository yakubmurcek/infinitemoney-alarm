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
