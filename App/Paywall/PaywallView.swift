import StoreKit
import SwiftUI

/// The subscription screen. Everything Guideline 3.1.2 asks for is on it:
/// each plan's title, length and price, what the trial turns into, Restore,
/// and the Terms of Use (Apple's standard EULA) and Privacy Policy links.
struct PaywallView: View {
    enum Context {
        case onboarding(person: Person?, answers: QuizAnswers)
        case feature(person: Person)
        case list(person: Person?)

        var analyticsName: String {
            switch self {
            case .onboarding: "onboarding"
            case .feature: "set_alarm"
            case .list: "list_banner"
            }
        }

        var person: Person? {
            switch self {
            case .onboarding(let person, _): person
            case .feature(let person): person
            case .list(let person): person
            }
        }
    }

    let context: Context
    let onUnlocked: () -> Void
    let onClose: () -> Void

    @State private var store = Store.shared
    @State private var selectedID: String = Store.ProductID.annual
    @State private var busy = false
    @State private var message: String?
    @State private var showClose = false
    /// `onUnlocked` runs once, whether access came from the buy button,
    /// Restore, or was already there when the paywall opened.
    @State private var didUnlock = false
    @Environment(\.openURL) private var openURL

    private var isOnboarding: Bool {
        if case .onboarding = context { return true }
        return false
    }

    private var accent: AccentSignature {
        context.person.map { personAccent(for: $0) } ?? .dawnBand
    }

    private var plans: [PaywallPlan] { store.plans }
    private var selected: PaywallPlan? { plans.first { $0.id == selectedID } ?? plans.first }

    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 12) {
                        header
                        benefits
                        PlanTimeline(plan: selected, accent: accent)
                        planPicker
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 52)
                    .padding(.bottom, 14)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)

                footer
            }

            topBar

        }
        .animation(.easeOut(duration: 0.3), value: message)
        .background {
            ZStack {
                NebulaBackground()
                HorizonGlow(color: accent.floor, warmth: 1)
            }
            .ignoresSafeArea()
        }
        .task {
            Analytics.track(.paywallShown, ["source": context.analyticsName, "person": context.person?.id ?? ""])
            if store.loadState != .loaded { await store.loadProducts() }
        }
        .task {
            // Opened on purpose (a locked alarm, the banner): the way out is
            // there at once. In onboarding it waits a moment, on its own
            // timer so a slow product load can't hide it.
            if isOnboarding { try? await Task.sleep(for: .seconds(2.5)) }
            withAnimation(.easeOut(duration: 0.4)) { showClose = true }
        }
        .task(id: message) {
            guard message != nil else { return }
            try? await Task.sleep(for: .seconds(4))
            message = nil
        }
        .onChange(of: store.hasAccess, initial: true) { _, unlocked in
            if unlocked, !didUnlock { didUnlock = true; onUnlocked() }
        }
    }

    // MARK: Sections

    private var topBar: some View {
        HStack {
            Button {
                Analytics.track(.purchaseCancelled, ["where": "close", "source": context.analyticsName])
                onClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.55))
                    .frame(width: 36, height: 36)
                    .glassSurface(cornerRadius: 18, materialOpacity: 0.35, borderOpacity: 0.06)
                    .frame(width: 48, height: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .opacity(showClose ? 1 : 0)
            .allowsHitTesting(showClose)
            .accessibilityLabel("Close")
            .accessibilityIdentifier("paywallClose")
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.top, 4)
    }

    private var header: some View {
        VStack(spacing: 10) {
            if let person = context.person {
                AlarmMock(person: person, accent: accent)
            }
            headline
                .scaledFont(26, relativeTo: .title, design: .serif)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("paywallHeadline")
            Text(subheadline)
                .font(.callout)
                .foregroundStyle(.white.opacity(0.68))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var headline: Text {
        if let person = context.person {
            return Styled.wakeLike(time: Clock.spoken(person.wakeTime), name: person.name, size: 26)
        }
        return Text("Wake up like the people you admire.")
    }

    private var subheadline: String {
        if selected?.trialDays != nil {
            return "Try every routine free. No payment due now."
        }
        return "Every routine, every alarm, every bedtime."
    }

    /// What Pro is, on every plan: App Review looks for it (3.1.2).
    private var benefits: some View {
        VStack(alignment: .leading, spacing: 7) {
            BenefitRow(symbol: "alarm.fill", text: "A real alarm at their minute every morning, even on silent", accent: accent)
            BenefitRow(symbol: "moon.stars.fill", text: "Switch to anyone, any day, with their bedtime", accent: accent)
            BenefitRow(symbol: "person.2.fill", text: "New people added as we research them", accent: accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 6)
    }

    @ViewBuilder
    private var planPicker: some View {
        if plans.isEmpty {
            VStack(spacing: 10) {
                if store.loadState == .failed {
                    Text("Couldn't reach the App Store.")
                        .font(.callout)
                        .foregroundStyle(.white.opacity(0.7))
                    Button("Try again") { Task { await store.loadProducts() } }
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(accent.glow)
                } else {
                    ProgressView().tint(.white)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 120)
        } else {
            VStack(spacing: 8) {
                ForEach(plans) { plan in
                    PlanCard(plan: plan, selected: plan.id == selected?.id, accent: accent) {
                        selectedID = plan.id
                        Analytics.track(.planSelected, ["product": plan.id])
                    }
                }
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 8) {
            if let message {
                Text(message)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(accent.glow)
                    .multilineTextAlignment(.center)
                    .transition(.opacity)
                    .accessibilityIdentifier("paywallMessage")
            }
            if let selected {
                Text(selected.termsLine)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.white.opacity(0.82))
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("paywallTerms")
            }
            Button {
                Task { await buy() }
            } label: {
                ZStack {
                    Text(ctaTitle)
                        .font(.headline)
                        .opacity(busy ? 0 : 1)
                    if busy { ProgressView().tint(.white) }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .litCapsule(accent)
            }
            .buttonStyle(PressStyle(scale: 0.98))
            .disabled(busy || selected == nil)
            .accessibilityIdentifier("paywallBuy")

            if let selected {
                Text(selected.renewalLine)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 18) {
                Button("Terms of Use") { openURL(Legal.terms) }
                Button("Privacy Policy") { openURL(Legal.privacy) }
                Button("Restore") { Task { await restore() } }
                    .accessibilityIdentifier("paywallRestore")
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.white.opacity(0.55))

            Text("Cartoon portraits. Not affiliated with anyone shown.")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.38))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 22)
        .padding(.top, 10)
        .padding(.bottom, 4)
        .background(
            LinearGradient(colors: [.clear, Color.nebulaVoid.opacity(0.85)], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
        )
    }

    private var ctaTitle: String {
        guard let selected else { return "Continue" }
        if let days = selected.trialDays { return days == 7 ? "Start my free week" : "Start \(days)-day free trial" }
        return "Subscribe for \(selected.price)/\(selected.unit)"
    }

    // MARK: Actions

    private func buy() async {
        guard let plan = selected, !busy else { return }
        busy = true
        message = nil
        defer { busy = false }
        Analytics.track(.purchaseStarted, ["product": plan.id, "source": context.analyticsName])
        let outcome = await store.purchase(planID: plan.id)
        switch outcome {
        case .success:
            Analytics.track(.purchaseCompleted, ["product": plan.id, "trial": plan.trialDays != nil])
            if let days = plan.trialDays {
                Analytics.track(.trialStarted, ["product": plan.id])
                // Outside onboarding there's no reminder toggle: the paywall
                // promised one, so ask now (onboarding asks on the next step).
                if !isOnboarding {
                    await TrialReminder.schedule(trialDays: days, price: "\(plan.price)/\(plan.unit)")
                }
            }
            if !didUnlock { didUnlock = true; onUnlocked() }
        case .cancelled:
            Analytics.track(.purchaseCancelled, ["product": plan.id, "where": "sheet"])
        case .pending:
            message = "Waiting for approval. You'll get access as soon as it goes through."
        case .failed(let reason):
            Analytics.track(.purchaseFailed, ["product": plan.id, "reason": reason])
            message = "The purchase didn't go through. \(reason)"
        }
    }

    private func restore() async {
        guard !busy else { return }
        busy = true
        message = nil
        defer { busy = false }
        Analytics.track(.restoreTapped, ["source": context.analyticsName])
        let outcome = await store.restore()
        Analytics.track(.restoreFinished, ["result": "\(outcome)"])
        switch outcome {
        case .restored: if !didUnlock { didUnlock = true; onUnlocked() }
        case .nothingToRestore: message = "No active subscription found for this Apple Account."
        case .failed(let reason): message = "Restore didn't work. \(reason)"
        }
    }
}

// MARK: - Pieces

/// What they're paying for, drawn like the alarm itself: the time, whose
/// morning, tomorrow.
private struct AlarmMock: View {
    let person: Person
    let accent: AccentSignature

    var body: some View {
        HStack(spacing: 12) {
            PersonAvatar(person: person, accent: accent, size: 38)
            VStack(alignment: .leading, spacing: 0) {
                Text(person.name)
                    .font(.system(.subheadline, design: .serif).italic())
                    .foregroundStyle(.white.opacity(0.85))
                Text(person.source.map { "Every day · \($0)" } ?? "Every day")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            Text(person.wakeTime)
                .font(.system(size: 34, weight: .light, design: .rounded).monospacedDigit())
                .foregroundStyle(.white)
            Image(systemName: "alarm.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(accent.glow)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 5)
        .glassSurface(cornerRadius: 20, materialOpacity: 0.55, borderOpacity: 0.1)
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(accent.glow.opacity(0.35), lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}

private struct BenefitRow: View {
    let symbol: String
    let text: String
    let accent: AccentSignature

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .foregroundStyle(accent.glow)
                .frame(width: 22)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Today, the reminder, the first charge, by weekday: what a free trial
/// actually does. The monthly plan gets the same three steps without a trial.
private struct PlanTimeline: View {
    let plan: PaywallPlan?
    let accent: AccentSignature

    private struct Step: Identifiable {
        let id: Int
        let symbol: String
        let title: String
        let detail: String
    }

    private var steps: [Step] {
        guard let plan else { return [] }
        if let days = plan.trialDays {
            let now = Date()
            let remind = TrialReminder.fireDate(trialDays: days, from: now) ?? now
            let end = now.addingTimeInterval(TimeInterval(days) * 86_400)
            return [
                Step(id: 0, symbol: "lock.open.fill", title: "Today", detail: "Full access, $0"),
                Step(id: 1, symbol: "bell.fill", title: remind.formatted(.dateTime.weekday(.wide)), detail: "We remind you"),
                Step(id: 2, symbol: "star.fill", title: end.formatted(.dateTime.weekday(.wide)), detail: "\(plan.price)/\(plan.unit) starts"),
            ]
        }
        return [
            Step(id: 0, symbol: "lock.open.fill", title: "Today", detail: "Everything unlocked"),
            Step(id: 1, symbol: "arrow.clockwise", title: "Every month", detail: "\(plan.price), renews"),
            Step(id: 2, symbol: "xmark", title: "Anytime", detail: "Cancel in Settings"),
        ]
    }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(steps) { step in
                VStack(spacing: 6) {
                    ZStack {
                        Circle().fill(Color.nebulaVoid)
                        Circle().fill(accent.primary.opacity(0.25))
                        Image(systemName: step.symbol)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(accent.glow)
                    }
                    .frame(width: 30, height: 30)
                    Text(step.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    Text(step.detail)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.62))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .background(alignment: .top) {
            Rectangle()
                .fill(accent.primary.opacity(0.35))
                .frame(height: 2)
                .padding(.horizontal, 60)
                .padding(.top, 14)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity)
        .glassSurface(cornerRadius: 22)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("paywallTimeline")
    }
}

private struct PlanCard: View {
    let plan: PaywallPlan
    let selected: Bool
    let accent: AccentSignature
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(selected ? accent.glow : .white.opacity(0.3))
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(plan.title)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.white)
                        if let badge = plan.badge {
                            Text(badge)
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(Color.nebulaVoid)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(accent.glow))
                        }
                    }
                    Text(plan.detail)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.6))
                }
                Spacer(minLength: 6)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(plan.price)
                        .font(.system(.headline, design: .rounded).monospacedDigit())
                        .foregroundStyle(.white)
                    Text("per \(plan.unit)")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.5))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .glassSurface(cornerRadius: 20, materialOpacity: selected ? 0.7 : 0.4, borderOpacity: selected ? 0 : 0.08)
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(accent.glow.opacity(selected ? 0.85 : 0), lineWidth: 1.4)
            )
            .contentShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(PressStyle(scale: 0.985))
        .sensoryFeedback(.selection, trigger: selected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("plan-\(plan.id)")
    }
}

enum Legal {
    /// Apple's standard EULA, as the App Store description also links.
    static let terms = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    static let privacy = URL(string: "https://sleeplikeceo.vercel.app/#privacy")!
    static let support = URL(string: "https://sleeplikeceo.vercel.app")!
}
