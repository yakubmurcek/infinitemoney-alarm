import SwiftUI
import UIKit

struct PersonDetailView: View {
    let person: Person
    @State private var status: String?
    @State private var scheduleSuccessCount = 0
    @State private var isScheduling = false
    @State private var scheduleTask: Task<Void, Never>?
    @State private var removeTask: Task<Void, Never>?
    @State private var alarmState: AlarmSetState = .unknown
    @State private var isRemoving = false
    @State private var ringTrim: CGFloat = 0
    @State private var contentOpacity: Double = 0
    @State private var needsSettingsLink = false

    private var accent: AccentSignature { personAccent(for: person) }

    var body: some View {
        ZStack(alignment: .bottom) {
            DetailNebulaBackground(accent: accent)

            ScrollView {
                VStack(spacing: 36) {
                    Hero(person: person, accent: accent, ringTrim: ringTrim)
                        .padding(.top, 12)

                    StatsRow(person: person, accent: accent)

                    if !person.notes.isEmpty {
                        QuoteBlock(text: person.notes, accent: accent)
                    }

                    if let source = person.source {
                        SourceLine(text: source)
                            .padding(.top, 8)
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, person.source == nil ? 172 : 180)
                .opacity(contentOpacity)
            }
            .scrollIndicators(.hidden)

            VStack(spacing: 12) {
                if let status {
                    StatusPill(text: status)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                if needsSettingsLink, let url = URL(string: UIApplication.openSettingsURLString) {
                    Link(destination: url) {
                        HStack(spacing: 6) {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 11))
                            Text("Open Settings")
                                .font(.system(.footnote, design: .rounded).weight(.medium))
                        }
                        .foregroundStyle(.white.opacity(0.88))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .glassSurface(cornerRadius: 18, materialOpacity: 0.65, borderOpacity: 0.18)
                    }
                    .accessibilityHint("Opens iOS Settings to allow alarms")
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                if alarmState == .set {
                    AlarmSetRow(isRemoving: isRemoving) {
                        removeTask = Task { await removeAlarm() }
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                AlarmCTA(
                    time: person.displayWakeTime,
                    isScheduling: isScheduling,
                    accent: accent,
                    action: {
                        scheduleTask?.cancel()
                        scheduleTask = Task { await schedule() }
                    }
                )
                .disabled(isRemoving)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 18)
            .background(
                LinearGradient(
                    colors: [.clear, Color.black.opacity(0.35), Color.black.opacity(0.55)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 200)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .allowsHitTesting(false)
                .ignoresSafeArea(edges: .bottom)
            )
            .sensoryFeedback(.success, trigger: scheduleSuccessCount)
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) { contentOpacity = 1 }
            withAnimation(.easeOut(duration: 1.5).delay(0.15)) { ringTrim = 1 }
        }
        .task {
            alarmState = await AlarmService.shared.alarmState(for: person)
        }
        .onDisappear {
            scheduleTask?.cancel()
            scheduleTask = nil
            removeTask?.cancel()
            removeTask = nil
        }
    }

    private func removeAlarm() async {
        isRemoving = true
        defer { isRemoving = false }
        let state = await AlarmService.shared.removeAlarm(for: person)
        guard !Task.isCancelled else { return }
        withAnimation(.spring(response: 0.50, dampingFraction: 0.85)) {
            switch state {
            case .notSet:
                alarmState = .notSet
                status = "Alarm removed"
            case .set:
                // Cancel failed; the alarm is still scheduled.
                alarmState = .set
                status = "Couldn't remove the alarm. Try again."
            case .unknown:
                // Couldn't confirm removal — keep claiming the alarm exists
                // rather than silently hiding it. An alarm app over-reports.
                alarmState = .set
                status = "Couldn't confirm the alarm state. Try again."
            }
        }
    }

    private func schedule() async {
        isScheduling = true
        defer { isScheduling = false }
        let resolved = person.resolvedWake()
        do {
            try await AlarmService.shared.scheduleWakeAlarm(for: person, at: resolved)
            guard !Task.isCancelled else { return }
            withAnimation(.spring(response: 0.50, dampingFraction: 0.85)) {
                status = "Alarm set for \(resolved.display)"
                needsSettingsLink = false
                alarmState = .set
            }
            scheduleSuccessCount += 1
        } catch is CancellationError {
            return
        } catch {
            guard !Task.isCancelled else { return }
            let isAuthError = (error as? AlarmServiceError) == .notAuthorized
            withAnimation(.spring(response: 0.50, dampingFraction: 0.85)) {
                if isAuthError {
                    status = error.localizedDescription
                    needsSettingsLink = true
                } else {
                    status = "Couldn't set the alarm. Try again."
                    needsSettingsLink = false
                }
            }
            // The replace flow may have removed the previous alarm before
            // failing — re-query so the row never claims more than is true.
            let state = await AlarmService.shared.alarmState(for: person)
            guard !Task.isCancelled else { return }
            withAnimation { alarmState = state }
        }
    }
}

// MARK: - Hero

private struct Hero: View {
    let person: Person
    let accent: AccentSignature
    let ringTrim: CGFloat

    var body: some View {
        VStack(spacing: 18) {
            Text(person.role.uppercased())
                .font(.system(.caption2, design: .rounded).weight(.semibold))
                .foregroundStyle(.white.opacity(0.55))
                .tracking(2.6)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            Text(person.name)
                .font(.system(size: 34, design: .serif).italic())
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.85)
                .lineLimit(1)

            ZStack {
                Aurora(accent: accent)
                    .frame(width: 320, height: 320)
                    .scaleEffect(1.05)
                    .opacity(0.22)

                SleepClockFace(person: person, accent: accent, trim: ringTrim)
                    .frame(width: 260, height: 260)
            }
            .frame(width: 320, height: 320)
            .visualEffect { content, geo in
                let minY = geo.frame(in: .scrollView).minY
                let scrolled = max(0, -minY)
                return content
                    .opacity(1 - min(scrolled / 220, 0.85))
                    .scaleEffect(1 - min(scrolled / 900, 0.06))
                    .blur(radius: min(scrolled / 40, 6))
            }

            if person.dynamicOffsetMinutes != nil {
                Text("DYNAMIC TEST")
                    .font(.system(.caption2, design: .rounded).weight(.semibold))
                    .foregroundStyle(accent.primary.opacity(0.7))
                    .tracking(2.0)
                    .padding(.top, -4)
            }
        }
    }

}

// MARK: - Sleep clock face

private struct SleepClockFace: View {
    let person: Person
    let accent: AccentSignature
    let trim: CGFloat

    var body: some View {
        GeometryReader { geo in
            let radius = min(geo.size.width, geo.size.height) / 2

            ZStack {
                Circle()
                    .stroke(accent.primary.opacity(0.10), lineWidth: 1)

                ForEach(0..<24, id: \.self) { h in
                    Rectangle()
                        .fill(accent.primary.opacity(h % 6 == 0 ? 0.55 : 0.12))
                        .frame(width: 1, height: h % 6 == 0 ? 9 : 4)
                        .offset(y: -(radius - 1))
                        .rotationEffect(.degrees(Double(h) / 24 * 360))
                }

                SleepArc(sleepFrac: sleepFrac, wakeFrac: wakeFrac, trim: trim)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(stops: [
                                .init(color: accent.primary.opacity(0.0), location: 0.0),
                                .init(color: accent.primary.opacity(0.55), location: 0.5),
                                .init(color: accent.primary, location: 1.0)
                            ]),
                            center: .center,
                            startAngle: .degrees(sleepFrac * 360 - 90),
                            endAngle: .degrees(sleepFrac * 360 - 90 + arcLengthDegrees)
                        ),
                        style: StrokeStyle(lineWidth: 3.0, lineCap: .round)
                    )

                if trim > 0.05 {
                    let angle = wakeFrac * 2 * .pi - .pi / 2
                    let cx = geo.size.width / 2 + cos(angle) * radius
                    let cy = geo.size.height / 2 + sin(angle) * radius
                    PulsingStar(accent: accent)
                        .position(x: cx, y: cy)
                        .opacity(Double(trim))
                }

                VStack(spacing: 8) {
                    Text("RISES AT")
                        .font(.system(.caption2, design: .rounded).weight(.semibold))
                        .foregroundStyle(.white.opacity(0.55))
                        .tracking(3.0)
                    Text(person.displayWakeTime)
                        .font(.system(size: 60, weight: .ultraLight, design: .rounded).monospacedDigit())
                        .foregroundStyle(.white)
                        .shadow(color: accent.glow, radius: 16)
                }
            }
        }
    }

    private var sleepFrac: Double {
        let s = Person.parseHHMM(person.sleepTime, fallback: (22, 0))
        return Double(s.hour * 60 + s.minute) / 1440.0
    }

    private var wakeFrac: Double {
        let w = person.wakeComponents
        return Double(w.hour * 60 + w.minute) / 1440.0
    }

    private var arcLengthDegrees: Double {
        var len = wakeFrac - sleepFrac
        if len <= 0 { len += 1.0 }
        return len * 360
    }
}

private struct SleepArc: Shape {
    let sleepFrac: Double
    let wakeFrac: Double
    var trim: CGFloat

    var animatableData: CGFloat {
        get { trim }
        set { trim = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2

        var length = wakeFrac - sleepFrac
        if length <= 0 { length += 1.0 }

        let startDeg = sleepFrac * 360 - 90
        let endDeg = startDeg + length * 360 * Double(trim)

        p.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(startDeg),
            endAngle: .degrees(endDeg),
            clockwise: false
        )
        return p
    }
}

// MARK: - Stats row

private struct StatsRow: View {
    let person: Person
    let accent: AccentSignature

    var body: some View {
        HStack(spacing: 0) {
            StatColumn(label: "Sleep", value: person.sleepTime)
            VerticalHairline()
            StatColumn(label: "Wake", value: person.displayWakeTime)
            VerticalHairline()
            StatColumn(label: "Window", value: sleepWindow)
        }
        .padding(.vertical, 26)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(accent.primary.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
        )
    }

    private var sleepWindow: String {
        let s = Person.parseHHMM(person.sleepTime, fallback: (22, 0))
        let w = person.wakeComponents
        var minutes = (w.hour * 60 + w.minute) - (s.hour * 60 + s.minute)
        if minutes <= 0 { minutes += 24 * 60 }
        let h = minutes / 60
        let m = minutes % 60
        return m == 0 ? "\(h)h" : "\(h)h \(m)m"
    }
}

private struct StatColumn: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 8) {
            Text(label.uppercased())
                .font(.system(size: 10, design: .rounded).weight(.semibold))
                .foregroundStyle(.white.opacity(0.5))
                .tracking(1.8)
            Text(value)
                .font(.system(size: 20, design: .rounded).weight(.medium).monospacedDigit())
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct VerticalHairline: View {
    var body: some View {
        Rectangle()
            .fill(Color.white.opacity(0.10))
            .frame(width: 0.5, height: 36)
    }
}

// MARK: - Quote

private struct QuoteBlock: View {
    let text: String
    let accent: AccentSignature

    var body: some View {
        HStack(alignment: .top, spacing: 18) {
            Rectangle()
                .fill(accent.primary.opacity(0.30))
                .frame(width: 1)
                .frame(maxHeight: .infinity)

            VStack(alignment: .leading, spacing: 4) {
                Text("\u{201C}")
                    .font(.custom("Georgia", size: 56))
                    .foregroundStyle(accent.primary.opacity(0.55))
                    .offset(y: 8)
                    .frame(height: 28)

                Text(text)
                    .font(.custom("Georgia", size: 19))
                    .italic()
                    .foregroundStyle(.white.opacity(0.92))
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Source

private struct SourceLine: View {
    let text: String
    var body: some View {
        Text("— \(text.uppercased())")
            .font(.system(.caption2, design: .rounded).weight(.medium))
            // Deliberately dim attribution line. Reads ~5:1 on the dark base
            // areas; kept subtle by design over the brighter mesh floor.
            .foregroundStyle(.white.opacity(0.5))
            .tracking(1.8)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }
}

// MARK: - CTA

/// Compact confirmation row shown while this person's alarm is scheduled.
private struct AlarmSetRow: View {
    let isRemoving: Bool
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "bell.badge.fill")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.75))
                .accessibilityHidden(true)

            Text("Alarm set")
                .font(.system(.footnote, design: .rounded).weight(.medium))
                .foregroundStyle(.white.opacity(0.75))

            Spacer()

            Button(action: onRemove) {
                Text(isRemoving ? "Removing…" : "Remove")
                    .font(.system(.footnote, design: .rounded).weight(.medium))
                    .foregroundStyle(.white.opacity(0.55))
            }
            .buttonStyle(PressStyle(scale: 0.96))
            .disabled(isRemoving)
            .accessibilityLabel("Remove alarm")
            .accessibilityHint("Cancels this person's scheduled wake-up")
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .glassSurface(cornerRadius: 18, materialOpacity: 0.5, borderOpacity: 0.12)
    }
}

private struct AlarmCTA: View {
    let time: String
    let isScheduling: Bool
    let accent: AccentSignature
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if isScheduling {
                    Image(systemName: "circle.dotted")
                        .font(.system(size: 16, weight: .semibold))
                        .symbolEffect(.rotate, options: .repeating)
                } else {
                    Image(systemName: "sun.horizon.fill")
                        .font(.system(size: 16, weight: .semibold))
                }
                Text(isScheduling ? "Scheduling…" : "Wake at \(time)")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .monospacedDigit()
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                ZStack {
                    Capsule(style: .continuous)
                        .fill(Color.nebulaCoal)

                    LinearGradient(
                        colors: [
                            accent.primary.opacity(0.22),
                            accent.secondary.opacity(0.10),
                            .clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )

                    LinearGradient(
                        colors: [Color.white.opacity(0.06), .clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                }
            )
            .clipShape(Capsule(style: .continuous))
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(accent.primary.opacity(0.45), lineWidth: 0.8)
            )
            .shadow(color: accent.glow.opacity(0.45), radius: 24, x: 0, y: 12)
            .shadow(color: Color.black.opacity(0.45), radius: 6, x: 0, y: 3)
        }
        .disabled(isScheduling)
        .buttonStyle(PressStyle(scale: 0.97, damping: 0.70))
    }
}

private struct StatusPill: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(.footnote, design: .rounded).weight(.medium))
            .foregroundStyle(.white.opacity(0.9))
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .background(
                Capsule(style: .continuous)
                    .fill(.ultraThinMaterial)
                    .opacity(0.85)
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5)
            )
    }
}

// MARK: - Previews

#Preview("Detail / 03:00 violet") {
    NavigationStack {
        PersonDetailView(person: Person(
            id: "p1",
            name: "The Court-Side Editor",
            role: "Founder, Amazon",
            wakeTime: "03:00",
            sleepTime: "21:00",
            notes: "Reads physical newspapers in silence before the world begins to ask questions of him.",
            source: "CNBC, 2018",
            dynamicOffsetMinutes: nil
        ))
    }
    .preferredColorScheme(.dark)
}

#Preview("Detail / 04:30 rose") {
    NavigationStack {
        PersonDetailView(person: Person(
            id: "p2",
            name: "The Pre-Dawn Founder",
            role: "Sample profile",
            wakeTime: "04:30",
            sleepTime: "21:30",
            notes: "Reads ~700 user emails before sunrise. The first hour belongs to him — quiet, deliberate, before the world demands an answer.",
            source: "Time Magazine, 2014",
            dynamicOffsetMinutes: nil
        ))
    }
    .preferredColorScheme(.dark)
}

#Preview("Detail / 06:30 amber") {
    NavigationStack {
        PersonDetailView(person: Person(
            id: "p3",
            name: "The Four-Hour Sleeper",
            role: "Former CEO, PepsiCo",
            wakeTime: "06:30",
            sleepTime: "23:00",
            notes: "Writes by hand for the first hour — letters to her team, plans for the day, things her morning self knows that her evening self forgets.",
            source: nil,
            dynamicOffsetMinutes: nil
        ))
    }
    .preferredColorScheme(.dark)
}

#Preview("Detail / 07:30 peach") {
    NavigationStack {
        PersonDetailView(person: Person(
            id: "p4",
            name: "The Reformed Night Owl",
            role: "Co-founder, LinkedIn",
            wakeTime: "07:30",
            sleepTime: "00:00",
            notes: "A late riser by tech standards. Believes that the night before is the morning's foundation, not its enemy.",
            source: "Masters of Scale",
            dynamicOffsetMinutes: nil
        ))
    }
    .preferredColorScheme(.dark)
}
