import SwiftUI

struct OnboardingView: View {
    @AppStorage(DefaultsKey.onboardingCompleted) private var hasOnboarded: Bool = false
    @State private var page: Int = 0
    @State private var hasAppeared = false
    @State private var beginTap = 0
    @State private var isFinishing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let pageCount = 3

    private let eveningAccent = AccentSignature.nightBand
    private let dawnAccent = AccentSignature.dawnBand

    var body: some View {
        ZStack {
            NebulaBackground()

            // Night to first light across the three pages.
            HorizonGlow(color: dawnAccent.floor, warmth: 0.9)
                .opacity(page == pageCount - 1 ? 1 : page == 1 ? 0.35 : 0)
                .animation(.easeInOut(duration: 0.9), value: page)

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
            // Skip and the bottom bar dim together once either one starts
            // finishing; only the bottom bar used to, so Skip still looked live.
            .opacity(isFinishing ? 0.55 : 1)
            .animation(.easeOut(duration: 0.25), value: isFinishing)
            .opacity(hasAppeared ? 1 : 0)
            .animation(reduceMotion ? .easeOut(duration: 0.3) : .easeOut(duration: 0.9), value: hasAppeared)
        }
        .sensoryFeedback(.success, trigger: beginTap)
        .task { hasAppeared = true }
    }

    private var topBar: some View {
        HStack {
            Spacer()
            Button {
                finish(askPermission: true)
            } label: {
                Text("Skip")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.vertical, 7)
                    .padding(.horizontal, 14)
                    .glassSurface(cornerRadius: 18, materialOpacity: 0.4, borderOpacity: 0.08)
            }
            .buttonStyle(.plain)
            .opacity(page < pageCount - 1 ? 1 : 0)
            .allowsHitTesting(page < pageCount - 1)
            .accessibilityHidden(page == pageCount - 1)
            .accessibilityLabel("Skip onboarding")
            .accessibilityHint("Goes to the people list and asks for alarm permission")
        }
        .padding(.horizontal, 24)
        .padding(.top, 10)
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
                    .accessibilityHidden(page >= pageCount - 1)

                beginButton
                    .opacity(page == pageCount - 1 ? 1 : 0)
                    .allowsHitTesting(page == pageCount - 1)
                    .accessibilityHidden(page < pageCount - 1)
            }
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 38)
    }

    private var continueButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.45)) {
                page = min(page + 1, pageCount - 1)
            }
        } label: {
            Text("Continue")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.92))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .glassSurface(cornerRadius: 30, materialOpacity: 0.55, borderOpacity: 0.12)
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
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .litCapsule(dawnAccent)
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .accessibilityHint("Allows alarms and finishes setup")
    }

    private func finish(askPermission: Bool) {
        guard !isFinishing else { return }
        isFinishing = true
        Task {
            if askPermission {
                _ = await AlarmService.shared.requestAuthorization()
            }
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
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Smaller at accessibility text sizes, so the text still fits.
    private var ringSize: CGFloat { typeSize.isAccessibilitySize ? 150 : 250 }

    /// Everyone's wake time as a faint star on the ring: tonight at 21:30,
    /// their mornings spread out ahead.
    private let mornings: [Double] = Person.loadAll()
        .filter { $0.dynamicOffsetMinutes == nil }
        .map { Double(Person.parseHHMM($0.wakeTime).hour * 60 + Person.parseHHMM($0.wakeTime).minute) / 1440 }

    var body: some View {
        VStack(spacing: 34) {
            Spacer(minLength: 40)

            OrbitRing(time: "21:30", caption: "TONIGHT", accent: accent, markers: mornings)
                .frame(width: ringSize, height: ringSize)
                .opacity(visible ? 1 : 0)
                .scaleEffect(visible ? 1 : 0.92)
                .animation(.easeOut(duration: 1.0), value: visible)
                .accessibilityHidden(true)

            VStack(spacing: 16) {
                Eyebrow(text: "GOOD EVENING")

                Text("First hour belongs to you.")
                    .scaledFont(38, relativeTo: .largeTitle, design: .serif)
                    .italic()
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Wake at the same hour as famous CEOs and founders. One tap sets a real alarm.")
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.62))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.top, 2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 14)
            .animation(.easeOut(duration: 0.85).delay(0.30), value: visible)

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 28)
        .scrollsAtLargeText()
        .onChange(of: isActive, initial: true) { _, new in
            if new { visible = true }
        }
    }
}

private struct HowPage: View {
    let isActive: Bool
    @State private var visible = false

    var body: some View {
        VStack(alignment: .leading, spacing: 34) {
            Spacer(minLength: 60)

            VStack(alignment: .leading, spacing: 12) {
                Eyebrow(text: "HOW IT WORKS")

                Text("Three small things.")
                    .scaledFont(36, relativeTo: .largeTitle, design: .serif)
                    .italic()
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 12)
            .animation(.easeOut(duration: 0.75).delay(0.10), value: visible)

            VStack(alignment: .leading, spacing: 0) {
                StepRow(
                    number: 1,
                    title: "Choose a routine",
                    detail: "From CEOs, founders, and other rare risers.",
                    accent: .accentViolet,
                    visible: visible,
                    delay: 0.30
                )
                StepRow(
                    number: 2,
                    title: "We set their alarm",
                    detail: "A real wake-up at their hour. Cuts through silent mode and Focus, like the Clock app.",
                    accent: .accentRose,
                    visible: visible,
                    delay: 0.45
                )
                StepRow(
                    number: 3,
                    title: "Wake into their day",
                    detail: "Carry the same first hour. Make it yours.",
                    accent: .accentAmber,
                    visible: visible,
                    delay: 0.60,
                    isLast: true
                )
            }

            Spacer()
            Spacer(minLength: 60)
        }
        .padding(.horizontal, 30)
        .scrollsAtLargeText()
        .onChange(of: isActive, initial: true) { _, new in
            if new { visible = true }
        }
    }
}

private struct BeginPage: View {
    let isActive: Bool
    let accent: AccentSignature
    @State private var visible = false
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Smaller at accessibility text sizes, so the text still fits.
    private var ringSize: CGFloat { typeSize.isAccessibilitySize ? 150 : 250 }

    var body: some View {
        VStack(spacing: 34) {
            Spacer(minLength: 40)

            OrbitRing(time: "05:30", caption: "DAWN", accent: accent)
                .frame(width: ringSize, height: ringSize)
                .opacity(visible ? 1 : 0)
                .scaleEffect(visible ? 1 : 0.92)
                .animation(.easeOut(duration: 1.0), value: visible)
                .accessibilityHidden(true)

            VStack(spacing: 16) {
                Eyebrow(text: "ONE LAST THING")

                Text("Ready when you are.")
                    .scaledFont(38, relativeTo: .largeTitle, design: .serif)
                    .italic()
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true)

                Text("When you tap Begin, iOS will ask once for alarm permission. You can change that later in Settings.")
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.62))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.top, 2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 14)
            .animation(.easeOut(duration: 0.85).delay(0.30), value: visible)

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 28)
        .scrollsAtLargeText()
        .onChange(of: isActive, initial: true) { _, new in
            if new { visible = true }
        }
    }
}

// MARK: - Large text

private struct ScrollsAtLargeText: ViewModifier {
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        // At accessibility sizes a page is taller than the screen, and the
        // Skip and Continue buttons sit on top of it. Scrolling, with room
        // for both, keeps every line readable.
        if typeSize.isAccessibilitySize {
            ScrollView {
                content
                    .padding(.top, 60)
                    .padding(.bottom, 190)
            }
            .scrollIndicators(.hidden)
        } else {
            content
        }
    }
}

private extension View {
    func scrollsAtLargeText() -> some View { modifier(ScrollsAtLargeText()) }
}

// MARK: - Step row

/// A numbered step on a thin timeline, the numerals in the same serif rings
/// as the people list's monograms.
private struct StepRow: View {
    let number: Int
    let title: String
    let detail: String
    let accent: Color
    let visible: Bool
    let delay: Double
    var isLast = false
    @State private var on = false

    var body: some View {
        HStack(alignment: .top, spacing: 18) {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.14))
                Circle()
                    .strokeBorder(accent.opacity(0.7), lineWidth: 1)
                Text("\(number)")
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundStyle(accent.mix(with: .white, by: 0.3))
            }
            .frame(width: 38, height: 38)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .scaledFont(20, relativeTo: .title3, design: .serif)
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.6))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 7)
            .padding(.bottom, isLast ? 0 : 26)
        }
        // The connector runs down to the next step. As a background it is as
        // tall as this row; as a sibling it stretched the rows down the page.
        .background(alignment: .topLeading) {
            if !isLast {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [accent.opacity(0.4), Color.white.opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 1)
                    .padding(.top, 38)
                    .offset(x: 18.5)
                    .accessibilityHidden(true)
            }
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
                    .fill(i == current ? accent.primary : Color.white.opacity(0.2))
                    .frame(width: i == current ? 22 : 6, height: 6)
                    .shadow(color: i == current ? accent.glow.opacity(0.6) : .clear, radius: 5)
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
    /// Day fractions drawn as faint stars on the ring.
    var markers: [Double] = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // Paused, not just frozen: a ticking TimelineView would redraw an
        // identical frame every refresh under Reduce Motion.
        TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            let breathe = reduceMotion ? 1.0 : (0.97 + 0.03 * sin(t / 2.6))

            GeometryReader { geo in
                let radius = min(geo.size.width, geo.size.height) / 2 - 2
                let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                let angle = wakeFrac * 2 * .pi - .pi / 2

                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [accent.glow.opacity(0.34), accent.primary.opacity(0.05), .clear],
                                center: UnitPoint(x: 0.5 + cos(angle) * 0.5, y: 0.5 + sin(angle) * 0.5),
                                startRadius: 4,
                                endRadius: radius * 1.1
                            )
                        )
                        .scaleEffect(breathe)

                    Circle()
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                        .padding(2)

                    ForEach(0..<24, id: \.self) { h in
                        Rectangle()
                            .fill(Color.white.opacity(h % 6 == 0 ? 0.45 : 0.12))
                            .frame(width: h % 6 == 0 ? 1.5 : 1, height: h % 6 == 0 ? 9 : 4)
                            .offset(y: -(radius - 12))
                            .rotationEffect(.degrees(Double(h) / 24 * 360))
                    }

                    ForEach(Array(markers.enumerated()), id: \.offset) { _, frac in
                        let a = frac * 2 * .pi - .pi / 2
                        Circle()
                            .fill(Color.starWhite.opacity(0.8))
                            .frame(width: 4, height: 4)
                            .shadow(color: Color.accentPeach.opacity(0.8), radius: 4)
                            .position(x: center.x + cos(a) * radius, y: center.y + sin(a) * radius)
                    }

                    PulsingStar(accent: accent)
                        .position(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)

                    VStack(spacing: 6) {
                        Eyebrow(text: caption, size: 10, tracking: 3.0, opacity: 0.6)
                        Text(time)
                            .font(.system(size: 46, weight: .ultraLight, design: .rounded).monospacedDigit())
                            .foregroundStyle(.white.opacity(0.95))
                            .shadow(color: accent.glow.opacity(0.5), radius: 12)
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }

    private var wakeFrac: Double {
        let c = Person.parseHHMM(time)
        return Double(c.hour * 60 + c.minute) / 1440.0
    }
}

#Preview {
    OnboardingView()
        .preferredColorScheme(.dark)
}
