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

            OrbitRing(time: "04:15", caption: "Bob Iger", captionIsName: true, accent: .dawnBand, markers: mornings)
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
                Text("Wake times and bedtimes of \(tickerPeople.count) leaders, from their interviews with Vogue, CNBC, 60 Minutes and more. Pick one and their alarm is set.")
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
                .foregroundStyle(.white.opacity(0.55))
                .padding(.top, 10)
            Text("Not affiliated with or endorsed by anyone shown.")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.35))
                .padding(.top, 4)
                .padding(.bottom, 10)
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
        .mask(
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0), .init(color: .clear, location: 0.06),
                    .init(color: .black, location: 0.3), .init(color: .black, location: 0.7),
                    .init(color: .clear, location: 0.94), .init(color: .clear, location: 1),
                ],
                startPoint: .leading, endPoint: .trailing
            )
        )
        .accessibilityElement()
        .accessibilityLabel(people.prefix(3).map { "\($0.name) \($0.wakeTime)" }.joined(separator: ", "))
    }
}

// MARK: - Target hour

struct TargetHourStep: View {
    let people: [Person]
    @Binding var selection: String?
    var currentWake: String? = nil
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
                PersonOptionCard(
                    person: person,
                    selected: selection == person.id,
                    gain: Quiz.minutesEarlier(target: person, currentWake: currentWake)
                ) {
                    selection = person.id
                }
            }
        } onContinue: { onContinue() }
    }
}

private struct PersonOptionCard: View {
    let person: Person
    let selected: Bool
    var gain: Int? = nil
    let action: () -> Void

    var body: some View {
        let accent = personAccent(for: person)
        Button(action: action) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(person.wakeTime)
                        .font(.system(size: 24, weight: .medium, design: .rounded).monospacedDigit())
                        .foregroundStyle(.white)
                    if let gain {
                        // How much earlier than they get up now.
                        Text("+\(Quiz.shortDuration(minutes: gain))")
                            .font(.system(.caption2, design: .rounded).weight(.semibold).monospacedDigit())
                            .foregroundStyle(Color.accentPeach)
                    }
                }
                .frame(width: 70, alignment: .leading)
                PersonAvatar(person: person, accent: accent, size: 34)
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

// MARK: - Gain

/// What the earlier hour adds up to, between the pick and the obstacle.
struct GainStep: View {
    let person: Person
    let minutes: Int
    let accent: AccentSignature
    let onContinue: () -> Void

    private var yearHours: Int { minutes * 365 / 60 }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 18) {
                PersonAvatar(person: person, accent: accent, size: 72)
                Eyebrow(text: "YOUR EXTRA TIME")
                Text("+\(Quiz.durationText(minutes: minutes))")
                    .font(.system(size: 72, weight: .light, design: .rounded).monospacedDigit())
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("gainValue")
                Text("every morning")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.7))
                Text("That's \(yearHours) hours a year, about \(yearHours / 40) work weeks of your own.")
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Styled.sentence([.plain("Waking at "), .time(Clock.spoken(person.wakeTime)), .plain(" like "), .name(person.name), .plain(".")], size: 16)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.55))
            }
            .padding(.horizontal, 32)
            Spacer()
            PrimaryButton(title: "Continue", accent: accent, action: onContinue)
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
        }
    }
}

// MARK: - Plan

struct PlanStep: View {
    let person: Person
    let answers: QuizAnswers
    let people: [Person]
    let accent: AccentSignature
    let onSwitch: (Person) -> Void
    let onContinue: () -> Void

    @State private var progress = 0
    @State private var ready = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var building: [String] {
        var lines = [
            "Reading your answers",
            "Matching \(person.name)'s hours",
            "Working out your bedtime",
        ]
        if let source = person.source { lines.append("Checking the source: \(source)") }
        return lines
    }

    private var gained: Int? { Quiz.minutesEarlier(target: person, currentWake: answers.currentWake) }

    private var suggestion: Person? {
        guard gained == nil, answers.currentWake != "varies" else { return nil }
        return Quiz.earlierSuggestion(currentWake: answers.currentWake, people: people, excluding: person.id)
    }

    /// Said before the hold, so the price never comes as a surprise.
    private var nextLine: String {
        if Store.shared.hasAccess { return "Next: your first alarm." }
        if let plan = Store.shared.plans.first(where: { $0.trialDays != nil }), let days = plan.trialDays {
            return "Next: \(days) days free, then \(plan.price)/\(plan.unit)."
        }
        return "Next: your free trial."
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

                VStack(spacing: 8) {
                    Text(nextLine)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.6))
                        .accessibilityIdentifier("planNextLine")
                    Text("Press and hold")
                        .font(.caption.weight(.semibold))
                        .tracking(1)
                        .foregroundStyle(accent.glow)
                    HoldButton(title: "Hold to commit to \(Clock.spoken(person.wakeTime))", accent: accent, action: onContinue)
                        .accessibilityIdentifier("planCommit")
                }
                .padding(.horizontal, 24)
                .padding(.top, 14)
                .padding(.bottom, 16)
                .background(
                    Color.nebulaVoid.opacity(0.55)
                        .ignoresSafeArea()
                )
                .overlay(alignment: .top) {
                    // Soft edge so the list fades into the footer instead of being cut.
                    LinearGradient(colors: [.clear, Color.nebulaVoid.opacity(0.55)], startPoint: .top, endPoint: .bottom)
                        .frame(height: 24)
                        .offset(y: -24)
                        .allowsHitTesting(false)
                }
                .transition(.opacity)
            } else {
                Spacer()
                buildingView
                Spacer()
            }
        }
        .task {
            let step: Duration = reduceMotion ? .milliseconds(250) : .milliseconds(600)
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
            ProgressRing(fraction: Double(progress) / Double(building.count), accent: accent, person: person)
                .frame(width: 120, height: 120)
            VStack(alignment: .leading, spacing: 14) {
                ForEach(Array(building.enumerated()), id: \.offset) { i, line in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: progress > i ? "checkmark.circle.fill" : "circle.dotted")
                            .foregroundStyle(progress > i ? accent.glow : .white.opacity(0.3))
                            .contentTransition(.symbolEffect(.replace))
                        Text(line)
                            .font(.callout)
                            .foregroundStyle(.white.opacity(progress > i ? 0.9 : 0.45))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(.horizontal, 32)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Building your plan")
    }

    private var result: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .center, spacing: 10) {
                PersonAvatar(person: person, accent: accent, size: 34)
                Text(person.role)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.55))
            }
            StepHeader(
                eyebrow: "YOUR PLAN",
                styledTitle: Styled.sentence([.plain("Wake at "), .time(Clock.spoken(person.wakeTime)), .plain(", like "), .name(person.name), .plain(".")], size: 32),
                subtitle: nil
            )

            VStack(spacing: 0) {
                PlanRow(symbol: "alarm", title: "Alarm, every day", value: Clock.spoken(person.wakeTime), accent: accent)
                Divider().overlay(Color.white.opacity(0.08))
                PlanRow(symbol: "moon.stars", title: "In bed by", value: Clock.bedtime(person.sleepTime).prefix(1).uppercased() + Clock.bedtime(person.sleepTime).dropFirst(), accent: accent)
                if let minutes = Quiz.sleepMinutes(for: person) {
                    Divider().overlay(Color.white.opacity(0.08))
                    PlanRow(symbol: "bed.double", title: "Sleep", value: Quiz.durationText(minutes: minutes), accent: accent)
                }
                if let gained {
                    Divider().overlay(Color.white.opacity(0.08))
                    PlanRow(symbol: "sunrise", title: "Gained each morning", value: "+\(Quiz.durationText(minutes: gained))", accent: accent)
                }
                if gained != nil, let goals = Quiz.goalsLine(answers.goals) {
                    Divider().overlay(Color.white.opacity(0.08))
                    PlanRow(symbol: "sparkles", title: "Your extra time", value: goals, accent: accent, valueIsTime: false)
                }
            }
            .padding(.horizontal, 16)
            .glassSurface(cornerRadius: 22)

            Label {
                Text(Quiz.obstacleAnswer(answers.obstacle))
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: "checkmark.seal.fill").foregroundStyle(accent.glow)
            }

            if let suggestion {
                Button { onSwitch(suggestion) } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "sunrise.fill").foregroundStyle(accent.glow)
                        Styled.sentence([.plain("Want more morning? "), .name(suggestion.name), .plain(" wakes at "), .time(Clock.spoken(suggestion.wakeTime)), .plain(".")], size: 16)
                            .font(.callout)
                            .foregroundStyle(.white.opacity(0.85))
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 4)
                        Image(systemName: "arrow.right").foregroundStyle(.white.opacity(0.5))
                    }
                    .padding(14)
                    .glassSurface(cornerRadius: 18)
                }
                .buttonStyle(PressStyle())
                .accessibilityIdentifier("planSuggestion")
            }

            VStack(alignment: .leading, spacing: 8) {
                Eyebrow(text: "THEIR FIRST HOUR", size: 10)
                Text(person.notes)
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
                if let source = person.source {
                    Text("Source: \(source)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.45))
                }
            }
        }
    }
}

private struct PlanRow: View {
    let symbol: String
    let title: String
    let value: String
    let accent: AccentSignature
    var valueIsTime = true

    var body: some View {
        HStack {
            Image(systemName: symbol)
                .foregroundStyle(accent.glow)
                .frame(width: 26)
            Text(title)
                .font(.callout)
                .foregroundStyle(.white.opacity(0.7))
            Spacer(minLength: 10)
            Text(value)
                .font(valueIsTime ? .system(.title3, design: .rounded).weight(.medium).monospacedDigit() : .callout.weight(.medium))
                .foregroundStyle(.white)
                .multilineTextAlignment(.trailing)
                .lineLimit(2)
        }
        .padding(.vertical, 13)
        .accessibilityElement(children: .combine)
    }
}

private struct ProgressRing: View {
    let fraction: Double
    let accent: AccentSignature
    var person: Person? = nil

    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.1), lineWidth: 5)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(accent.glow, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: accent.glow.opacity(0.6), radius: 6)
            if let person {
                PersonAvatar(person: person, accent: accent, size: 92)
            } else {
                Text("\(Int(fraction * 100))%")
                    .font(.system(.title3, design: .rounded).monospacedDigit())
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
            }
        }
        .animation(.easeOut(duration: 0.5), value: fraction)
    }
}

// MARK: - First alarm

/// After unlocking: the alarm permission, asked at the moment it means
/// something, then their person's alarm, every day from tomorrow.
struct FirstAlarmStep: View {
    let person: Person
    let accent: AccentSignature
    let onDone: () -> Void

    @State private var state: Phase = .ask
    @State private var remindTrial = true
    @State private var repeatsDaily = true
    @State private var nudge = false
    @State private var reminderOff = false
    private let hasTrial = Store.shared.activeTrialProductID != nil

    enum Phase: Equatable { case ask, working, set(String), denied, failed }

    private var trialPlan: PaywallPlan? { Store.shared.plans.first { $0.trialDays != nil } }

    private var trialEndDay: String? {
        guard hasTrial else { return nil }
        let days = trialPlan?.trialDays ?? 3
        return Date().addingTimeInterval(TimeInterval(days) * 86_400).formatted(.dateTime.weekday(.wide))
    }

    /// "Free until Thursday. We remind you Tuesday."
    private var trialLine: String? {
        guard hasTrial else { return nil }
        let days = trialPlan?.trialDays ?? 3
        let now = Date()
        let end = now.addingTimeInterval(TimeInterval(days) * 86_400).formatted(.dateTime.weekday(.wide))
        guard remindTrial, let remind = TrialReminder.fireDate(trialDays: days, from: now) else {
            return "Free until \(end)."
        }
        return "Free until \(end). We remind you \(remind.formatted(.dateTime.weekday(.wide)))."
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            OrbitRing(time: person.wakeTime, caption: "TOMORROW", accent: accent)
                .frame(width: 190, height: 190)
                .accessibilityHidden(true)
            Spacer(minLength: 18)

            VStack(spacing: 12) {
                Eyebrow(text: headerEyebrow)
                title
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
                if let trialLine, state == .ask || state == .working {
                    Text(trialLine)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(accent.glow)
                        .multilineTextAlignment(.center)
                        .accessibilityIdentifier("firstAlarmTrialLine")
                }
            }
            .padding(.horizontal, 28)

            if state == .ask || state == .working {
                VStack(spacing: 0) {
                    SettingToggle(title: "Repeat every day", isOn: $repeatsDaily, accent: accent, id: "firstAlarmRepeat")
                    if hasTrial {
                        Divider().overlay(Color.white.opacity(0.08))
                        SettingToggle(title: "Remind me before my trial ends", isOn: $remindTrial, accent: accent, id: "firstAlarmReminder")
                    }
                }
                .padding(.horizontal, 18)
                .glassSurface(cornerRadius: 18)
                .padding(.horizontal, 24)
                .padding(.top, 20)
            } else if case .set = state, let time = BedtimeNudge.nudgeText(for: person) {
                if reminderOff, let end = trialEndDay {
                    Text("Reminders are off. Cancel in Settings before \(end) to pay nothing.")
                        .font(.footnote)
                        .foregroundStyle(accent.glow)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.top, 14)
                        .accessibilityIdentifier("reminderOffLine")
                }
                SettingToggle(title: "Bedtime nudge at \(time)", isOn: $nudge, accent: accent, id: "firstAlarmNudge")
                    .padding(.horizontal, 18)
                    .glassSurface(cornerRadius: 18)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .onChange(of: nudge) { _, on in
                        Task {
                            if on { nudge = await BedtimeNudge.schedule(for: person) } else { BedtimeNudge.cancel() }
                            Analytics.track(.bedtimeNudge, ["on": nudge])
                        }
                    }
            }

            Spacer(minLength: 24)

            switch state {
            case .ask, .working:
                PrimaryButton(title: "Set my \(Clock.spoken(person.wakeTime)) alarm", accent: accent, enabled: state == .ask) {
                    Task { await setAlarm() }
                }
                .accessibilityIdentifier("firstAlarmSet")
                .padding(.horizontal, 24)
                Button("Set it later") {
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
        switch state {
        case .set: return "ALARM ON"
        case .ask, .working: return hasTrial ? "TRIAL STARTED" : "PRO UNLOCKED"
        default: return "ALMOST THERE"
        }
    }

    private var title: Text {
        switch state {
        case .ask, .working: Styled.sentence([.plain("Wake like "), .name(person.name), .plain(" tomorrow.")], size: 30)
        case .set(let time):
            Styled.sentence([.plain("Alarm set for "), .time(Clock.spoken(time)), .plain(repeatsDaily ? ", every day." : ".")], size: 30)
        case .denied: Text("Alarms are off for now.")
        case .failed: Text("That didn't work.")
        }
    }

    private var subtitle: String {
        switch state {
        case .ask, .working: "iOS asks once to allow alarms. Like Clock, they ring through silent mode and Focus."
        case .set: "In bed by \(Clock.bedtime(person.sleepTime)) to make it easy. Change it any time from their page."
        case .denied: "Turn on alarms in Settings when you are ready. You can set it from their page."
        case .failed: "You can set it from their page in the list."
        }
    }

    private func setAlarm() async {
        state = .working
        UserDefaults.standard.set(repeatsDaily, forKey: DefaultsKey.repeatsDaily)
        let auth = await AlarmService.shared.requestAuthorization()
        Analytics.track(.alarmPermission, ["result": "\(auth)", "where": "onboarding"])
        guard auth == .authorized else {
            state = auth == .denied ? .denied : .failed
            await scheduleReminderIfWanted()
            return
        }
        do {
            let wake = person.resolvedWake()
            let daily = repeatsDaily
            try await AlarmService.shared.scheduleWakeAlarm(for: person, at: wake, repeatsDaily: daily)
            AlarmLedger.recordScheduled(person: person, wake: wake, repeats: daily)
            Analytics.track(.alarmSet, ["person": person.id, "repeats": daily, "where": "onboarding"])
            state = .set(wake.display)
        } catch {
            state = .failed
        }
        await scheduleReminderIfWanted()
        // The paywall sold "their bedtime": the nudge starts on (it turns
        // itself off if notifications aren't allowed).
        if case .set = state { nudge = true }
    }

    private func scheduleReminderIfWanted() async {
        guard hasTrial, remindTrial else { return }
        reminderOff = !(await TrialReminder.schedule(
            trialDays: trialPlan?.trialDays ?? 3,
            price: trialPlan.map { "\($0.price)/\($0.unit)" }
        ))
    }
}

private struct SettingToggle: View {
    let title: String
    @Binding var isOn: Bool
    let accent: AccentSignature
    let id: String

    var body: some View {
        Toggle(isOn: $isOn) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
        }
        .tint(accent.primary)
        .accessibilityIdentifier(id)
        .padding(.vertical, 11)
    }
}
