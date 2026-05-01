import SwiftUI

extension Color {
    static let nightTop = Color(red: 0.043, green: 0.059, blue: 0.173)
    static let nightMid = Color(red: 0.102, green: 0.086, blue: 0.227)
    static let nightBottom = Color(red: 0.176, green: 0.106, blue: 0.306)
    static let moonGold = Color(red: 0.961, green: 0.773, blue: 0.541)
    static let starWhite = Color(red: 0.95, green: 0.96, blue: 1.0)
}

struct NightBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.nightTop, .nightMid, .nightBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [Color.moonGold.opacity(0.08), .clear],
                center: UnitPoint(x: 0.85, y: 0.12),
                startRadius: 10,
                endRadius: 280
            )
            .ignoresSafeArea()
            .blendMode(.screen)

            StarField(count: 120)
        }
    }
}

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

struct GlassCard<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .opacity(0.7)
            )
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white.opacity(0.03))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.5)
            )
    }
}
