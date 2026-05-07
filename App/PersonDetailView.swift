import SwiftUI
import UIKit

struct PersonDetailView: View {
    let person: Person
    @State private var status: String?
    @State private var scheduleSuccessCount = 0
    @State private var isScheduling = false
    @State private var scheduleTask: Task<Void, Never>?
    @State private var ringTrim: CGFloat = 0
    @State private var contentOpacity: Double = 0
    @State private var needsSettingsLink = false
    @State private var selectedWeekdays: Set<Locale.Weekday> = []
    @State private var shareImage: UIImage?
    @AppStorage(DefaultsKey.bedtimeNudgesEnabled) private var bedtimeNudgesEnabled: Bool = true

    private var accent: AccentSignature { personAccent(for: person) }
    private var hasBedtime: Bool { person.sleepTime != "--:--" }

    private var bedtimeNudgeDisplay: String {
        let parts = person.sleepTime.split(separator: ":")
        guard parts.count == 2,
              let h = Int(parts[0]),
              let m = Int(parts[1]) else { return person.sleepTime }
        var total = h * 60 + m - NudgeService.leadMinutes
        if total < 0 { total += 24 * 60 }
        return String(format: "%02d:%02d", total / 60, total % 60)
    }

    private var recurrenceKey: String { "alarm.recur.\(person.id)" }

    private static let weekdayBitOrder: [Locale.Weekday] = [
        .sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday
    ]

    private static func decodeWeekdays(_ mask: Int) -> Set<Locale.Weekday> {
        var result: Set<Locale.Weekday> = []
        for (i, d) in weekdayBitOrder.enumerated() where mask & (1 << i) != 0 {
            result.insert(d)
        }
        return result
    }

    private static func encodeWeekdays(_ days: Set<Locale.Weekday>) -> Int {
        var mask = 0
        for (i, d) in weekdayBitOrder.enumerated() where days.contains(d) {
            mask |= 1 << i
        }
        return mask
    }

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
                .padding(.bottom, person.source == nil ? 280 : 288)
                .opacity(contentOpacity)
            }
            .scrollIndicators(.hidden)

            VStack(spacing: 12) {
                if let status {
                    StatusPill(text: status)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                if person.dynamicOffsetMinutes == nil {
                    RepeatRow(selection: $selectedWeekdays, accent: accent)
                        .onChange(of: selectedWeekdays) { _, newValue in
                            UserDefaults.standard.set(
                                Self.encodeWeekdays(newValue),
                                forKey: recurrenceKey
                            )
                        }
                }

                if hasBedtime {
                    BedtimeNudgeRow(
                        nudgeTime: bedtimeNudgeDisplay,
                        isOn: $bedtimeNudgesEnabled,
                        accent: accent
                    )
                    .onChange(of: bedtimeNudgesEnabled) { _, newValue in
                        if !newValue {
                            Task { await NudgeService.shared.cancelAllBedtimeNudges() }
                        }
                    }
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

                AlarmCTA(
                    time: person.displayWakeTime,
                    isScheduling: isScheduling,
                    accent: accent,
                    action: {
                        scheduleTask?.cancel()
                        scheduleTask = Task { await schedule() }
                    }
                )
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
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    shareImage = WakeCardRenderer.render(
                        person: person,
                        streak: WakeJournal.shared.streak(for: person.id),
                        date: Date()
                    )
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundStyle(.white.opacity(0.85))
                }
                .accessibilityLabel("Share wake card")
            }
        }
        .sheet(isPresented: Binding(
            get: { shareImage != nil },
            set: { if !$0 { shareImage = nil } }
        )) {
            if let image = shareImage {
                ShareSheet(items: [image])
                    .presentationDetents([.medium, .large])
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) { contentOpacity = 1 }
            withAnimation(.easeOut(duration: 1.5).delay(0.15)) { ringTrim = 1 }
            selectedWeekdays = Self.decodeWeekdays(
                UserDefaults.standard.integer(forKey: recurrenceKey)
            )
        }
        .onDisappear {
            scheduleTask?.cancel()
            scheduleTask = nil
        }
    }

    private func schedule() async {
        isScheduling = true
        defer { isScheduling = false }
        let resolved = person.resolvedWake()
        do {
            try await AlarmService.shared.scheduleWakeAlarm(
                for: person,
                at: resolved,
                repeatsOn: selectedWeekdays
            )
            guard !Task.isCancelled else { return }

            if bedtimeNudgesEnabled, hasBedtime {
                await NudgeService.shared.scheduleBedtimeNudge(for: person)
            } else {
                await NudgeService.shared.cancelBedtimeNudge(for: person)
            }

            for date in WakeJournal.upcomingWakes(
                wakeHour: resolved.hour,
                wakeMinute: resolved.minute,
                weekdays: selectedWeekdays
            ) {
                WakeJournal.shared.recordPending(personId: person.id, scheduledFor: date)
            }

            withAnimation(.spring(response: 0.50, dampingFraction: 0.85)) {
                status = "Alarm set for \(resolved.display)"
                needsSettingsLink = false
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
        let s = parseHHMM(person.sleepTime)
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

private func parseHHMM(_ hhmm: String) -> (hour: Int, minute: Int) {
    let parts = hhmm.split(separator: ":")
    guard parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) else { return (22, 0) }
    return (h, m)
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
        let s = parseHHMM(person.sleepTime)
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
            .foregroundStyle(.white.opacity(0.32))
            .tracking(1.8)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }
}

// MARK: - CTA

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

private struct RepeatRow: View {
    @Binding var selection: Set<Locale.Weekday>
    let accent: AccentSignature

    private static let displayOrder: [Locale.Weekday] = [
        .monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday
    ]
    private static let weekendDays: Set<Locale.Weekday> = [.saturday, .sunday]
    private static let weekdays: Set<Locale.Weekday> = [
        .monday, .tuesday, .wednesday, .thursday, .friday
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "repeat")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(accent.primary.opacity(0.75))
                Text("Repeat")
                    .font(.system(.footnote, design: .rounded).weight(.medium))
                    .foregroundStyle(.white.opacity(0.85))
                Spacer(minLength: 4)
                Text(subtitle)
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(.white.opacity(0.50))
            }

            HStack(spacing: 6) {
                ForEach(Self.displayOrder, id: \.self) { day in
                    WeekdayChip(
                        label: Self.label(for: day),
                        accessibilityName: Self.accessibilityName(for: day),
                        isOn: selection.contains(day),
                        accent: accent
                    ) {
                        if selection.contains(day) {
                            selection.remove(day)
                        } else {
                            selection.insert(day)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .opacity(0.55)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
        )
    }

    private var subtitle: String {
        if selection.isEmpty { return "Once" }
        if selection.count == 7 { return "Every day" }
        if selection == Self.weekdays { return "Weekdays" }
        if selection == Self.weekendDays { return "Weekends" }
        return "\(selection.count)× / week"
    }

    private static func label(for day: Locale.Weekday) -> String {
        switch day {
        case .monday: return "M"
        case .tuesday: return "T"
        case .wednesday: return "W"
        case .thursday: return "T"
        case .friday: return "F"
        case .saturday: return "S"
        case .sunday: return "S"
        @unknown default: return "?"
        }
    }

    fileprivate static func accessibilityName(for day: Locale.Weekday) -> String {
        switch day {
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        case .sunday: return "Sunday"
        @unknown default: return ""
        }
    }
}

private struct WeekdayChip: View {
    let label: String
    let accessibilityName: String
    let isOn: Bool
    let accent: AccentSignature
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 13, design: .rounded).weight(.semibold))
                .foregroundStyle(isOn ? Color.white : Color.white.opacity(0.50))
                .frame(maxWidth: .infinity)
                .frame(height: 30)
                .background(
                    Capsule(style: .continuous)
                        .fill(isOn ? accent.primary.opacity(0.55) : Color.white.opacity(0.05))
                )
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(
                            isOn ? accent.primary.opacity(0.7) : Color.white.opacity(0.12),
                            lineWidth: 0.8
                        )
                )
        }
        .buttonStyle(PressStyle(scale: 0.94))
        .accessibilityLabel(accessibilityName)
        .accessibilityValue(isOn ? "selected" : "not selected")
    }
}

private struct BedtimeNudgeRow: View {
    let nudgeTime: String
    @Binding var isOn: Bool
    let accent: AccentSignature

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "moon.zzz.fill")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(accent.primary.opacity(0.75))

            VStack(alignment: .leading, spacing: 1) {
                Text("Wind-down nudge")
                    .font(.system(.footnote, design: .rounded).weight(.medium))
                    .foregroundStyle(.white.opacity(0.85))
                Text("Reminds at \(nudgeTime)")
                    .font(.system(size: 11, design: .rounded).monospacedDigit())
                    .foregroundStyle(.white.opacity(0.45))
            }

            Spacer(minLength: 8)

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(accent.primary)
                .scaleEffect(0.85, anchor: .trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .opacity(0.55)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
        )
        .accessibilityElement(children: .combine)
        .accessibilityHint("Notifies you 30 minutes before your role model's bedtime")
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
            name: "Jeff Bezos",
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
            name: "Tim Cook",
            role: "CEO, Apple",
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
            name: "Indra Nooyi",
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
            name: "Reid Hoffman",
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
