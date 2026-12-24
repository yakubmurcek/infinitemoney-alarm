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
