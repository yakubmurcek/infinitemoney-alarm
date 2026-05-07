import AlarmKit
import CryptoKit
import Foundation
import SwiftUI

struct CEOMetadata: AlarmMetadata {
    let personId: String
    let personName: String
    let personRole: String
}

enum AlarmServiceError: LocalizedError, Equatable {
    case notAuthorized

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Alarms aren't allowed yet. Turn them on in Settings to wake up."
        }
    }
}

actor AlarmService {
    static let shared = AlarmService()
    private let manager = AlarmManager.shared
    private var cachedAuthorized = false
    private var pendingAuth: Task<Bool, Never>?

    /// Triggers the iOS authorization prompt on first call; subsequent calls
    /// return the cached result without crossing the daemon boundary.
    /// Concurrent callers share a single in-flight request.
    @discardableResult
    func requestAuthorization() async -> Bool {
        if cachedAuthorized { return true }
        if let pending = pendingAuth { return await pending.value }

        let manager = self.manager
        let task = Task<Bool, Never> {
            do {
                let state = try await manager.requestAuthorization()
                return state == .authorized
            } catch {
                return false
            }
        }
        pendingAuth = task
        let authorized = await task.value
        pendingAuth = nil
        if authorized { cachedAuthorized = true }
        return authorized
    }

    @discardableResult
    func scheduleWakeAlarm(for person: Person, at resolved: ResolvedWake? = nil) async throws -> Alarm {
        guard await requestAuthorization() else {
            throw AlarmServiceError.notAuthorized
        }

        let wake = resolved ?? person.resolvedWake()
        let id = Self.alarmID(for: person)

        // Replace any existing alarm for this person — silent if none exists.
        try? manager.cancel(id: id)

        let time = Alarm.Schedule.Relative.Time(hour: wake.hour, minute: wake.minute)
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
            metadata: CEOMetadata(
                personId: person.id,
                personName: person.name,
                personRole: person.role
            ),
            tintColor: .orange
        )

        let config = AlarmManager.AlarmConfiguration.alarm(
            schedule: schedule,
            attributes: attributes
        )

        do {
            return try await manager.schedule(id: id, configuration: config)
        } catch {
            // The cache may be stale (e.g. user revoked permission in Settings).
            // Re-verify; if no longer authorized, surface the friendly path.
            cachedAuthorized = false
            if await !requestAuthorization() {
                throw AlarmServiceError.notAuthorized
            }
            throw error
        }
    }

    /// Deterministic UUID derived from `person.id` so re-scheduling the same
    /// person targets the same alarm slot instead of stacking duplicates.
    static func alarmID(for person: Person) -> UUID {
        let digest = SHA256.hash(data: Data(person.id.utf8))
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
