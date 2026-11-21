import SwiftUI

// MARK: - 24-hour orbit ring

struct OrbitRing: View {
    let time: String
    let caption: String
    /// A person's name: italic serif instead of the tracked caps eyebrow.
    var captionIsName = false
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
                        if captionIsName {
                            Text(caption)
                                .font(.system(.footnote, design: .serif).italic())
                                .foregroundStyle(.white.opacity(0.65))
                        } else {
                            Eyebrow(text: caption, size: 10, tracking: 3.0, opacity: 0.6)
                        }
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

