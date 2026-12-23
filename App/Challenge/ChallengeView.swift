import SwiftUI

/// The wake-up challenge sheet: start one or enter a code, then the board.
struct ChallengeView: View {
    let people: [Person]
    /// From the welcome screen: only the code entry.
    var joinOnly = false

    @State private var store = ChallengeStore.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            NebulaBackground()
            if store.challenge != nil, !joinOnly {
                ChallengeBoard(store: store, people: people)
            } else {
                ChallengeStart(store: store, people: people.filter { $0.dynamicOffsetMinutes == nil }, joinOnly: joinOnly)
            }
        }
        .overlay(alignment: .topTrailing) {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: 38, height: 38)
                    .glassSurface(cornerRadius: 19, materialOpacity: 0.35, borderOpacity: 0.06)
            }
            .accessibilityLabel("Close")
            .padding(16)
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Start or join

struct ChallengeStart: View {
    let store: ChallengeStore
    let people: [Person]
    let joinOnly: Bool
    /// Fixed by snapshot tests; the real purchase state otherwise.
    var accessOverride: Bool?
    private var hasAccess: Bool { accessOverride ?? Store.shared.hasAccess }

    @AppStorage(DefaultsKey.matchedPersonID) private var matchedID = ""
    @State private var isJoining = false
    @State private var pickedID = ""
    @State private var name = ""
    @State private var stake = ""
    @State private var code = ""
    @State private var found: (challenge: WakeChallenge, members: [ChallengeMember])?
    @State private var isBusy = false
    @State private var problem: String?
    @State private var showPaywall = false

    private var picked: Person? { people.first { $0.id == pickedID } ?? people.first }
    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 10) {
                    Eyebrow(text: "7 MORNINGS")
                    Text(isJoining ? "Join your friend" : "Bet a friend you'll wake up")
                        .scaledFont(34, relativeTo: .largeTitle, design: .serif)
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text("Tap \"I'm up\" within 10 minutes of the alarm. Miss it and everyone sees NGMI.")
                        .font(.callout)
                        .foregroundStyle(.white.opacity(0.65))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 28)

                if isJoining { joinForm } else { createForm }

                if let problem {
                    Text(problem)
                        .font(.footnote)
                        .foregroundStyle(Color.accentRose)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("challengeProblem")
                }

                if !joinOnly {
                    Button(isJoining ? "Start your own instead" : "I have a code") {
                        problem = nil
                        withAnimation(.easeOut(duration: 0.25)) { isJoining.toggle() }
                    }
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.accentPeach)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("challengeSwitchMode")
                }

                Text("Your first name and wake-ups are shared through Apple's iCloud with people who have the code. Leaving deletes yours.")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .interactiveDismissDisabled(isBusy)
        .onAppear {
            isJoining = joinOnly
            if pickedID.isEmpty { pickedID = people.contains { $0.id == matchedID } ? matchedID : people.first?.id ?? "" }
            if name.isEmpty { name = store.savedName }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(context: .list(person: picked), onUnlocked: { showPaywall = false }, onClose: { showPaywall = false })
        }
    }

    @ViewBuilder private var createForm: some View {
        VStack(alignment: .leading, spacing: 10) {
            Eyebrow(text: "WAKE LIKE", size: 10)
            ScrollView(.horizontal) {
                HStack(spacing: 10) {
                    ForEach(people) { person in
                        PersonChip(person: person, isPicked: person.id == picked?.id) { pickedID = person.id }
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
        }
        ChallengeField(title: "AT STAKE", prompt: "Loser buys breakfast", text: $stake, limit: WakeChallenge.maxStake)
            .accessibilityIdentifier("challengeStake")
        nameField
        PrimaryButton(
            title: isBusy ? "Starting…" : hasAccess ? "Start the challenge" : "Unlock to start",
            accent: picked.map { personAccent(for: $0) } ?? .dawnBand,
            enabled: !isBusy && (!trimmedName.isEmpty || !hasAccess)
        ) {
            guard hasAccess else { showPaywall = true; return }
            guard let picked else { return }
            run {
                try await store.create(person: picked, stake: stake, name: name)
                Analytics.track(.challengeCreated, ["person": picked.id])
            }
        }
        .accessibilityIdentifier("challengeCreate")
    }

    @ViewBuilder private var joinForm: some View {
        ChallengeField(title: "CODE", prompt: "6 letters and numbers", text: $code, limit: 12, isCode: true)
            .accessibilityIdentifier("challengeCode")
            .onChange(of: code) { found = nil }
        if let found {
            VStack(alignment: .leading, spacing: 6) {
                Styled.sentence([.plain("Up at "), .time(Clock.spoken(found.challenge.timeText)), .plain(" for 7 mornings.")], size: 22)
                    .scaledFont(22, relativeTo: .title2, design: .serif)
                    .foregroundStyle(.white)
                if !found.challenge.stake.isEmpty {
                    Text("At stake: \(found.challenge.stake)").font(.callout).foregroundStyle(.white.opacity(0.75))
                }
                if !found.members.isEmpty {
                    Text("In so far: \(found.members.map(\.name).sorted().formatted(.list(type: .and)))")
                        .font(.footnote).foregroundStyle(.white.opacity(0.6))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .glassSurface(cornerRadius: 20)
            nameField
            PrimaryButton(title: isBusy ? "Joining…" : "I'm in", accent: .dawnBand, enabled: !isBusy && !trimmedName.isEmpty) {
                run {
                    try await store.join(found.challenge, name: name)
                    Analytics.track(.challengeJoined, ["person": found.challenge.personID])
                }
            }
            .accessibilityIdentifier("challengeJoin")
        } else {
            PrimaryButton(title: isBusy ? "Looking…" : "Find the challenge", accent: .dawnBand, enabled: !isBusy && WakeChallenge.normalizedCode(code) != nil) {
                guard let code = WakeChallenge.normalizedCode(code) else { return }
                run { found = try await store.preview(code: code) }
            }
            .accessibilityIdentifier("challengeFind")
        }
    }

    private var nameField: some View {
        ChallengeField(title: "YOUR FIRST NAME", prompt: "What friends call you", text: $name, limit: WakeChallenge.maxName)
            .accessibilityIdentifier("challengeName")
    }

    private func run(_ work: @escaping @MainActor () async throws -> Void) {
        guard !isBusy else { return }
        isBusy = true
        problem = nil
        Task {
            defer { isBusy = false }
            do { try await work() } catch {
                problem = (error as? LocalizedError)?.errorDescription ?? ChallengeError.failed.errorDescription
            }
        }
    }
}

private struct PersonChip: View {
    let person: Person
    let isPicked: Bool
    let action: () -> Void

    var body: some View {
        let accent = personAccent(for: person)
        Button(action: action) {
            VStack(spacing: 6) {
                PersonAvatar(person: person, accent: accent)
                Text(person.wakeTime)
                    .font(.system(.body, design: .rounded).weight(.medium).monospacedDigit())
                    .foregroundStyle(.white)
                Text(person.name)
                    .font(.system(.caption, design: .serif).italic())
                    .foregroundStyle(.white.opacity(0.65))
                    .lineLimit(1)
            }
            .frame(width: 104)
            .padding(.vertical, 12)
            .glassSurface(cornerRadius: 20)
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(accent.primary.opacity(isPicked ? 0.9 : 0), lineWidth: 1.5))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }
}

private struct ChallengeField: View {
    let title: String
    let prompt: String
    @Binding var text: String
    let limit: Int
    var isCode = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: title, size: 10)
                .accessibilityHidden(true)
            TextField("", text: $text, prompt: Text(prompt).foregroundColor(.white.opacity(0.35)))
                .font(isCode ? .system(.title2, design: .rounded).weight(.medium).monospaced() : .body)
                .foregroundStyle(.white)
                .tint(.accentPeach)
                .autocorrectionDisabled()
                .textInputAutocapitalization(isCode ? .characters : .sentences)
                .submitLabel(.done)
                .accessibilityLabel(title.capitalized)
                .padding(.vertical, 14)
                .padding(.horizontal, 16)
                .glassSurface(cornerRadius: 18)
                .onChange(of: text) { _, new in
                    if new.count > limit { text = String(new.prefix(limit)) }
                }
        }
    }
}

// MARK: - Board

private struct ChallengeBoard: View {
    let store: ChallengeStore
    let people: [Person]
    @State private var confirmLeave = false
    @State private var leaveNote: String?

    var body: some View {
        // Windows open and close by the clock, not by an event.
        TimelineView(.periodic(from: .now, by: 5)) { context in
            ChallengeBoardContent(store: store, people: people, now: context.date) { confirmLeave = true }
        }
        .task {
            while !Task.isCancelled {
                await store.refresh()
                try? await Task.sleep(for: .seconds(20))
            }
        }
        .confirmationDialog("Leave this challenge?", isPresented: $confirmLeave, titleVisibility: .visible) {
            Button("Leave and delete my mornings", role: .destructive) {
                Task {
                    do {
                        try await store.leave()
                        Analytics.track(.challengeLeft)
                    } catch { leaveNote = "An alarm couldn't be turned off. Try again in a moment." }
                }
            }
        } message: {
            Text("The alarms stop now. Your name and wake-ups are deleted for everyone, as soon as you're online.")
        }
        .alert("Couldn't leave", isPresented: Binding(get: { leaveNote != nil }, set: { if !$0 { leaveNote = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(leaveNote ?? "")
        }
    }
}

/// The board at one instant, so snapshot tests can fix the clock.
struct ChallengeBoardContent: View {
    let store: ChallengeStore
    let people: [Person]
    let now: Date
    let onLeave: () -> Void

    var body: some View {
        if let challenge = store.challenge, let me = store.me {
            board(challenge, me: me)
        }
    }

    private func board(_ challenge: WakeChallenge, me: ChallengeMember) -> some View {
        let person = people.first { $0.id == challenge.personID }
        let accent = person.map { personAccent(for: $0) } ?? .dawnBand
        let result = ChallengeResult.of(challenge, members: store.members, at: now)
        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    Eyebrow(text: ChallengeText.dayLabel(challenge, me: me, now: now))
                    Group {
                        if let person {
                            Styled.wakeLike(time: Clock.spoken(challenge.timeText), name: person.name, size: 32)
                        } else {
                            Styled.sentence([.plain("Wake at "), .time(Clock.spoken(challenge.timeText)), .plain(".")], size: 32)
                        }
                    }
                    .scaledFont(32, relativeTo: .largeTitle, design: .serif)
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.trailing, 30)
                    if !challenge.stake.isEmpty {
                        Text("At stake: \(challenge.stake)")
                            .font(.callout)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }
                .padding(.top, 28)

                if let result {
                    Text(ChallengeText.result(result, stake: challenge.stake))
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .glassSurface(cornerRadius: 20)
                        .accessibilityIdentifier("challengeResult")
                } else {
                    TapPanel(store: store, challenge: challenge, me: me, accent: accent, now: now)
                }

                if let alarm = store.alarmProblem, result == nil {
                    Label(alarm, systemImage: "bell.slash.fill")
                        .font(.footnote)
                        .foregroundStyle(Color.accentRose)
                }

                VStack(spacing: 0) {
                    ForEach(store.members) { member in
                        MemberRow(member: member, challenge: challenge, isMe: member.id == me.id, accent: accent, now: now, isFinished: result != nil)
                        if member.id != store.members.last?.id { Divider().overlay(.white.opacity(0.08)) }
                    }
                }
                .padding(.horizontal, 16)
                .glassSurface(cornerRadius: 24)

                if let error = store.refreshError {
                    Text(ChallengeText.outOfDate(error, needsSync: store.needsSync))
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.6))
                }

                if result == nil {
                    ShareLink(item: ChallengeText.invite(challenge)) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(store.members.count == 1 ? "Invite a friend" : "Invite more friends").font(.body.weight(.semibold))
                                Text("Code \(challenge.code)").font(.system(.footnote, design: .monospaced)).foregroundStyle(.white.opacity(0.65))
                            }
                            Spacer()
                            Image(systemName: "square.and.arrow.up").foregroundStyle(accent.primary)
                        }
                        .foregroundStyle(.white)
                        .padding(16)
                        .glassSurface(cornerRadius: 20)
                    }
                    .accessibilityIdentifier("challengeInvite")
                }

                Button(result == nil ? "Leave the challenge" : "Done, start a new one") {
                    if result == nil { onLeave() } else { Task { await store.finish() } }
                }
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.55))
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("challengeLeave")
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .scrollIndicators(.hidden)
        .refreshable { await store.refresh() }
    }
}

/// The button of the whole feature, live only while the window is open.
private struct TapPanel: View {
    let store: ChallengeStore
    let challenge: WakeChallenge
    let me: ChallengeMember
    let accent: AccentSignature
    let now: Date
    @State private var taps = 0

    var body: some View {
        Group {
            if let day = store.dayToTap(at: now) {
                VStack(spacing: 10) {
                    Button {
                        taps += 1
                        Task {
                            if await store.tapUp() { Analytics.track(.challengeTapped) }
                        }
                    } label: {
                        Text("I'm up")
                            .font(.system(.title, design: .rounded).weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 26)
                            .litCapsule(accent)
                    }
                    .buttonStyle(PressStyle(scale: 0.96))
                    .accessibilityIdentifier("challengeImUp")
                    Text("Tap by \(challenge.window(on: day, in: me.timeZone).upperBound.formatted(date: .omitted, time: .shortened))")
                        .font(.footnote.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.7))
                }
            } else {
                Text(ChallengeText.status(challenge, me: me, now: now))
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .glassSurface(cornerRadius: 20)
                    .accessibilityIdentifier("challengeStatus")
            }
        }
        .sensoryFeedback(.success, trigger: taps)
    }
}

struct MemberRow: View {
    let member: ChallengeMember
    let challenge: WakeChallenge
    let isMe: Bool
    let accent: AccentSignature
    let now: Date
    /// The score instead of the last morning's time.
    var isFinished = false

    private var score: String {
        let joined = challenge.days.filter { $0 >= member.firstDay }.count
        return "\(member.made(of: challenge)) of \(joined)"
    }

    var body: some View {
        let latest = member.latest(of: challenge, at: now)
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text(isMe ? "\(member.name) (you)" : member.name)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    ForEach(challenge.days, id: \.self) { day in
                        dot(member.morning(day, of: challenge, at: now))
                    }
                }
            }
            Spacer(minLength: 8)
            Text(isFinished ? score : ChallengeText.badge(latest, in: member.timeZone))
                .font(.system(.subheadline, design: .rounded).weight(.bold))
                .foregroundStyle(latest == .ngmi && !isFinished ? Color.accentRose : .white.opacity(latest == .ahead ? 0.5 : 0.95))
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(member.name), \(ChallengeText.spokenBadge(latest, in: member.timeZone)), \(member.made(of: challenge)) mornings made, \(member.missed(of: challenge, at: now)) missed")
    }

    @ViewBuilder private func dot(_ morning: ChallengeMember.Morning) -> some View {
        switch morning {
        case .up: Circle().fill(accent.primary).frame(width: 12, height: 12)
        case .ngmi:
            Image(systemName: "xmark").font(.system(size: 9, weight: .black)).foregroundStyle(Color.accentRose).frame(width: 12, height: 12)
        case .waiting: Circle().strokeBorder(accent.primary, lineWidth: 2).frame(width: 12, height: 12)
        case .ahead: Circle().strokeBorder(.white.opacity(0.25), lineWidth: 1).frame(width: 12, height: 12)
        case .notIn: Circle().fill(.white.opacity(0.12)).frame(width: 4, height: 4).frame(width: 12, height: 12)
        }
    }
}

// MARK: - Words

enum ChallengeText {
    static let appLink = "https://apps.apple.com/app/id6817108927"

    static func invite(_ challenge: WakeChallenge) -> String {
        let stake = challenge.stake.isEmpty ? "" : " At stake: \(challenge.stake)."
        return "I bet you can't wake up at \(Clock.spoken(challenge.timeText)) for 7 mornings.\(stake) Get Sleep Like CEO and enter code \(challenge.code): \(appLink)"
    }

    static func outOfDate(_ error: ChallengeError, needsSync: Bool) -> String {
        if error == .noICloud || error == .otherAccount { return error.errorDescription ?? "" }
        return needsSync
            ? "Your tap is saved and goes out when you're back online."
            : "Can't reach your friends right now. This may be out of date."
    }

    /// In the friend's own zone: up at 5:31 in New York is 5:31, wherever you read it.
    static func badge(_ morning: ChallengeMember.Morning, in zone: TimeZone) -> String {
        switch morning {
        case .up(let at): "Up \(at.formatted(Date.FormatStyle(date: .omitted, time: .shortened, timeZone: zone)))"
        case .ngmi: "NGMI"
        case .waiting: "Not up yet"
        case .ahead, .notIn: "Ready"
        }
    }

    static func spokenBadge(_ morning: ChallengeMember.Morning, in zone: TimeZone) -> String {
        morning == .ngmi ? "not gonna make it" : badge(morning, in: zone)
    }

    static func dayLabel(_ challenge: WakeChallenge, me: ChallengeMember, now: Date) -> String {
        if challenge.isOver(at: now, in: me.timeZone) { return "FINISHED" }
        let today = ChallengeDay(now, in: me.timeZone)
        guard let index = challenge.days.firstIndex(of: today) else { return "STARTS TOMORROW" }
        return "DAY \(index + 1) OF \(WakeChallenge.length)"
    }

    static func status(_ challenge: WakeChallenge, me: ChallengeMember, now: Date) -> String {
        let today = ChallengeDay(now, in: me.timeZone)
        let wake = Clock.spoken(challenge.timeText)
        let next = challenge.days.first { me.morning($0, of: challenge, at: now) == .ahead }
        // Past midnight, or before the first morning: only the next alarm matters.
        if let next, next == today || me.latest(of: challenge, at: now) == .ahead {
            return "Next: \(wake) \(next == today ? "today" : "tomorrow"). You can tap in from 30 minutes before."
        }
        if case .up = me.latest(of: challenge, at: now) {
            return next == nil ? "You made it. That was the last morning." : "You made it. Same time tomorrow."
        }
        return next == nil ? "NGMI on the last morning." : "NGMI today. Everyone can see it. Tomorrow counts again."
    }

    static func result(_ result: ChallengeResult, stake: String) -> String {
        switch result {
        case .everyoneMadeIt: return "Everyone made all 7. Nobody owes anything."
        case .owes(let names):
            let who = names.formatted(.list(type: .and))
            return stake.isEmpty ? "\(who) missed the most mornings." : "\(who) missed the most mornings. At stake: \(stake)."
        }
    }
}

// MARK: - List card

/// The challenge on the main screen: an invitation, today's state, or, while
/// the window is open, the way to the tap.
struct ChallengeCard: View {
    let store: ChallengeStore
    let now: Date
    let action: () -> Void

    private var isOpen: Bool { store.dayToTap(at: now) != nil }

    private var title: String {
        guard store.challenge != nil else { return "Bet a friend you'll wake up" }
        return isOpen ? "Tap in now" : "Wake-up challenge"
    }

    private var line: String {
        guard let challenge = store.challenge, let me = store.me else { return "7 mornings. Miss one and they all see it." }
        if isOpen { return "Your friends are watching." }
        if challenge.isOver(at: now, in: me.timeZone) { return "Finished. See who owes what." }
        return ChallengeText.status(challenge, me: me, now: now)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: isOpen ? "hand.tap.fill" : "person.2.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color.accentPeach)
                    .frame(width: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.body.weight(.semibold)).foregroundStyle(.white)
                    Text(line)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 6)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.white.opacity(0.4))
            }
            .padding(16)
            .glassSurface(cornerRadius: 20)
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.accentPeach.opacity(isOpen ? 0.9 : 0), lineWidth: 1.5))
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier("challengeCard")
    }
}
