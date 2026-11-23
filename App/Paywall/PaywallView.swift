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
                // Centred in the space above the footer, so a tall phone
                // doesn't leave an empty band over the button.
                GeometryReader { geo in
                    ScrollView {
                        VStack(spacing: 28) {
                            header
                            planPicker
                        }
                        .padding(.horizontal, 22)
                        .padding(.top, 52)
                        .padding(.bottom, 14)
                        .frame(minHeight: geo.size.height)
                    }
                    .scrollIndicators(.hidden)
                    .scrollBounceBehavior(.basedOnSize)
                }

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
        VStack(spacing: 12) {
            if let person = context.person {
                PersonAvatar(person: person, accent: accent, size: 76)
            }
            headline
                .scaledFont(26, relativeTo: .title, design: .serif)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("paywallHeadline")
            Text(subline)
                .font(.callout)
                .foregroundStyle(.white.opacity(0.65))
                .multilineTextAlignment(.center)
        }
    }

    private var subline: String {
        if let days = selected?.trialDays { return "Free for \(days) days. We remind you before it ends." }
        return "Every routine, every alarm, any day."
    }

    private var headline: Text {
        if let person = context.person {
            return Styled.wakeLike(time: Clock.spoken(person.wakeTime), name: person.name, size: 26)
        }
        return Text("Wake up like the people you admire.")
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
        VStack(spacing: 10) {
            if let message {
                Text(message)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(accent.glow)
                    .multilineTextAlignment(.center)
                    .transition(.opacity)
                    .accessibilityIdentifier("paywallMessage")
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
                Text(selected.termsLine)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("paywallTerms")
            }

            HStack(spacing: 18) {
                Button("Terms of Use") { openURL(Legal.terms) }
                Button("Privacy Policy") { openURL(Legal.privacy) }
                Button("Restore") { Task { await restore() } }
                    .accessibilityIdentifier("paywallRestore")
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.horizontal, 22)
        .padding(.top, 10)
        .padding(.bottom, 4)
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
