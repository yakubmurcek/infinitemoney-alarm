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
                    VStack(spacing: 22) {
                        header
                        if let selected, selected.trialDays != nil {
                            TrialTimeline(plan: selected, accent: accent)
                        } else {
                            benefits
                        }
                        planPicker
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 56)
                    .padding(.bottom, 20)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)

                footer
            }

            topBar
        }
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
            // Its own timer: a slow product load must not hide the way out.
            try? await Task.sleep(for: .seconds(2.5))
            withAnimation(.easeOut(duration: 0.4)) { showClose = true }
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
            Button("Restore") { Task { await restore() } }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white.opacity(0.6))
                .accessibilityIdentifier("paywallRestoreTop")
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    private var header: some View {
        VStack(spacing: 12) {
            if let person = context.person {
                PersonAvatar(person: person, accent: accent, size: 64)
            }
            Text(headline)
                .scaledFont(30, relativeTo: .largeTitle, design: .serif)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("paywallHeadline")
            Text(subheadline)
                .font(.callout)
                .foregroundStyle(.white.opacity(0.65))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var headline: String {
        if let person = context.person {
            return "Wake at \(person.wakeTime) like \(person.name)."
        }
        return "Wake up like the people you admire."
    }

    private var subheadline: String {
        if selected?.trialDays != nil {
            return "Try every routine free. No payment due now."
        }
        return "Every routine, every alarm, every bedtime."
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 12) {
            BenefitRow(symbol: "alarm.fill", text: "Real alarms at their exact minute, through silent mode", accent: accent)
            BenefitRow(symbol: "moon.stars.fill", text: "Their bedtime, so the early start works", accent: accent)
            BenefitRow(symbol: "person.2.fill", text: "Every person on the list, and new ones as they're added", accent: accent)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(cornerRadius: 22)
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
            VStack(spacing: 10) {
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
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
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
                .padding(.vertical, 18)
                .litCapsule(accent)
            }
            .buttonStyle(PressStyle(scale: 0.98))
            .disabled(busy || selected == nil)
            .accessibilityIdentifier("paywallBuy")

            if let selected {
                Text(selected.termsLine)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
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
        .padding(.top, 12)
        .padding(.bottom, 8)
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
                .font(.callout)
                .foregroundStyle(.white.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Today, the reminder, the first charge: what a free trial actually does.
private struct TrialTimeline: View {
    let plan: PaywallPlan
    let accent: AccentSignature

    var body: some View {
        let days = plan.trialDays ?? 7
        VStack(alignment: .leading, spacing: 0) {
            TimelineRow(symbol: "lock.open.fill", title: "Today", detail: "Every routine and alarm unlocked.", accent: accent, isLast: false)
            TimelineRow(symbol: "bell.fill", title: "Day \(TrialReminder.reminderDay(trialDays: days))", detail: "We remind you before the trial ends, if notifications are on.", accent: accent, isLast: false)
            TimelineRow(symbol: "star.fill", title: "Day \(days)", detail: "You're charged \(plan.price) for a \(plan.unit). Cancel before and pay nothing.", accent: accent, isLast: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(cornerRadius: 22)
        .accessibilityElement(children: .combine)
    }
}

private struct TimelineRow: View {
    let symbol: String
    let title: String
    let detail: String
    let accent: AccentSignature
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle().fill(accent.primary.opacity(0.22))
                Image(systemName: symbol)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(accent.glow)
            }
            .frame(width: 32, height: 32)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.62))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, isLast ? 0 : 16)
        }
        .background(alignment: .topLeading) {
            if !isLast {
                Rectangle()
                    .fill(accent.primary.opacity(0.35))
                    .frame(width: 2)
                    .padding(.top, 34)
                    .offset(x: 15)
            }
        }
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
            .padding(.vertical, 15)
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
