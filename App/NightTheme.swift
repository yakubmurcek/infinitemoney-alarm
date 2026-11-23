import SwiftUI

// MARK: - Defaults

enum DefaultsKey {
    static let onboardingCompleted = "sleeplikeceo.onboarding.completed"
    /// The last "Repeat every day" choice, used for the next alarm the user sets.
    static let repeatsDaily = "sleeplikeceo.alarm.repeatsDaily"
    /// First download was the free 1.0, so the app stays free (see `Store`).
    static let grandfathered = "sleeplikeceo.store.grandfathered"
    static let firstOpen = "sleeplikeceo.analytics.firstOpen"
    static let returnedPrefix = "sleeplikeceo.analytics.returned."
    /// The roster entry the onboarding quiz matched, shown first in the list.
    static let matchedPersonID = "sleeplikeceo.onboarding.match"
    static let quizAnswers = "sleeplikeceo.onboarding.answers"
}

// MARK: - Scaled type

/// A design size that still follows Dynamic Type. `Font.system(size:)` is
/// fixed, so the serif display sizes stayed put while the body text around
/// them grew; this scales them the way `style` scales.
private struct ScaledFont: ViewModifier {
    @ScaledMetric private var size: CGFloat
    let weight: Font.Weight
    let design: Font.Design

    init(size: CGFloat, relativeTo style: Font.TextStyle, weight: Font.Weight, design: Font.Design) {
        _size = ScaledMetric(wrappedValue: size, relativeTo: style)
        self.weight = weight
        self.design = design
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: weight, design: design))
    }
}

extension View {
    func scaledFont(
        _ size: CGFloat,
        relativeTo style: Font.TextStyle = .body,
        weight: Font.Weight = .regular,
        design: Font.Design = .default
    ) -> some View {
        modifier(ScaledFont(size: size, relativeTo: style, weight: weight, design: design))
    }
}

// MARK: - Sentences with a time and a name

/// House style inside serif titles: the time in SF Rounded, the person's
/// name in italic. `Text` interpolation keeps it one wrapping line.
enum Styled {
    /// "Wake at 05:30 like *Satya Nadella*."
    static func sentence(_ parts: [Part], size: CGFloat) -> Text {
        parts.reduce(Text(verbatim: "")) { line, part in
            switch part {
            case .plain(let s): Text("\(line)\(Text(verbatim: s))")
            case .time(let s): Text("\(line)\(Text(verbatim: s).font(.system(size: size * 0.95, weight: .regular, design: .rounded)).monospacedDigit())")
            case .name(let s): Text("\(line)\(Text(verbatim: s).italic())")
            }
        }
    }

    enum Part { case plain(String), time(String), name(String) }

    static func wakeLike(time: String, name: String, size: CGFloat) -> Text {
        sentence([.plain("Wake at "), .time(time), .plain(" like "), .name(name), .plain(".")], size: size)
    }
}

// MARK: - Eyebrow

struct Eyebrow: View {
    let text: String
    var size: CGFloat = 11
    var tracking: CGFloat = 3.2
    var opacity: Double = 0.55

    var body: some View {
        Text(text)
            .scaledFont(size, relativeTo: .caption2, weight: .semibold)
            .foregroundStyle(.white.opacity(opacity))
            .tracking(tracking)
    }
}

// MARK: - Glass surface

/// Frosted panel with light catching its top edge: the rim is brighter above
/// than below, which is what makes a flat translucent box read as glass.
struct GlassSurface: ViewModifier {
    var cornerRadius: CGFloat = 22
    var materialOpacity: Double = 0.55
    var borderOpacity: Double = 0.10

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(
                shape
                    .fill(.ultraThinMaterial)
                    .opacity(materialOpacity)
            )
            .background(
                shape.fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.07), Color.white.opacity(0.015)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            )
            .overlay(
                shape.strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(borderOpacity * 2.2), Color.white.opacity(borderOpacity * 0.5)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 0.6
                )
            )
    }
}

extension View {
    func glassSurface(
        cornerRadius: CGFloat = 22,
        materialOpacity: Double = 0.55,
        borderOpacity: Double = 0.10
    ) -> some View {
        modifier(GlassSurface(
            cornerRadius: cornerRadius,
            materialOpacity: materialOpacity,
            borderOpacity: borderOpacity
        ))
    }
}

// MARK: - Lit capsule

/// The one bright thing on a screen: a capsule lit in the accent's palest
/// tone, with ink text. Primary actions only, so the eye always knows where
/// to land.
struct LitCapsuleFill: View {
    let accent: AccentSignature

    var body: some View {
        let shape = Capsule(style: .continuous)
        shape
            .fill(
                LinearGradient(
                    colors: [accent.primary.mix(with: .white, by: 0.62), accent.primary.mix(with: .white, by: 0.30)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay(
                shape.strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.85), Color.white.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .center
                    ),
                    lineWidth: 1
                )
            )
    }
}

extension View {
    func litCapsule(_ accent: AccentSignature) -> some View {
        self
            .foregroundStyle(Color.nebulaVoid)
            .background(LitCapsuleFill(accent: accent))
            .shadow(color: accent.glow.opacity(0.55), radius: 24, x: 0, y: 10)
    }
}

// MARK: - Press style

struct PressStyle: ButtonStyle {
    var scale: CGFloat = 0.985
    var response: Double = 0.30
    var damping: Double = 0.75

    func makeBody(configuration: Configuration) -> some View {
        PressBody(configuration: configuration, scale: scale, response: response, damping: damping)
    }
}

/// A `ButtonStyle` can't read the environment itself. Disabled buttons used to
/// look exactly like live ones (the CTA while an alarm was being removed, the
/// Remove button while one was being set), because every label sets its own
/// explicit colors and so never picks up the system's disabled dimming.
private struct PressBody: View {
    let configuration: ButtonStyleConfiguration
    let scale: CGFloat
    let response: Double
    let damping: Double
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .opacity(isEnabled ? 1 : 0.5)
            .animation(.spring(response: response, dampingFraction: damping), value: configuration.isPressed)
            .animation(.easeOut(duration: 0.2), value: isEnabled)
    }
}

// MARK: - Color tokens

extension Color {
    static let starWhite = Color(red: 0.95, green: 0.96, blue: 1.0)

    // Night sky, ink to indigo. Less magenta than it was: the purple read as
    // "nebula wallpaper", the ink reads as a real sky at 4am.
    static let nebulaVoid = Color(red: 0.016, green: 0.024, blue: 0.075)
    static let nebulaDeep = Color(red: 0.043, green: 0.059, blue: 0.161)
    static let nebulaPlum = Color(red: 0.118, green: 0.106, blue: 0.282)
    static let nebulaMagenta = Color(red: 0.278, green: 0.149, blue: 0.369)
    static let nebulaCoal = Color(red: 0.008, green: 0.012, blue: 0.043)

    // Per-person accents, night to day: lavender, dusk rose, amber, champagne.
    // Softer than before so neighboring cards read as one sunrise, not four
    // competing brands.
    static let accentViolet = Color(red: 0.639, green: 0.600, blue: 1.000)
    static let accentRose = Color(red: 0.965, green: 0.553, blue: 0.659)
    static let accentAmber = Color(red: 0.984, green: 0.737, blue: 0.459)
    static let accentPeach = Color(red: 0.996, green: 0.839, blue: 0.616)
}

// MARK: - Accent signature

struct AccentSignature {
    let primary: Color
    let secondary: Color
    let glow: Color
    /// Horizon color: the first light at the bottom of the detail sky.
    /// Hand-tuned per band, not derived from the primary at runtime.
    let floor: Color
    /// How far the sun is up at this wake time, 0 (deep night) to 1 (day).
    /// Drives how strongly the horizon glows behind the person.
    var warmth: Double = 0.5

    /// Deep-night band, also the onboarding "evening" accent.
    static let nightBand = AccentSignature(
        primary: .accentViolet,
        secondary: .nebulaMagenta,
        glow: Color.accentViolet.opacity(0.55),
        floor: Color(red: 0.373, green: 0.278, blue: 0.639),
        warmth: 0.35
    )

    /// First-light band, also the onboarding "dawn" accent.
    static let dawnBand = AccentSignature(
        primary: .accentAmber,
        secondary: .accentRose,
        glow: Color.accentAmber.opacity(0.55),
        floor: Color(red: 0.820, green: 0.478, blue: 0.318),
        warmth: 0.8
    )
}

func personAccent(for person: Person, now: Date = Date()) -> AccentSignature {
    let comps = person.resolvedWake(now: now)
    let hour = Double(comps.hour) + Double(comps.minute) / 60.0

    switch hour {
    case ..<4.0:
        return .nightBand
    case ..<5.5:
        return AccentSignature(
            primary: .accentRose,
            secondary: .accentViolet,
            glow: Color.accentRose.opacity(0.55),
            floor: Color(red: 0.690, green: 0.290, blue: 0.443),
            warmth: 0.6
        )
    case ..<7.0:
        return .dawnBand
    default:
        return AccentSignature(
            primary: .accentPeach,
            secondary: .accentAmber,
            glow: Color.accentPeach.opacity(0.55),
            floor: Color(red: 0.878, green: 0.580, blue: 0.369),
            warmth: 1.0
        )
    }
}

// MARK: - Backgrounds

struct NebulaBackground: View {
    var body: some View {
        NightSky(horizon: Color(red: 0.373, green: 0.278, blue: 0.639), warmth: 0.30)
    }
}

/// The sky at this person's wake hour: an early riser gets a faint violet
/// horizon, a 7am riser a warm one.
struct DetailNebulaBackground: View {
    let accent: AccentSignature

    var body: some View {
        NightSky(horizon: accent.floor, warmth: accent.warmth)
    }
}

struct NightSky: View {
    let horizon: Color
    let warmth: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            TimelineView(.animation(minimumInterval: nil, paused: reduceMotion)) { context in
                let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
                MeshGradient(
                    width: 3,
                    height: 3,
                    points: meshPoints(t: t),
                    colors: [
                        .nebulaCoal, .nebulaVoid, .nebulaDeep,
                        .nebulaVoid, .nebulaDeep, .nebulaPlum,
                        .nebulaDeep, .nebulaPlum, .nebulaDeep
                    ]
                )
            }
            .ignoresSafeArea()

            HorizonGlow(color: horizon, warmth: warmth)

            // Vignette, so the edges recede and the middle holds the eye.
            RadialGradient(
                colors: [.clear, Color.nebulaCoal.opacity(0.60)],
                center: UnitPoint(x: 0.5, y: 0.4),
                startRadius: 180,
                endRadius: 640
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            StarField(count: 110)

            ParticleDrift(count: 14, seed: 7)
                .opacity(0.5)
        }
    }
}

/// First light: the horizon glows from below the screen's bottom edge, with a
/// thin brighter band right at the line. `warmth` 0 is no glow, 1 is sunrise.
struct HorizonGlow: View {
    let color: Color
    let warmth: Double

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [color.opacity(0.70 * warmth), color.opacity(0.22 * warmth), .clear],
                center: UnitPoint(x: 0.5, y: 1.18),
                startRadius: 20,
                endRadius: 560
            )
            LinearGradient(
                colors: [.clear, color.opacity(0.18 * warmth)],
                startPoint: UnitPoint(x: 0.5, y: 0.78),
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
        .blendMode(.screen)
        .allowsHitTesting(false)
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
                size: Double.random(in: 0.5...2.0, using: &rng),
                opacity: Double.random(in: 0.20...0.90, using: &rng)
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
                // Stars thin out toward the horizon, where the sky is lighter.
                let fade = 1 - 0.75 * star.y * star.y
                ctx.fill(Path(ellipseIn: rect), with: .color(.starWhite.opacity(star.opacity * fade)))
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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
        Group {
            if reduceMotion {
                driftCanvas(t: 0)
            } else {
                TimelineView(.animation) { context in
                    driftCanvas(t: context.date.timeIntervalSinceReferenceDate)
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private func driftCanvas(t: TimeInterval) -> some View {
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
    }
}

struct Particle {
    let x: Double
    let yOffset: Double
    let size: Double
    let opacityBase: Double
    let speed: Double
}

// MARK: - PulsingStar

struct PulsingStar: View {
    let accent: AccentSignature
    var scale: CGFloat = 1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if reduceMotion {
            starBody(phase: 0.55)
        } else {
            PhaseAnimator([0.0, 1.0, 0.0]) { phase in
                starBody(phase: phase)
            } animation: { _ in
                .easeInOut(duration: 1.6)
            }
        }
    }

    private func starBody(phase: Double) -> some View {
        ZStack {
            Circle()
                .fill(accent.glow)
                .frame(width: 40, height: 40)
                .blur(radius: 14)
                .opacity(0.60 + 0.30 * phase)

            Circle()
                .fill(accent.primary.opacity(0.7))
                .frame(width: 16, height: 16)
                .blur(radius: 4)

            Circle()
                .fill(.white)
                .frame(width: 9, height: 9)
                .overlay(
                    Circle().fill(accent.primary.opacity(0.25))
                )

            Sparkle(color: .white.opacity(0.9))
                .frame(width: 28, height: 28)
                .opacity(0.65 + 0.35 * phase)
        }
        .scaleEffect(scale * (1.0 + 0.08 * phase))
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
                .frame(width: 1.2, height: 28)
            Capsule()
                .fill(
                    LinearGradient(colors: [.clear, color, .clear], startPoint: .leading, endPoint: .trailing)
                )
                .frame(width: 28, height: 1.2)
        }
    }
}

// MARK: - HourBar

/// The night on a noon-to-noon track: a lit span from bedtime to the wake
/// time, ending in a dot at the wake time. Noon to noon keeps an overnight
/// span in one piece; on a midnight-to-midnight track it wrapped around the
/// ends. The tick in the middle is midnight. Without a bedtime only the dot
/// is drawn.
struct HourBar: View {
    let wakeFrac: Double
    let accent: AccentSignature
    var sleepFrac: Double? = nil

    private let dot: CGFloat = 7

    var body: some View {
        GeometryReader { geo in
            // The dot travels inside the track: it never pokes past either
            // end, whatever the time.
            let track = max(0, geo.size.width - dot)
            let wakeX = track * position(wakeFrac)
            let sleepX = sleepFrac.map { track * position($0) }
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.07))
                    .frame(height: 3)

                Rectangle()
                    .fill(Color.white.opacity(0.22))
                    .frame(width: 1, height: 7)
                    .offset(x: track * 0.5 + dot / 2 - 0.5)

                if let sleepX, wakeX > sleepX {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [accent.primary.opacity(0.05), accent.primary.opacity(0.75)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: wakeX - sleepX + dot, height: 3)
                        .offset(x: sleepX)
                }

                Circle()
                    .fill(accent.primary)
                    .frame(width: dot, height: dot)
                    .shadow(color: accent.glow, radius: 5)
                    .offset(x: wakeX)
            }
            .frame(height: geo.size.height)
        }
        .frame(height: 8)
    }

    /// Fraction of the day to fraction of the noon-to-noon track.
    private func position(_ frac: Double) -> CGFloat {
        let clamped = min(max(frac, 0), 1)
        return CGFloat((clamped + 0.5).truncatingRemainder(dividingBy: 1))
    }
}
