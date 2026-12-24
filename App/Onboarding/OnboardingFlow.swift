import SwiftUI

/// First run: a short quiz, a plan built around one person on the roster,
/// the paywall, then their alarm. Every step reports to analytics so the
/// funnel shows where people drop.
struct OnboardingFlow: View {
    enum Step: Int, CaseIterable {
        case welcome, goals, currentWake, target, gain, obstacle, plan, paywall, firstAlarm

        var analyticsName: String {
            switch self {
            case .welcome: "welcome"
            case .goals: "goals"
            case .currentWake: "current_wake"
            case .target: "target_hour"
            case .gain: "gain"
            case .obstacle: "obstacle"
            case .plan: "plan"
            case .paywall: "paywall"
            case .firstAlarm: "first_alarm"
            }
        }
    }

    @AppStorage(DefaultsKey.onboardingCompleted) private var hasOnboarded = false
    @State private var step: Step = .welcome
    @State private var answers = QuizAnswers()
    @State private var goingBack = false
    @State private var showJoin = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let people = Person.loadAll()
    private var match: Person? { Quiz.match(answers, people: people) }
    private var accent: AccentSignature {
        guard let match else { return .dawnBand }
        return personAccent(for: match)
    }

    /// The quiz part that shows a progress bar (welcome, paywall and the
    /// alarm step don't).
    private static let quizSteps: [Step] = [.goals, .currentWake, .target, .gain, .obstacle, .plan]

    var body: some View {
        ZStack {
            NebulaBackground()
            HorizonGlow(color: accent.floor, warmth: 0.9)
                .opacity(warmth)
                .animation(.easeInOut(duration: 0.9), value: step)

            VStack(spacing: 0) {
                if Self.quizSteps.contains(step) {
                    topBar
                        .transition(.opacity)
                }
                content
                    .id(step)
                    .transition(stepTransition)
            }
        }
        .animation(reduceMotion ? .easeOut(duration: 0.2) : .spring(response: 0.5, dampingFraction: 0.9), value: step)
        // A friend's code skips the quiz and the price: the invite is why they
        // are here, and joining is free. The board opens on the list screen.
        // Watches the challenge itself, not the sheet: closing the sheet or
        // killing the app halfway must not leave someone with alarms and no board.
        .sheet(isPresented: $showJoin, onDismiss: finishIfJoined) {
            ChallengeView(people: people, joinOnly: true)
        }
        .onChange(of: ChallengeStore.shared.challenge != nil, initial: true) { _, isIn in
            guard isIn else { return }
            if showJoin { showJoin = false } else { finishIfJoined() }
        }
        .onChange(of: step, initial: true) { _, new in
            // Forward moves only, so going back doesn't count a screen twice.
            guard !goingBack else { return }
            Analytics.track(.onboardingStep, ["step": new.analyticsName, "index": new.rawValue])
        }
    }

    private var warmth: Double {
        switch step {
        case .welcome: 0.25
        case .goals, .currentWake: 0.15
        case .target, .gain, .obstacle: 0.4
        case .plan, .paywall, .firstAlarm: 1
        }
    }

    private var stepTransition: AnyTransition {
        if reduceMotion { return .opacity }
        let edge: Edge = goingBack ? .leading : .trailing
        return .asymmetric(
            insertion: .move(edge: edge).combined(with: .opacity),
            removal: .move(edge: edge == .trailing ? .leading : .trailing).combined(with: .opacity)
        )
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            Button {
                back()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")

            QuizProgress(
                // One more than the steps shown: the plan isn't the end.
                fraction: Double((Self.quizSteps.firstIndex(of: step) ?? 0) + 1) / Double(Self.quizSteps.count + 1),
                accent: accent
            )
            .accessibilityElement()
            .accessibilityLabel("Step \((Self.quizSteps.firstIndex(of: step) ?? 0) + 1) of \(Self.quizSteps.count)")

            Color.clear.frame(width: 40, height: 40)
        }
        .padding(.horizontal, 12)
        .padding(.top, 6)
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .welcome:
            WelcomeStep(people: people, onStart: { advance(to: .goals) }, onJoin: { showJoin = true })
        case .goals:
            MultiChoiceStep(
                eyebrow: "YOUR MORNING",
                title: "What would you do with an earlier start?",
                subtitle: "Pick all that fit.",
                options: Quiz.goals,
                selection: $answers.goals,
                accent: accent
            ) {
                Analytics.track(.onboardingAnswer, ["question": "goals", "answer": answers.goals.sorted().joined(separator: ",")])
                advance(to: .currentWake)
            }
        case .currentWake:
            SingleChoiceStep(
                eyebrow: "TODAY",
                title: "When do you get up now?",
                subtitle: nil,
                options: Quiz.currentWake,
                selection: $answers.currentWake,
                accent: accent
            ) {
                Analytics.track(.onboardingAnswer, ["question": "current_wake", "answer": answers.currentWake ?? ""])
                advance(to: .target)
            }
        case .target:
            TargetHourStep(people: people, selection: $answers.targetPersonID, currentWake: answers.currentWake, accent: accent) {
                Analytics.track(.onboardingAnswer, ["question": "target", "answer": answers.targetPersonID ?? ""])
                advance(to: gainMinutes == nil ? .obstacle : .gain)
            }
        case .gain:
            if let match, let gainMinutes {
                GainStep(person: match, minutes: gainMinutes, accent: accent) { advance(to: .obstacle) }
            }
        case .obstacle:
            SingleChoiceStep(
                eyebrow: "BE HONEST",
                title: "What usually stops you?",
                subtitle: nil,
                options: Quiz.obstacles,
                selection: $answers.obstacle,
                accent: accent
            ) {
                Analytics.track(.onboardingAnswer, ["question": "obstacle", "answer": answers.obstacle ?? ""])
                advance(to: .plan)
            }
        case .plan:
            if let match {
                PlanStep(person: match, answers: answers, people: people, accent: accent, onSwitch: { picked in
                    answers.targetPersonID = picked.id
                    Analytics.track(.onboardingAnswer, ["question": "target_switch", "answer": picked.id])
                }) {
                    // Someone who already has access (a 1.0 download or an
                    // active subscription after a reinstall) never sees a
                    // price they don't owe.
                    advance(to: Store.shared.hasAccess ? .firstAlarm : .paywall)
                }
            }
        case .paywall:
            PaywallView(
                context: .onboarding(person: match, answers: answers),
                onUnlocked: { advance(to: .firstAlarm) },
                onClose: { finish() }
            )
        case .firstAlarm:
            if let match {
                FirstAlarmStep(person: match, accent: accent) { finish() }
            }
        }
    }

    private func advance(to next: Step) {
        goingBack = false
        step = next
    }

    private func back() {
        guard let i = Self.quizSteps.firstIndex(of: step) else { return }
        goingBack = true
        var previous = i == 0 ? Step.welcome : Self.quizSteps[i - 1]
        if previous == .gain, gainMinutes == nil { previous = .target }
        step = previous
    }

    /// Minutes a day the pick gains them; nil skips the gain screen.
    private var gainMinutes: Int? {
        guard let match else { return nil }
        return Quiz.minutesEarlier(target: match, currentWake: answers.currentWake)
    }

    private func finishIfJoined() {
        guard ChallengeStore.shared.challenge != nil else { return }
        ChallengeRouter.shared.wantsChallenge = true
        finish()
    }

    private func finish() {
        Analytics.track(.onboardingCompleted, [
            "unlocked": Store.shared.hasAccess,
            "match": match?.id ?? "",
        ])
        if let match { UserDefaults.standard.set(match.id, forKey: DefaultsKey.matchedPersonID) }
        // The onboarding alarm repeats daily; the next ones default to that too.
        if UserDefaults.standard.object(forKey: DefaultsKey.repeatsDaily) == nil {
            UserDefaults.standard.set(true, forKey: DefaultsKey.repeatsDaily)
        }
        withAnimation(.easeInOut(duration: 0.6)) { hasOnboarded = true }
    }
}

// MARK: - Progress

private struct QuizProgress: View {
    let fraction: Double
    let accent: AccentSignature

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.12))
                Capsule()
                    .fill(LinearGradient(colors: [accent.primary, accent.glow], startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(8, geo.size.width * fraction))
                    .shadow(color: accent.glow.opacity(0.6), radius: 4)
            }
        }
        .frame(height: 5)
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: fraction)
    }
}

// MARK: - Shared pieces

struct StepHeader: View {
    let eyebrow: String
    let title: Text
    let subtitle: String?

    init(eyebrow: String, title: String, subtitle: String?) {
        self.eyebrow = eyebrow
        self.title = Text(title)
        self.subtitle = subtitle
    }

    init(eyebrow: String, styledTitle: Text, subtitle: String?) {
        self.eyebrow = eyebrow
        self.title = styledTitle
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Eyebrow(text: eyebrow)
            title
                .scaledFont(32, relativeTo: .largeTitle, design: .serif)
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle)
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PrimaryButton: View {
    let title: String
    let accent: AccentSignature
    var enabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .litCapsule(accent)
                .opacity(enabled ? 1 : 0.5)
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .disabled(!enabled)
        .sensoryFeedback(.selection, trigger: enabled)
    }
}

/// "Hold to commit": the capsule fills while pressed and fires after a
/// second. A small, deliberate yes before the price (research: Wayk,
/// RiseGuide). VoiceOver activates it directly.
struct HoldButton: View {
    let title: String
    let accent: AccentSignature
    var duration: Double = 1.0
    let action: () -> Void

    @State private var progress: CGFloat = 0
    @State private var fired = false

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "hand.tap.fill")
                .accessibilityHidden(true)
            Text(title)
        }
            .font(.headline)
            .foregroundStyle(Color.nebulaVoid)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background {
                ZStack(alignment: .leading) {
                    LitCapsuleFill(accent: accent)
                    GeometryReader { geo in
                        Capsule(style: .continuous)
                            .fill(accent.glow.opacity(0.75))
                            .frame(width: max(geo.size.height, geo.size.width * progress))
                            .opacity(progress > 0 ? 1 : 0)
                    }
                }
            }
            .clipShape(Capsule(style: .continuous))
            .shadow(color: accent.glow.opacity(0.25 + 0.4 * progress), radius: 24, x: 0, y: 10)
            .scaleEffect(1 - 0.02 * progress)
            .contentShape(Capsule(style: .continuous))
            .onLongPressGesture(minimumDuration: duration, maximumDistance: 40) {
                fire()
            } onPressingChanged: { pressing in
                guard !fired else { return }
                withAnimation(pressing ? .linear(duration: duration) : .easeOut(duration: 0.25)) {
                    progress = pressing ? 1 : 0
                }
            }
            .sensoryFeedback(.success, trigger: fired)
            .accessibilityElement()
            .accessibilityLabel(title)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { fire() }
    }

    private func fire() {
        guard !fired else { return }
        fired = true
        progress = 1
        action()
    }
}

struct OptionCard: View {
    let option: Quiz.Option
    let selected: Bool
    let accent: AccentSignature
    var multi = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                if let symbol = option.symbol {
                    Image(systemName: symbol)
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(selected ? accent.glow : .white.opacity(0.65))
                        .frame(width: 26)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(option.title)
                        .font(option.isTime ? .system(.body, design: .rounded).weight(.medium) : .body.weight(.medium))
                        .foregroundStyle(.white)
                    if let detail = option.detail {
                        Text(detail)
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.55))
                    }
                }
                Spacer(minLength: 8)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(selected ? accent.glow : .white.opacity(0.25))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, option.detail == nil ? 17 : 14)
            .glassSurface(cornerRadius: 20, materialOpacity: selected ? 0.7 : 0.45, borderOpacity: selected ? 0 : 0.08)
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(accent.glow.opacity(selected ? 0.8 : 0), lineWidth: 1.2)
            )
            .contentShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(PressStyle(scale: 0.985))
        .sensoryFeedback(.selection, trigger: selected)
        .accessibilityIdentifier("option-\(option.id)")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Header on top, options in a scroll view, the button pinned at the bottom.
struct QuestionLayout<Options: View>: View {
    let header: StepHeader
    let buttonTitle: String
    let accent: AccentSignature
    let canContinue: Bool
    @ViewBuilder let options: () -> Options
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    header
                    VStack(spacing: 10) { options() }
                }
                .padding(.horizontal, 24)
                .padding(.top, 18)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)

            PrimaryButton(title: buttonTitle, accent: accent, enabled: canContinue, action: onContinue)
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
        }
    }
}

struct MultiChoiceStep: View {
    let eyebrow: String
    let title: String
    let subtitle: String?
    let options: [Quiz.Option]
    @Binding var selection: Set<String>
    let accent: AccentSignature
    let onContinue: () -> Void

    var body: some View {
        QuestionLayout(
            header: StepHeader(eyebrow: eyebrow, title: title, subtitle: subtitle),
            buttonTitle: "Continue",
            accent: accent,
            canContinue: !selection.isEmpty
        ) {
            ForEach(options) { option in
                OptionCard(option: option, selected: selection.contains(option.id), accent: accent, multi: true) {
                    if selection.contains(option.id) { selection.remove(option.id) } else { selection.insert(option.id) }
                }
            }
        } onContinue: { onContinue() }
    }
}

struct SingleChoiceStep: View {
    let eyebrow: String
    let title: String
    let subtitle: String?
    let options: [Quiz.Option]
    @Binding var selection: String?
    let accent: AccentSignature
    let onContinue: () -> Void

    var body: some View {
        QuestionLayout(
            header: StepHeader(eyebrow: eyebrow, title: title, subtitle: subtitle),
            buttonTitle: "Continue",
            accent: accent,
            canContinue: selection != nil
        ) {
            ForEach(options) { option in
                OptionCard(option: option, selected: selection == option.id, accent: accent) {
                    selection = option.id
                }
            }
        } onContinue: { onContinue() }
    }
}
