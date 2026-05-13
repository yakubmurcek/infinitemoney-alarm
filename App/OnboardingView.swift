import SwiftUI

struct OnboardingView: View {
    @AppStorage(DefaultsKey.onboardingCompleted) private var hasOnboarded: Bool = false
    @State private var page: Int = 0
    @State private var hasAppeared = false
    @State private var beginTap = 0
    @State private var isFinishing = false
    @State private var finishTask: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let pageCount = 3

    private let eveningAccent = AccentSignature(
        primary: .accentViolet,
        secondary: .nebulaMagenta,
        glow: Color.accentViolet.opacity(0.55),
        floor: Color(red: 0.481, green: 0.290, blue: 0.660)
    )

    private let dawnAccent = AccentSignature(
        primary: .accentAmber,
        secondary: .accentRose,
        glow: Color.accentAmber.opacity(0.55),
        floor: Color(red: 0.751, green: 0.466, blue: 0.331)
    )

    var body: some View {
        ZStack {
            TabView(selection: $page) {
                WelcomePage(isActive: page == 0, accent: eveningAccent)
                    .tag(0)
                HowPage(isActive: page == 1)
                    .tag(1)
                BeginPage(isActive: page == 2, accent: dawnAccent)
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            VStack {
                topBar
                Spacer()
                bottomBar
            }
            .opacity(hasAppeared ? 1 : 0)
            .animation(reduceMotion ? .easeOut(duration: 0.3) : .easeOut(duration: 0.9), value: hasAppeared)
        }
        .sensoryFeedback(.success, trigger: beginTap)
        .task { hasAppeared = true }
        .onDisappear {
            finishTask?.cancel()
            finishTask = nil
        }
    }

    private var topBar: some View {
        HStack {
            Spacer()
            Button {
                finish(askPermission: true)
            } label: {
                Text("Skip")
                    .font(.system(.footnote, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
                    .tracking(1.2)
                    .padding(.vertical, 6)
                    .padding(.horizontal, 4)
            }
            .buttonStyle(.plain)
            .opacity(page < pageCount - 1 ? 1 : 0)
            .allowsHitTesting(page < pageCount - 1)
            .accessibilityHidden(page == pageCount - 1)
            .accessibilityLabel("Skip onboarding")
            .accessibilityHint("Goes to the people list and asks for alarm permission")
        }
        .padding(.horizontal, 26)
        .padding(.top, 14)
        .opacity(isFinishing ? 0.55 : 1)
        .animation(.easeOut(duration: 0.25), value: isFinishing)
    }

    private var bottomBar: some View {
        VStack(spacing: 22) {
            PageDots(
                count: pageCount,
                current: page,
                accent: page == pageCount - 1 ? dawnAccent : eveningAccent
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Page \(page + 1) of \(pageCount)")

            ZStack {
                continueButton
                    .opacity(page < pageCount - 1 ? 1 : 0)
                    .allowsHitTesting(page < pageCount - 1)

                beginButton
                    .opacity(page == pageCount - 1 ? 1 : 0)
                    .allowsHitTesting(page == pageCount - 1)
            }
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 38)
        .opacity(isFinishing ? 0.55 : 1)
        .animation(.easeOut(duration: 0.25), value: isFinishing)
    }

    private var continueButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.45)) {
                page = min(page + 1, pageCount - 1)
            }
        } label: {
            Text("Continue")
                .font(.system(.body, design: .rounded).weight(.medium))
                .foregroundStyle(.white.opacity(0.88))
                .tracking(0.4)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .glassSurface(cornerRadius: 26, materialOpacity: 0.55, borderOpacity: 0.12)
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .accessibilityHint("Goes to next step")
    }

    private var beginButton: some View {
        Button {
            beginTap += 1
            finish(askPermission: true)
        } label: {
            Text("Begin")
                .font(.system(.body, design: .rounded).weight(.medium))
                .foregroundStyle(.white)
                .tracking(0.6)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [dawnAccent.primary.opacity(0.32), dawnAccent.secondary.opacity(0.20)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .opacity(0.30)

                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.10), .clear],
                                    startPoint: .top,
                                    endPoint: .center
                                )
                            )
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .strokeBorder(dawnAccent.glow.opacity(0.55), lineWidth: 1)
                        .blendMode(.plusLighter)
                )
                .shadow(color: dawnAccent.glow.opacity(0.30), radius: 22, y: 8)
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .accessibilityHint("Allows alarms and finishes setup")
    }

    private func finish(askPermission: Bool) {
        guard !isFinishing else { return }
        isFinishing = true
        finishTask = Task {
            if askPermission {
                _ = await AlarmService.shared.requestAuthorization()
            }
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.65)) {
                    hasOnboarded = true
                }
            }
        }
    }
}

// MARK: - Pages

private struct WelcomePage: View {
    let isActive: Bool
    let accent: AccentSignature
    @State private var visible = false

    var body: some View {
        VStack(spacing: 30) {
            Spacer(minLength: 40)

            OrbitRing(time: "21:30", caption: "EVENING", accent: accent)
                .frame(width: 220, height: 220)
                .opacity(visible ? 1 : 0)
                .scaleEffect(visible ? 1 : 0.92)
                .animation(.easeOut(duration: 1.0), value: visible)
                .accessibilityHidden(true)

            VStack(spacing: 16) {
                Eyebrow(text: "GOOD EVENING")

                Text("First hour belongs to you.")
                    .font(.system(size: 36, design: .serif).italic())
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Borrowed mornings from the people who made theirs count.")
                    .font(.system(.callout, design: .rounded))
                    .foregroundStyle(.white.opacity(0.55))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.top, 6)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 14)
            .animation(.easeOut(duration: 0.85).delay(0.30), value: visible)

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 28)
        .onChange(of: isActive, initial: true) { _, new in
            if new { visible = true }
        }
    }
}

private struct HowPage: View {
    let isActive: Bool
    @State private var visible = false

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            Spacer(minLength: 60)

            VStack(alignment: .leading, spacing: 12) {
                Eyebrow(text: "HOW IT WORKS")

                Text("Three small things.")
                    .font(.system(size: 34, design: .serif).italic())
                    .foregroundStyle(.white)
                    .lineSpacing(2)
                    .minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true)

                Rectangle()
                    .fill(Color.white.opacity(0.10))
                    .frame(width: 36, height: 1)
                    .padding(.top, 4)
            }
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 12)
            .animation(.easeOut(duration: 0.75).delay(0.10), value: visible)

            VStack(alignment: .leading, spacing: 22) {
                StepRow(
                    icon: "moon.stars.fill",
                    title: "Choose a routine",
                    detail: "From founders, athletes, and other rare risers.",
                    accent: .accentViolet,
                    visible: visible,
                    delay: 0.30
                )
                StepRow(
                    icon: "alarm.fill",
                    title: "We set their alarm",
                    detail: "A real wake-up at their hour. Cuts through silent mode and Focus, like the Clock app.",
                    accent: .accentRose,
                    visible: visible,
                    delay: 0.45
                )
                StepRow(
                    icon: "sun.horizon.fill",
                    title: "Wake into their day",
                    detail: "Carry the same first hour. Make it yours.",
                    accent: .accentAmber,
                    visible: visible,
                    delay: 0.60
                )
            }

            Spacer()
            Spacer(minLength: 60)
        }
        .padding(.horizontal, 32)
        .onChange(of: isActive, initial: true) { _, new in
            if new { visible = true }
        }
    }
}

private struct BeginPage: View {
    let isActive: Bool
    let accent: AccentSignature
    @State private var visible = false

    var body: some View {
        VStack(spacing: 30) {
            Spacer(minLength: 40)

            OrbitRing(time: "05:30", caption: "DAWN", accent: accent)
                .frame(width: 220, height: 220)
                .opacity(visible ? 1 : 0)
                .scaleEffect(visible ? 1 : 0.92)
                .animation(.easeOut(duration: 1.0), value: visible)
                .accessibilityHidden(true)

            VStack(spacing: 16) {
                Eyebrow(text: "ONE LAST THING")

                Text("Ready when you are.")
                    .font(.system(size: 36, design: .serif).italic())
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true)

                Text("When you continue, iOS will ask once for alarm permission. Manage them in Settings any time.")
                    .font(.system(.callout, design: .rounded))
                    .foregroundStyle(.white.opacity(0.55))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.top, 6)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 14)
            .animation(.easeOut(duration: 0.85).delay(0.30), value: visible)

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 28)
        .onChange(of: isActive, initial: true) { _, new in
            if new { visible = true }
        }
    }
}

// MARK: - Step row

private struct StepRow: View {
    let icon: String
    let title: String
    let detail: String
    let accent: Color
    let visible: Bool
    let delay: Double
    @State private var on = false

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accent.opacity(0.30), accent.opacity(0.04)],
                            center: .center,
                            startRadius: 4,
                            endRadius: 26
                        )
                    )
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.system(size: 17))
                    .foregroundStyle(accent)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, design: .serif).italic())
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.white.opacity(0.55))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 2)
        }
        .accessibilityElement(children: .combine)
        .opacity(on ? 1 : 0)
        .offset(x: on ? 0 : -12)
        .animation(.easeOut(duration: 0.7).delay(delay), value: on)
        .onChange(of: visible, initial: true) { _, new in
            if new { on = true }
        }
    }
}

// MARK: - Page dots

private struct PageDots: View {
    let count: Int
    let current: Int
    let accent: AccentSignature
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(i == current ? accent.primary.opacity(0.85) : Color.white.opacity(0.18))
                    .frame(width: i == current ? 20 : 6, height: 6)
                    .shadow(color: i == current ? accent.glow.opacity(0.5) : .clear, radius: 4)
                    .animation(
                        reduceMotion ? .easeInOut(duration: 0.25) : .spring(response: 0.45, dampingFraction: 0.8),
                        value: current
                    )
            }
        }
    }
}

// MARK: - 24-hour orbit ring

private struct OrbitRing: View {
    let time: String
    let caption: String
    let accent: AccentSignature
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation) { context in
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            let breathe = reduceMotion ? 1.0 : (0.97 + 0.03 * sin(t / 2.6))

            GeometryReader { geo in
                let radius = min(geo.size.width, geo.size.height) / 2
                let frac = wakeFrac
                let angle = frac * 2 * .pi - .pi / 2
                let cx = geo.size.width / 2 + cos(angle) * radius
                let cy = geo.size.height / 2 + sin(angle) * radius

                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [accent.glow.opacity(0.32), accent.primary.opacity(0.05), .clear],
                                center: UnitPoint(x: 0.5 + cos(angle) * 0.5, y: 0.5 + sin(angle) * 0.5),
                                startRadius: 4,
                                endRadius: radius * 1.1
                            )
                        )
                        .scaleEffect(breathe)

                    Circle()
                        .strokeBorder(Color.white.opacity(0.07), lineWidth: 0.5)
                        .padding(0.5)

                    ForEach(0..<24, id: \.self) { h in
                        Rectangle()
                            .fill(tickColor(for: h))
                            .frame(width: 1, height: tickLength(for: h))
                            .offset(y: -(radius - 1))
                            .rotationEffect(.degrees(Double(h) / 24 * 360))
                    }

                    PulsingStar(accent: accent)
                        .position(x: cx, y: cy)

                    VStack(spacing: 6) {
                        Eyebrow(text: caption, size: 10, tracking: 2.6, opacity: 0.55)
                        Text(time)
                            .font(.system(size: 26, weight: .ultraLight, design: .rounded).monospacedDigit())
                            .foregroundStyle(.white.opacity(0.92))
                            .shadow(color: accent.glow.opacity(0.35), radius: 8)
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }

    private var wakeFrac: Double {
        let parts = time.split(separator: ":")
        guard parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) else { return 0.25 }
        return Double(h * 60 + m) / 1440.0
    }

    private func tickColor(for hour: Int) -> Color {
        if hour % 6 == 0 { return Color.white.opacity(0.40) }
        return Color.white.opacity(0.10)
    }

    private func tickLength(for hour: Int) -> CGFloat {
        if hour % 6 == 0 { return 8 }
        if hour % 3 == 0 { return 5 }
        return 3
    }
}

#Preview {
    OnboardingView()
        .preferredColorScheme(.dark)
}
