import SwiftUI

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
