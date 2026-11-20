#if DEBUG
import AlarmKit
import SwiftUI

/// Debug-only launch arguments for unattended device runs.
///
/// `-AlarmAudit` shows every alarm this app has scheduled in an overlay the UI
/// tests read (`alarmAudit`), without changing anything.
/// `-CancelAlarmsScheduledByTests` cancels only alarms whose ids the UI tests
/// recorded in `testAlarmIDs`, so an alarm someone set by hand survives.
enum DebugTools {
    static let arguments = ProcessInfo.processInfo.arguments
    static var isAudit: Bool { arguments.contains("-AlarmAudit") }

    static func auditText() -> String {
        guard let alarms = try? AlarmManager.shared.alarms else { return "ALARMS: error" }
        if alarms.isEmpty { return "ALARMS: 0" }
        let lines = alarms.map { alarm -> String in
            var when = "?"
            if case .relative(let r)? = alarm.schedule {
                when = String(format: "%02d:%02d", r.time.hour, r.time.minute)
            }
            return "\(alarm.id.uuidString.prefix(8)) \(when) \(String(describing: alarm.state))"
        }
        return "ALARMS: \(alarms.count)\n" + lines.joined(separator: "\n")
    }
}

struct AlarmAuditOverlay: View {
    @State private var text = "ALARMS: loading"

    var body: some View {
        Text(text)
            .font(.system(size: 13, design: .monospaced))
            .foregroundStyle(.white)
            .padding(8)
            .background(.black.opacity(0.8))
            .accessibilityIdentifier("alarmAudit")
            .accessibilityLabel(text)
            .task {
                while !Task.isCancelled {
                    let store = Store.shared
                    text = DebugTools.auditText()
                        + "\nPRODUCTS: \(store.products.map(\.id).joined(separator: ","))"
                        + " state=\(store.loadState) access=\(store.hasAccess)"
                    try? await Task.sleep(for: .seconds(1))
                }
            }
    }
}
#endif
