import CloudKit
import Foundation

enum ChallengeError: LocalizedError, Equatable {
    case noICloud, otherAccount, notFound, over, offline, codeTaken, failed

    var errorDescription: String? {
        switch self {
        case .noICloud: "Sign in to iCloud in Settings to play with friends."
        case .otherAccount: "You joined with a different Apple Account. Sign back in to it in Settings."
        case .notFound: "No challenge with that code. Check it with your friend."
        case .over: "That challenge has already finished."
        case .offline: "You're offline. Try again in a moment."
        case .codeTaken, .failed: "That didn't work. Try again in a moment."
        }
    }
}

/// Where challenges live. A seam, so the rules and screens run in tests and
/// on a phone without iCloud.
protocol ChallengeBackend: Sendable {
    /// This person's stable id: the same after a reinstall, so nobody joins twice.
    func userID() async throws -> String
    func create(_ challenge: WakeChallenge) async throws
    func challenge(code: String) async throws -> WakeChallenge
    func members(code: String) async throws -> [ChallengeMember]
    /// Adds the member or merges their taps into what is stored. Returns what is stored now.
    func save(_ member: ChallengeMember, code: String) async throws -> ChallengeMember
    func remove(memberID: String, code: String) async throws
}

/// Apple's CloudKit, public database: no account to make, no server to run.
/// Two rules from the schema (cloudkit/schema.ckdb) carry the privacy and the
/// fairness: only `challengeCode` can be queried, so nothing can be listed
/// without a code, and only a record's creator can write it, so nobody can
/// tap for, or erase, a friend.
struct CloudKitChallengeBackend: ChallengeBackend {
    static let containerID = "iCloud.com.infinitemoney.sleeplikeceo"

    private enum Kind {
        static let challenge = "WakeChallenge"
        static let member = "ChallengeMember"
    }

    private var container: CKContainer { CKContainer(identifier: Self.containerID) }
    private var database: CKDatabase { container.publicCloudDatabase }

    func userID() async throws -> String {
        try await mapped {
            guard try await container.accountStatus() == .available else { throw ChallengeError.noICloud }
            return try await container.userRecordID().recordName
        }
    }

    func create(_ challenge: WakeChallenge) async throws {
        let record = CKRecord(recordType: Kind.challenge, recordID: .init(recordName: challenge.code))
        record["personID"] = challenge.personID
        record["hour"] = challenge.hour
        record["minute"] = challenge.minute
        record["stake"] = challenge.stake
        record["firstDay"] = challenge.firstDay.key
        // `save` refuses to replace a record it never fetched, so a code that
        // is already in use fails here instead of taking over that challenge.
        try await mapped { _ = try await database.save(record) }
    }

    func challenge(code: String) async throws -> WakeChallenge {
        let record = try await mapped { try await database.record(for: .init(recordName: code)) }
        guard record.recordType == Kind.challenge,
              let personID = record["personID"] as? String,
              let hour = record["hour"] as? Int, (0...23).contains(hour),
              let minute = record["minute"] as? Int, (0...59).contains(minute),
              let firstDay = (record["firstDay"] as? String).flatMap(ChallengeDay.init(key:)) else { throw ChallengeError.notFound }
        let stake = String((record["stake"] as? String ?? "").prefix(WakeChallenge.maxStake))
        return WakeChallenge(code: code, personID: personID, hour: hour, minute: minute, stake: stake, firstDay: firstDay)
    }

    func members(code: String) async throws -> [ChallengeMember] {
        let query = CKQuery(recordType: Kind.member, predicate: NSPredicate(format: "challengeCode == %@", code))
        return try await mapped {
            let (results, _) = try await database.records(matching: query, resultsLimit: 50)
            return results.compactMap { try? $0.1.get() }.compactMap(Self.member)
        }
    }

    func save(_ member: ChallengeMember, code: String) async throws -> ChallengeMember {
        let id = CKRecord.ID(recordName: Self.recordName(member.id, code))
        return try await mapped {
            let record: CKRecord
            var merged = member
            do {
                record = try await database.record(for: id)
                // Rejoining keeps the first morning and the name they started with.
                if let stored = Self.member(record) { merged = stored.merging(member) }
            } catch let error as CKError where error.code == .unknownItem {
                record = CKRecord(recordType: Kind.member, recordID: id)
            }
            let taps = merged.taps.sorted { $0.key < $1.key }
            record["challengeCode"] = code
            record["memberID"] = merged.id
            record["name"] = merged.name
            record["timeZone"] = merged.timeZoneID
            record["firstDay"] = merged.firstDay.key
            // An empty list has no type yet, which the first save of a new
            // schema refuses.
            record["tapDays"] = taps.isEmpty ? nil : taps.map(\.key)
            record["tapTimes"] = taps.isEmpty ? nil : taps.map(\.value)
            _ = try await database.save(record)
            return merged
        }
    }

    func remove(memberID: String, code: String) async throws {
        try await mapped {
            do {
                _ = try await database.deleteRecord(withID: .init(recordName: Self.recordName(memberID, code)))
            } catch let error as CKError where error.code == .unknownItem {}
        }
    }

    private static func recordName(_ memberID: String, _ code: String) -> String { "\(code)-\(memberID)" }

    private static func member(_ record: CKRecord) -> ChallengeMember? {
        guard let id = record["memberID"] as? String,
              let name = record["name"] as? String,
              let zone = record["timeZone"] as? String,
              let firstDay = (record["firstDay"] as? String).flatMap(ChallengeDay.init(key:)) else { return nil }
        let days = record["tapDays"] as? [String] ?? []
        let times = record["tapTimes"] as? [Date] ?? []
        return ChallengeMember(
            id: id,
            name: String(name.prefix(WakeChallenge.maxName)),
            timeZoneID: zone,
            firstDay: firstDay,
            taps: Dictionary(zip(days, times), uniquingKeysWith: min)
        )
    }

    private func mapped<T>(_ work: () async throws -> T) async throws -> T {
        do {
            return try await work()
        } catch let error as CKError {
            switch error.code {
            case .notAuthenticated, .accountTemporarilyUnavailable: throw ChallengeError.noICloud
            case .permissionFailure: throw ChallengeError.otherAccount
            case .unknownItem: throw ChallengeError.notFound
            case .networkUnavailable, .networkFailure: throw ChallengeError.offline
            case .serverRecordChanged: throw ChallengeError.codeTaken
            default: throw ChallengeError.failed
            }
        }
    }
}

#if DEBUG
/// `-StubChallenges`: everything in memory, with two made-up friends who join
/// any challenge, for screenshots and runs without iCloud.
actor StubChallengeBackend: ChallengeBackend {
    private var challenges: [String: WakeChallenge] = [:]
    private var stored: [String: [ChallengeMember]] = [:]
    private let withFriends: Bool
    private var isOffline = false

    init(withFriends: Bool = true) { self.withFriends = withFriends }

    init(challenge: WakeChallenge, members: [ChallengeMember]) {
        withFriends = false
        challenges = [challenge.code: challenge]
        stored = [challenge.code: members]
    }

    func setOffline(_ value: Bool) { isOffline = value }

    func userID() throws -> String { "me" }

    func create(_ challenge: WakeChallenge) throws {
        if isOffline { throw ChallengeError.offline }
        guard challenges[challenge.code] == nil else { throw ChallengeError.codeTaken }
        challenges[challenge.code] = challenge
        guard withFriends else { return }
        let zone = TimeZone.current.identifier
        let taps = Dictionary(uniqueKeysWithValues: challenge.days.map {
            ($0.key, challenge.wake(on: $0, in: .current).addingTimeInterval(120))
        }.filter { $0.1 < Date() })
        stored[challenge.code] = [
            ChallengeMember(id: "eva", name: "Eva", timeZoneID: zone, firstDay: challenge.firstDay, taps: taps),
            ChallengeMember(id: "tom", name: "Tom", timeZoneID: zone, firstDay: challenge.firstDay),
        ]
    }

    func challenge(code: String) throws -> WakeChallenge {
        if isOffline { throw ChallengeError.offline }
        guard let found = challenges[code] else { throw ChallengeError.notFound }
        return found
    }

    func members(code: String) throws -> [ChallengeMember] {
        if isOffline { throw ChallengeError.offline }
        return stored[code] ?? []
    }

    func save(_ member: ChallengeMember, code: String) throws -> ChallengeMember {
        if isOffline { throw ChallengeError.offline }
        var all = stored[code] ?? []
        let merged = all.first { $0.id == member.id }?.merging(member) ?? member
        all.removeAll { $0.id == member.id }
        stored[code] = all + [merged]
        return merged
    }

    func remove(memberID: String, code: String) throws {
        if isOffline { throw ChallengeError.offline }
        stored[code]?.removeAll { $0.id == memberID }
    }
}
#endif
