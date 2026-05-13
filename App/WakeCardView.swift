import SwiftUI
import UIKit

/// Static, render-friendly view used to produce a shareable PNG via `ImageRenderer`.
/// 9:16 aspect (Instagram Story-friendly) at a base of 540×960 pt — `ImageRenderer.scale`
/// lifts that to retina pixels at export time.
struct WakeCardView: View {
    let person: Person
    let streak: Int
    let date: Date

    static let baseSize = CGSize(width: 540, height: 960)

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()

    private var accent: AccentSignature { personAccent(for: person) }

    private var dateString: String {
        Self.dateFormatter.string(from: date).uppercased()
    }

    var body: some View {
        ZStack {
            background
            content
        }
        .frame(width: Self.baseSize.width, height: Self.baseSize.height)
        .clipped()
    }

    private var background: some View {
        ZStack {
            LinearGradient(
                colors: [
                    .nebulaVoid,
                    .nebulaDeep,
                    accent.floor.opacity(0.85),
                    .nebulaCoal
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            RadialGradient(
                colors: [accent.primary.opacity(0.30), .clear],
                center: UnitPoint(x: 0.5, y: 0.32),
                startRadius: 20,
                endRadius: 320
            )
            .blendMode(.screen)

            // Hand-placed star sparkles for visual texture (deterministic — seeded).
            ForEach(0..<48, id: \.self) { i in
                let seed = Double(i)
                let x = (sin(seed * 12.9898) * 43758.5453).truncatingRemainder(dividingBy: 1.0)
                let y = (sin(seed * 78.233) * 43758.5453).truncatingRemainder(dividingBy: 1.0)
                let size = 1.5 + abs(sin(seed * 1.317)) * 1.5
                Circle()
                    .fill(Color.white.opacity(0.18 + abs(cos(seed * 2.21)) * 0.20))
                    .frame(width: size, height: size)
                    .position(
                        x: abs(x) * Self.baseSize.width,
                        y: abs(y) * Self.baseSize.height
                    )
            }
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            // Top eyebrow
            VStack(spacing: 8) {
                Text(dateString)
                    .font(.system(size: 11, design: .rounded).weight(.semibold))
                    .tracking(3.0)
                    .foregroundStyle(.white.opacity(0.55))
                Text("ROSE WITH")
                    .font(.system(size: 9, design: .rounded).weight(.semibold))
                    .tracking(3.6)
                    .foregroundStyle(.white.opacity(0.40))
            }
            .padding(.top, 80)

            Spacer(minLength: 36)

            VStack(spacing: 10) {
                Text(person.name)
                    .font(.system(size: 42, design: .serif).italic())
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
                    .lineLimit(2)
                    .padding(.horizontal, 24)

                Text(person.role.uppercased())
                    .font(.system(size: 10, design: .rounded).weight(.semibold))
                    .tracking(2.6)
                    .foregroundStyle(.white.opacity(0.50))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, 24)
            }

            Spacer(minLength: 28)

            VStack(spacing: 4) {
                Text("AT")
                    .font(.system(size: 9, design: .rounded).weight(.semibold))
                    .tracking(3.4)
                    .foregroundStyle(.white.opacity(0.45))
                Text(person.displayWakeTime)
                    .font(.system(size: 96, weight: .ultraLight, design: .rounded).monospacedDigit())
                    .foregroundStyle(.white)
                    .shadow(color: accent.glow, radius: 20)
            }

            if streak > 0 {
                Spacer(minLength: 28)
                HStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Day \(streak)")
                        .font(.system(size: 18, design: .rounded).weight(.semibold))
                }
                .foregroundStyle(accent.primary)
                .padding(.horizontal, 18)
                .padding(.vertical, 9)
                .background(
                    Capsule(style: .continuous)
                        .fill(accent.primary.opacity(0.14))
                )
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(accent.primary.opacity(0.45), lineWidth: 0.8)
                )
            }

            Spacer()

            Text("SLEEP LIKE CEO")
                .font(.system(size: 11, design: .rounded).weight(.semibold))
                .tracking(3.6)
                .foregroundStyle(.white.opacity(0.40))
                .padding(.bottom, 56)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Renderer + Transferable

@MainActor
enum WakeCardRenderer {
    static func render(person: Person, streak: Int, date: Date) -> UIImage? {
        let view = WakeCardView(person: person, streak: streak, date: date)
            .environment(\.colorScheme, .dark)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 3.0
        renderer.proposedSize = .init(WakeCardView.baseSize)
        return renderer.uiImage
    }
}

// MARK: - Share sheet wrapper

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

#Preview("Card / Tim Cook day 14") {
    WakeCardView(
        person: Person(
            id: "tim_cook",
            name: "Tim Cook",
            role: "CEO, Apple",
            wakeTime: "03:45",
            sleepTime: "21:30",
            notes: "",
            source: nil,
            dynamicOffsetMinutes: nil
        ),
        streak: 14,
        date: Date()
    )
    .preferredColorScheme(.dark)
}
