import SwiftUI

// MARK: - Color tokens

extension Color {
    // Legacy night palette (kept for backwards compatibility / unused refs).
    static let nightTop = Color(red: 0.043, green: 0.059, blue: 0.173)
    static let nightMid = Color(red: 0.102, green: 0.086, blue: 0.227)
    static let nightBottom = Color(red: 0.176, green: 0.106, blue: 0.306)
    static let starWhite = Color(red: 0.95, green: 0.96, blue: 1.0)
    static let starDim = Color(red: 0.78, green: 0.82, blue: 0.95)

    // CTA only.
    static let moonGold = Color(red: 0.961, green: 0.773, blue: 0.541)

    // Nebula base.
    static let nebulaVoid = Color(red: 0.020, green: 0.027, blue: 0.090)
    static let nebulaDeep = Color(red: 0.055, green: 0.063, blue: 0.180)
    static let nebulaPlum = Color(red: 0.137, green: 0.090, blue: 0.310)
    static let nebulaMagenta = Color(red: 0.290, green: 0.110, blue: 0.345)
    static let nebulaEmber = Color(red: 0.470, green: 0.180, blue: 0.270)
    static let nebulaCoal = Color(red: 0.012, green: 0.016, blue: 0.055)

    // Per-person accent palette.
    static let accentViolet = Color(red: 0.490, green: 0.380, blue: 0.980)
    static let accentRose = Color(red: 0.980, green: 0.420, blue: 0.620)
    static let accentAmber = Color(red: 0.980, green: 0.700, blue: 0.380)
    static let accentPeach = Color(red: 1.000, green: 0.620, blue: 0.480)
}

// MARK: - Accent signature

struct AccentSignature {
    let primary: Color
    let secondary: Color
    let glow: Color
    let floor: Color   // nebulaEmber pre-mixed with primary at 0.55
}

func personAccent(for person: Person) -> AccentSignature {
    let comps = person.wakeComponents
    let hour = Double(comps.hour) + Double(comps.minute) / 60.0

    switch hour {
    case ..<4.0:
        return AccentSignature(
            primary: .accentViolet,
            secondary: .nebulaMagenta,
            glow: Color.accentViolet.opacity(0.55),
            floor: Color(red: 0.481, green: 0.290, blue: 0.660)
        )
    case ..<5.5:
        return AccentSignature(
            primary: .accentRose,
            secondary: .accentViolet,
            glow: Color.accentRose.opacity(0.55),
            floor: Color(red: 0.751, green: 0.312, blue: 0.467)
        )
    case ..<7.0:
        return AccentSignature(
            primary: .accentAmber,
            secondary: .accentRose,
            glow: Color.accentAmber.opacity(0.55),
            floor: Color(red: 0.751, green: 0.466, blue: 0.331)
        )
    default:
        return AccentSignature(
            primary: .accentPeach,
            secondary: .accentAmber,
            glow: Color.accentPeach.opacity(0.55),
            floor: Color(red: 0.762, green: 0.422, blue: 0.385)
        )
    }
}

// MARK: - Backgrounds

struct NebulaBackground: View {
    var body: some View {
        ZStack {
            TimelineView(.animation) { context in
                let t = context.date.timeIntervalSinceReferenceDate
                MeshGradient(
                    width: 3,
                    height: 3,
                    points: meshPoints(t: t),
                    colors: [
                        .nebulaVoid, .nebulaDeep, .nebulaVoid,
                        .nebulaDeep, .nebulaPlum, .nebulaDeep,
                        .nebulaCoal, .nebulaPlum, .nebulaCoal
                    ]
                )
            }
            .ignoresSafeArea()

            RadialGradient(
                colors: [Color.nebulaMagenta.opacity(0.28), .clear],
                center: UnitPoint(x: 0.82, y: 0.14),
                startRadius: 10,
                endRadius: 320
            )
            .ignoresSafeArea()
            .blendMode(.screen)
            .allowsHitTesting(false)

            RadialGradient(
                colors: [.clear, Color.nebulaCoal.opacity(0.55)],
                center: .center,
                startRadius: 200,
                endRadius: 700
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            StarField(count: 80)

            ParticleDrift(count: 16, seed: 7)
                .opacity(0.55)
        }
    }
}

struct DetailNebulaBackground: View {
    let accent: AccentSignature

    var body: some View {
        ZStack {
            TimelineView(.animation) { context in
                let t = context.date.timeIntervalSinceReferenceDate
                MeshGradient(
                    width: 3,
                    height: 3,
                    points: meshPoints(t: t),
                    colors: [
                        .nebulaVoid, .nebulaDeep, .nebulaVoid,
                        .nebulaDeep, .nebulaPlum, .nebulaDeep,
                        .nebulaCoal, accent.floor, .nebulaCoal
                    ]
                )
            }
            .ignoresSafeArea()

            RadialGradient(
                colors: [accent.primary.opacity(0.20), .clear],
                center: UnitPoint(x: 0.5, y: 1.04),
                startRadius: 24,
                endRadius: 380
            )
            .ignoresSafeArea()
            .blendMode(.screen)
            .allowsHitTesting(false)

            RadialGradient(
                colors: [.clear, Color.nebulaCoal.opacity(0.55)],
                center: .center,
                startRadius: 200,
                endRadius: 700
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            StarField(count: 80)

            ParticleDrift(count: 16, seed: 7)
                .opacity(0.55)
        }
    }
}

private func meshPoints(t: TimeInterval) -> [SIMD2<Float>] {
    let drift1 = Float(sin(t / 14.0) * 0.025)
    let drift2 = Float(cos(t / 17.0) * 0.015)
    let drift3 = Float(cos(t / 18.0) * 0.015)
    let drift4 = Float(sin(t / 13.0) * 0.025)
    let drift5 = Float(cos(t / 16.0) * 0.015)
    let drift6 = Float(sin(t / 19.0) * 0.025)
    let drift7 = Float(sin(t / 15.0) * 0.025)
    let drift8 = Float(cos(t / 20.0) * 0.015)
    let driftCx = Float(sin(t / 21.0) * 0.018)
    let driftCy = Float(cos(t / 23.0) * 0.018)

    return [
        .init(0, 0),
        .init(0.5 + drift1, 0 + drift2),
        .init(1, 0),
        .init(0 + drift3, 0.5 + drift4),
        .init(0.5 + driftCx, 0.5 + driftCy),
        .init(1 + drift5, 0.5 + drift6),
        .init(0, 1),
        .init(0.5 + drift7, 1 + drift8),
        .init(1, 1)
    ]
}

// MARK: - StarField

struct StarField: View {
    let stars: [Star]

    init(count: Int) {
        var rng = SeededRNG(seed: 7)
        self.stars = (0..<count).map { _ in
            Star(
                x: Double.random(in: 0...1, using: &rng),
                y: Double.random(in: 0...1, using: &rng),
                size: Double.random(in: 0.6...2.4, using: &rng),
                opacity: Double.random(in: 0.25...0.95, using: &rng)
            )
        }
    }

    var body: some View {
        Canvas { ctx, size in
            for star in stars {
                let rect = CGRect(
                    x: star.x * size.width - star.size / 2,
                    y: star.y * size.height - star.size / 2,
                    width: star.size,
                    height: star.size
                )
                ctx.fill(Path(ellipseIn: rect), with: .color(.starWhite.opacity(star.opacity)))
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

struct Star {
    let x: Double
    let y: Double
    let size: Double
    let opacity: Double
}

struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { self.state = seed == 0 ? 1 : seed }
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

// MARK: - Particle drift

struct ParticleDrift: View {
    let particles: [Particle]

    init(count: Int, seed: UInt64) {
        var rng = SeededRNG(seed: seed)
        self.particles = (0..<count).map { _ in
            Particle(
                x: Double.random(in: 0...1, using: &rng),
                yOffset: Double.random(in: 0...1, using: &rng),
                size: Double.random(in: 0.8...2.2, using: &rng),
                opacityBase: Double.random(in: 0.10...0.22, using: &rng),
                speed: Double.random(in: 45...75, using: &rng)
            )
        }
    }

    var body: some View {
        TimelineView(.animation) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                for p in particles {
                    let phase = ((t / p.speed) + p.yOffset).truncatingRemainder(dividingBy: 1)
                    let y = (1 - phase) * size.height
                    let x = p.x * size.width
                    let rect = CGRect(x: x - p.size / 2, y: y - p.size / 2, width: p.size, height: p.size)
                    let fade = sin(phase * .pi)
                    ctx.fill(
                        Path(ellipseIn: rect),
                        with: .color(.starWhite.opacity(p.opacityBase * fade))
                    )
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }
}

struct Particle {
    let x: Double
    let yOffset: Double
    let size: Double
    let opacityBase: Double
    let speed: Double
}

// MARK: - Aurora

struct Aurora: View {
    let accent: AccentSignature

    var body: some View {
        TimelineView(.animation) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let angle = (t / 32.0) * 360.0
            ZStack {
                AuroraBlob(color: accent.primary.opacity(0.22), offset: CGSize(width: -40, height: -30))
                    .rotationEffect(.degrees(angle))
                AuroraBlob(color: accent.secondary.opacity(0.14), offset: CGSize(width: 50, height: 20))
                    .rotationEffect(.degrees(-angle * 0.7))
                AuroraBlob(color: accent.glow.opacity(0.22), offset: CGSize(width: 0, height: 40))
                    .rotationEffect(.degrees(angle * 0.45))
            }
            .blur(radius: 26)
            .blendMode(.screen)
        }
    }
}

private struct AuroraBlob: View {
    let color: Color
    let offset: CGSize

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color, .clear],
                    center: .center,
                    startRadius: 4,
                    endRadius: 110
                )
            )
            .frame(width: 220, height: 220)
            .offset(offset)
    }
}

// MARK: - NebulaTile

struct NebulaTile: View {
    let accent: AccentSignature
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [accent.primary.opacity(0.7), .clear],
                center: UnitPoint(x: 0.3, y: 0.35),
                startRadius: 2,
                endRadius: size * 0.65
            )
            RadialGradient(
                colors: [accent.secondary.opacity(0.55), .clear],
                center: UnitPoint(x: 0.75, y: 0.7),
                startRadius: 2,
                endRadius: size * 0.55
            )
        }
        .blur(radius: 6)
        .frame(width: size, height: size)
        .background(
            Color.nebulaCoal.opacity(0.6)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.06), lineWidth: 0.5)
        )
    }
}

// MARK: - PulsingStar

struct PulsingStar: View {
    let accent: AccentSignature

    var body: some View {
        PhaseAnimator([0.0, 1.0, 0.0]) { phase in
            ZStack {
                Circle()
                    .fill(accent.glow)
                    .frame(width: 30, height: 30)
                    .blur(radius: 10)
                    .opacity(0.55 + 0.30 * phase)

                Circle()
                    .fill(accent.primary.opacity(0.6))
                    .frame(width: 14, height: 14)
                    .blur(radius: 3)

                Circle()
                    .fill(.white)
                    .frame(width: 8, height: 8)
                    .overlay(
                        Circle().fill(accent.primary.opacity(0.4))
                    )

                Sparkle(color: .white.opacity(0.85))
                    .frame(width: 22, height: 22)
                    .opacity(0.7 + 0.30 * phase)
            }
            .scaleEffect(1.0 + 0.08 * phase)
        } animation: { _ in
            .easeInOut(duration: 1.2)
        }
    }
}

private struct Sparkle: View {
    let color: Color
    var body: some View {
        ZStack {
            Capsule()
                .fill(
                    LinearGradient(colors: [.clear, color, .clear], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 1, height: 22)
            Capsule()
                .fill(
                    LinearGradient(colors: [.clear, color, .clear], startPoint: .leading, endPoint: .trailing)
                )
                .frame(width: 22, height: 1)
        }
    }
}

// MARK: - HourBar

struct HourBar: View {
    let wakeFrac: Double
    let accent: AccentSignature

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.08))
                    .frame(height: 4)

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.clear, accent.primary.opacity(0.20)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(0, w * wakeFrac), height: 4)

                Circle()
                    .fill(accent.primary)
                    .frame(width: 6, height: 6)
                    .shadow(color: accent.glow, radius: 4)
                    .offset(x: max(0, w * wakeFrac - 3))
            }
        }
        .frame(height: 6)
    }
}

// MARK: - Specular sweep

struct SpecularSweep: View {
    var body: some View {
        TimelineView(.animation) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let cycle = (t / 4.5).truncatingRemainder(dividingBy: 1)
            let x = -1.4 + cycle * 2.8

            GeometryReader { geo in
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.clear, Color.white.opacity(0.45), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * 0.45, height: geo.size.height * 2.4)
                    .rotationEffect(.degrees(28))
                    .offset(x: geo.size.width * x, y: 0)
            }
        }
        .blendMode(.plusLighter)
        .allowsHitTesting(false)
    }
}
