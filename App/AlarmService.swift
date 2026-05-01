import AlarmKit
import Foundation
import SwiftUI

struct CEOMetadata: AlarmMetadata {
    let personName: String
    let personRole: String
}

@MainActor
final class AlarmService {
    static let shared = AlarmService()
    private let manager = AlarmManager.shared

    @discardableResult
    func scheduleWakeAlarm(for person: Person) async throws -> Alarm {
        let id = UUID()
        let (hour, minute) = person.wakeComponents

        let time = Alarm.Schedule.Relative.Time(hour: hour, minute: minute)
        let schedule: Alarm.Schedule = .relative(.init(time: time, repeats: .never))

        let stopButton = AlarmButton(
            text: "Stop",
            textColor: .white,
            systemImageName: "stop.fill"
        )

        let title: LocalizedStringResource = "Wake up like \(person.name)"
        let alert = AlarmPresentation.Alert(title: title, stopButton: stopButton)

        let attributes = AlarmAttributes(
            presentation: AlarmPresentation(alert: alert),
            metadata: CEOMetadata(personName: person.name, personRole: person.role),
            tintColor: .orange
        )

        let config = AlarmManager.AlarmConfiguration.alarm(
            schedule: schedule,
            attributes: attributes
        )

        return try await manager.schedule(id: id, configuration: config)
    }
}
