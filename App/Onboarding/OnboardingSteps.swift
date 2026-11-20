import SwiftUI

// MARK: - Welcome

struct WelcomeStep: View {
    let people: [Person]
    let onStart: () -> Void
    @State private var visible = false

    private var mornings: [Double] {
        people.filter { $0.dynamicOffsetMinutes == nil }.compactMap { p in
            Person.components(from: p.wakeTime).map { Double($0.hour * 60 + $0.minute) / 1440 }
        }
    }

    /// Said up front: people hate learning the price only after a quiz
    /// (research D7).
    private var priceLine: String {
        if let plan = Store.shared.plans.first(where: { $0.trialDays != nil }), let days = plan.trialDays {
            return "\(days) days free, then \(plan.price)/\(plan.unit). 30 seconds to your plan."
        }
        return "30 seconds to your plan."
    }

    private var tickerPeople: [Person] {
        Person.inWakeOrder(people.filter { $0.dynamicOffsetMinutes == nil })
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 24)

            OrbitRing(time: "04:15", caption: "BOB IGER", accent: .dawnBand, markers: mornings)
                .frame(width: 230, height: 230)
                .opacity(visible ? 1 : 0)
                .scaleEffect(visible ? 1 : 0.92)
                .animation(.easeOut(duration: 1.0), value: visible)
                .accessibilityHidden(true)

            Spacer(minLength: 24)

            VStack(spacing: 14) {
                Eyebrow(text: "SLEEP LIKE CEO")
                Text("Wake up at the hour of the people you admire.")
                    .scaledFont(34, relativeTo: .largeTitle, design: .serif)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text("Real wake times and bedtimes of \(tickerPeople.count) CEOs and founders, from interviews in Vogue, CNBC and 60 Minutes. Pick one and their alarm is set.")
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.62))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 28)
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 12)
            .animation(.easeOut(duration: 0.8).delay(0.25), value: visible)

            WakeTicker(people: tickerPeople)
                .padding(.top, 26)
                .opacity(visible ? 1 : 0)
                .animation(.easeOut(duration: 0.8).delay(0.5), value: visible)

            Spacer(minLength: 24)

            PrimaryButton(title: "Find my wake-up time", accent: .dawnBand, action: onStart)
                .padding(.horizontal, 24)
            Text(priceLine)
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.45))
                .padding(.top, 10)
                .padding(.bottom, 12)
        }
        .onAppear { visible = true }
    }
}

/// A row of wake times sliding past: the roster at a glance.
private struct WakeTicker: View {
    let people: [Person]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { context in
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                let itemWidth: CGFloat = 132
                let total = itemWidth * CGFloat(people.count)
                let offset = CGFloat(t * 22).truncatingRemainder(dividingBy: max(total, 1))
                HStack(spacing: 0) {
                    ForEach(0..<2, id: \.self) { _ in
                        ForEach(people) { person in
                            VStack(spacing: 2) {
                                Text(person.wakeTime)
                                    .font(.system(.title3, design: .rounded).weight(.medium).monospacedDigit())
                                    .foregroundStyle(.white.opacity(0.9))
                                Text(person.name)
                                    .font(.system(.caption, design: .serif).italic())
                                    .foregroundStyle(.white.opacity(0.5))
                                    .lineLimit(1)
                            }
                            .frame(width: itemWidth)
                        }
                    }
                }
                .offset(x: -offset)
                .frame(width: geo.size.width, alignment: .leading)
            }
        }
        .frame(height: 48)
        .mask(LinearGradient(colors: [.clear, .black, .black, .clear], startPoint: .leading, endPoint: .trailing))
        .accessibilityElement()
        .accessibilityLabel(people.prefix(3).map { "\($0.name) \($0.wakeTime)" }.joined(separator: ", "))
    }
}

// MARK: - Target hour

struct TargetHourStep: View {
    let people: [Person]
    @Binding var selection: String?
    let accent: AccentSignature
    let onContinue: () -> Void

    var body: some View {
        QuestionLayout(
            header: StepHeader(
                eyebrow: "YOUR GOAL",
                title: "Whose morning do you want?",
                subtitle: "Pick a wake-up time. You can switch any day."
            ),
            buttonTitle: "Continue",
            accent: accent,
            canContinue: selection != nil
        ) {
            ForEach(Person.inWakeOrder(people.filter { $0.dynamicOffsetMinutes == nil })) { person in
                PersonOptionCard(person: person, selected: selection == person.id) {
                    selection = person.id
                }
            }
        } onContinue: { onContinue() }
    }
}

private struct PersonOptionCard: View {
    let person: Person
    let selected: Bool
    let action: () -> Void

    var body: some View {
        let accent = personAccent(for: person)
        Button(action: action) {
            HStack(spacing: 14) {
                Text(person.wakeTime)
                    .font(.system(size: 24, weight: .medium, design: .rounded).monospacedDigit())
                    .foregroundStyle(.white)
                    .frame(width: 74, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    Text(person.name)
                        .font(.system(.body, design: .serif).italic())
                        .foregroundStyle(.white)
                    Text(person.role)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.5))
                        .lineLimit(1)
                }
                Spacer(minLength: 6)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(selected ? accent.glow : .white.opacity(0.25))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 13)
            .glassSurface(cornerRadius: 20, materialOpacity: selected ? 0.7 : 0.45, borderOpacity: selected ? 0 : 0.08)
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(accent.glow.opacity(selected ? 0.8 : 0), lineWidth: 1.2)
            )
            .contentShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(PressStyle(scale: 0.985))
        .sensoryFeedback(.selection, trigger: selected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("target-\(person.id)")
    }
}

// MARK: - Plan

struct PlanStep: View {
    let person: Person
    let answers: QuizAnswers
    let accent: AccentSignature
    let onContinue: () -> Void

    @State private var progress = 0
    @State private var ready = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var building: [String] {
        [
            "Reading your answers",
            "Matching \(person.name)'s hours",
            "Working out your bedtime",
        ]
    }

    var body: some View {
        VStack(spacing: 0) {
            if ready {
                ScrollView {
                    result
                        .padding(.horizontal, 24)
                        .padding(.top, 18)
                        .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)
                .transition(.opacity.combined(with: .move(edge: .bottom)))

                PrimaryButton(title: "See my plan", accent: accent, action: onContinue)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 16)
                    .transition(.opacity)
            } else {
                Spacer()
                buildingView
                Spacer()
            }
        }
        .task {
            let step: Duration = reduceMotion ? .milliseconds(250) : .milliseconds(650)
            for i in 1...building.count {
                try? await Task.sleep(for: step)
                withAnimation(.easeOut(duration: 0.3)) { progress = i }
            }
            try? await Task.sleep(for: .milliseconds(350))
            withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) { ready = true }
        }
    }

    private var buildingView: some View {
        VStack(spacing: 26) {
            ProgressRing(fraction: Double(progress) / Double(building.count), accent: accent)
                .frame(width: 96, height: 96)
            VStack(alignment: .leading, spacing: 14) {
                ForEach(Array(building.enumerated()), id: \.offset) { i, line in
                    HStack(spacing: 12) {
                        Image(systemName: progress > i ? "checkmark.circle.fill" : "circle.dotted")
                            .foregroundStyle(progress > i ? accent.glow : .white.opacity(0.3))
                            .contentTransition(.symbolEffect(.replace))
                        Text(line)
                            .font(.callout)
                            .foregroundStyle(.white.opacity(progress > i ? 0.9 : 0.45))
                    }
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Building your plan")
    }

    private var result: some View {
        VStack(alignment: .leading, spacing: 22) {
            StepHeader(eyebrow: "YOUR PLAN", title: "Wake at \(person.wakeTime), like \(person.name).", subtitle: nil)

            HStack(spacing: 16) {
                PersonAvatar(person: person, accent: accent, size: 58)
                VStack(alignment: .leading, spacing: 4) {
                    Text(person.name)
                        .font(.system(.title3, design: .serif).italic())
                        .foregroundStyle(.white)
                    Text(person.role)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.55))
                }
                Spacer()
            }
            .padding(16)
            .glassSurface(cornerRadius: 22)

            VStack(spacing: 0) {
                PlanRow(symbol: "alarm", title: "Alarm", value: person.wakeTime, accent: accent)
                Divider().overlay(Color.white.opacity(0.08))
                PlanRow(symbol: "moon.stars", title: "In bed by", value: person.sleepTime, accent: accent)
                if let minutes = Quiz.sleepMinutes(for: person) {
                    Divider().overlay(Color.white.opacity(0.08))
                    PlanRow(symbol: "bed.double", title: "Sleep", value: Quiz.durationText(minutes: minutes), accent: accent)
                }
                if let earlier = Quiz.minutesEarlier(target: person, currentWake: answers.currentWake) {
                    Divider().overlay(Color.white.opacity(0.08))
                    PlanRow(symbol: "sunrise", title: "Gained each morning", value: "+\(Quiz.durationText(minutes: earlier))", accent: accent)
                }
            }
            .padding(.horizontal, 16)
            .glassSurface(cornerRadius: 22)

            VStack(alignment: .leading, spacing: 8) {
                Eyebrow(text: "THEIR FIRST HOUR", size: 10)
                Text(person.notes)
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
                if let source = person.source {
                    Text("Source: \(source)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.4))
                }
            }

            Label {
                Text(Quiz.obstacleAnswer(answers.obstacle))
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: "checkmark.seal.fill").foregroundStyle(accent.glow)
            }
        }
    }
}

private struct PlanRow: View {
    let symbol: String
    let title: String
    let value: String
    let accent: AccentSignature

    var body: some View {
        HStack {
            Image(systemName: symbol)
                .foregroundStyle(accent.glow)
                .frame(width: 26)
            Text(title)
                .font(.callout)
                .foregroundStyle(.white.opacity(0.7))
            Spacer()
            Text(value)
                .font(.system(.title3, design: .rounded).weight(.medium).monospacedDigit())
                .foregroundStyle(.white)
        }
        .padding(.vertical, 13)
        .accessibilityElement(children: .combine)
    }
}

private struct ProgressRing: View {
    let fraction: Double
    let accent: AccentSignature

    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.1), lineWidth: 5)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(accent.glow, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: accent.glow.opacity(0.6), radius: 6)
            Text("\(Int(fraction * 100))%")
                .font(.system(.title3, design: .rounded).monospacedDigit())
                .foregroundStyle(.white)
                .contentTransition(.numericText())
        }
        .animation(.easeOut(duration: 0.5), value: fraction)
    }
}

// MARK: - First alarm

/// After unlocking: the alarm permission, asked at the moment it means
/// something, then their person's alarm, set for tomorrow.
struct FirstAlarmStep: View {
    let person: Person
    let accent: AccentSignature
    let onDone: () -> Void

    @State private var state: Phase = .ask
    @State private var remindTrial = true
    private let hasTrial = Store.shared.activeTrialProductID != nil

    enum Phase: Equatable { case ask, working, set(String), denied, failed }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            OrbitRing(time: person.wakeTime, caption: "TOMORROW", accent: accent)
                .frame(width: 210, height: 210)
                .accessibilityHidden(true)
            Spacer(minLength: 20)

            VStack(spacing: 12) {
                Eyebrow(text: headerEyebrow)
                Text(title)
                    .scaledFont(30, relativeTo: .largeTitle, design: .serif)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("firstAlarmTitle")
                Text(subtitle)
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.62))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 28)

            if hasTrial, state == .ask {
                Toggle(isOn: $remindTrial) {
                    Text("Remind me before my trial ends")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                }
                .tint(accent.primary)
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .glassSurface(cornerRadius: 18)
                .padding(.horizontal, 24)
                .padding(.top, 22)
            }

            Spacer(minLength: 24)

            switch state {
            case .ask, .working:
                PrimaryButton(title: "Set my \(person.wakeTime) alarm", accent: accent, enabled: state == .ask) {
                    Task { await setAlarm() }
                }
                .padding(.horizontal, 24)
                Button("Not now") {
                    Task {
                        await scheduleReminderIfWanted()
                        onDone()
                    }
                }
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(.vertical, 12)
            case .set, .denied, .failed:
                PrimaryButton(title: "Continue", accent: accent) { onDone() }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
            }
        }
        .padding(.bottom, 12)
        .animation(.easeOut(duration: 0.3), value: state)
    }

    private var headerEyebrow: String {
        if case .set = state { return "ALARM ON" }
        return "LAST STEP"
    }

    private var title: String {
        switch state {
        case .ask, .working: "Let \(person.name)'s morning ring."
        case .set(let time): "Alarm set for \(time)."
        case .denied: "Alarms are off for now."
        case .failed: "That didn't work."
        }
    }

    private var subtitle: String {
        switch state {
        case .ask, .working: "iOS asks once to allow alarms. Like Clock, they ring through silent mode and Focus."
        case .set: "In bed by \(person.sleepTime) to make it easy. Change it any time from their page."
        case .denied: "Turn on alarms in Settings when you are ready. You can set it from their page."
        case .failed: "You can set it from their page in the list."
        }
    }

    private func setAlarm() async {
        state = .working
        let auth = await AlarmService.shared.requestAuthorization()
        Analytics.track(.alarmPermission, ["result": "\(auth)", "where": "onboarding"])
        guard auth == .authorized else {
            state = auth == .denied ? .denied : .failed
            await scheduleReminderIfWanted()
            return
        }
        do {
            let wake = person.resolvedWake()
            try await AlarmService.shared.scheduleWakeAlarm(for: person, at: wake, repeatsDaily: false)
            AlarmLedger.recordScheduled(person: person, wake: wake, repeats: false)
            Analytics.track(.alarmSet, ["person": person.id, "repeats": false, "where": "onboarding"])
            state = .set(wake.display)
        } catch {
            state = .failed
        }
        await scheduleReminderIfWanted()
    }

    private func scheduleReminderIfWanted() async {
        guard hasTrial, remindTrial else { return }
        let plan = Store.shared.plans.first { $0.trialDays != nil }
        await TrialReminder.schedule(
            trialDays: plan?.trialDays ?? 3,
            price: plan.map { "\($0.price)/\($0.unit)" }
        )
    }
}
