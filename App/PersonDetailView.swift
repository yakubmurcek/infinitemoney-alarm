import Combine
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
    @State private var statusDismissTask: Task<Void, Never>?
    @State private var refreshTask: Task<Void, Never>?
    /// Bumped whenever the user's own action takes over `alarmState`. A
    /// lookup started before the bump is stale and must not land: it could
    /// have read the alarms before a schedule or remove that has since
    /// finished, and would put back what the user just changed.
    @State private var alarmStateEpoch = 0
    /// What the switch shows: the scheduled alarm's own recurrence when there
    /// is one, otherwise the last choice (`prefersDaily`).
    @State private var repeatsDaily = false
    @AppStorage(DefaultsKey.repeatsDaily) private var prefersDaily = false
    @Environment(\.scenePhase) private var scenePhase

    /// Re-reads the alarm state while this screen is open. Without it the
    /// Remove row stays on screen after the alarm has already fired and been
    /// consumed by the system — offering to cancel something that no longer
    /// exists, which is exactly the moment a user is judging whether the app
    /// is telling the truth about their alarms.
    private let stateClock = Timer.publish(every: 5, on: .main, in: .common).autoconnect()

    /// One instant for the whole screen. Every label resolved its own `Date()`
    /// independently, so a `dynamicOffsetMinutes` profile could render the hero
    /// at 19:13 and the CTA at 19:14 in the same pass. Resolve once, pass down.
    @State private var now = Date()

    private var wake: ResolvedWake { person.resolvedWake(now: now) }

    private var accent: AccentSignature { personAccent(for: person, now: now) }

    private var scheduledAlarm: AlarmSnapshot? {
        if case .set(let alarm) = alarmState { return alarm }
        return nil
    }

    /// The switch's setter runs only on a user flip, never when the view syncs
    /// `repeatsDaily` from the real alarm, so syncing can't trigger a reschedule.
    /// Flipping it while an alarm is set applies to that alarm right away: the
    /// panel describes the alarm, so it must not show a choice the alarm
    /// doesn't have.
    private var repeatBinding: Binding<Bool> {
        Binding(
            get: { repeatsDaily },
            set: { newValue in
                repeatsDaily = newValue
                switch alarmState {
                case .set:
                    // Saved only once the alarm really changed; see `schedule()`.
                    scheduleTask?.cancel()
                    scheduleTask = Task { await schedule(savingChoice: true) }
                case .notSet:
                    prefersDaily = newValue
                case .unknown:
                    // The first lookup failed, so there may well be an alarm
                    // this flip has to change. Look again before deciding.
                    scheduleTask?.cancel()
                    scheduleTask = Task {
                        let state = await AlarmService.shared.alarmState(for: person)
                        guard !Task.isCancelled else { return }
                        if state != .unknown { alarmState = state }
                        if state.isSet {
                            await schedule(savingChoice: true)
                        } else {
                            prefersDaily = newValue
                        }
                    }
                }
            }
        )
    }

    var body: some View {
        ZStack {
            DetailNebulaBackground(accent: accent)

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 36) {
                        Hero(person: person, wake: wake, accent: accent, ringTrim: ringTrim)
                            .padding(.top, 12)

                        StatsRow(person: person, wake: wake, accent: accent)

                        if !person.notes.isEmpty {
                            QuoteBlock(text: person.notes, accent: accent)
                        }

                        if let source = person.source {
                            SourceLine(text: source)
                                .padding(.top, 8)
                        }
                    }
                    .padding(.horizontal, 28)
                    // Room for the source line to clear the fade below.
                    .padding(.bottom, 32)
                    .opacity(contentOpacity)
                }
                .scrollIndicators(.hidden)
                // The content fades out above the bar rather than sliding under
                // it: under the translucent bar, the source line and the
                // disclaimer showed through the CTA and overlapped. Stacking the
                // bar below the scroll view still tracks its real height as rows
                // come and go and as Dynamic Type grows it.
                .mask {
                    VStack(spacing: 0) {
                        Rectangle()
                        LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                            .frame(height: 28)
                    }
                }

                bottomBar
                    // Arrives with the content; it used to pop in at full
                    // strength while everything above was still fading in.
                    .opacity(contentOpacity)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .onAppear {
            repeatsDaily = prefersDaily
            withAnimation(.easeOut(duration: 0.6)) { contentOpacity = 1 }
            withAnimation(.easeOut(duration: 1.5).delay(0.15)) { ringTrim = 1 }
        }
        .task {
            let epoch = alarmStateEpoch
            let state = await AlarmService.shared.alarmState(for: person)
            guard epoch == alarmStateEpoch, !isScheduling, !isRemoving else { return }
            alarmState = state
            if let scheduledAlarm { repeatsDaily = scheduledAlarm.repeats }
        }
        .onReceive(stateClock) { _ in
            now = Date()
            refreshAlarmState()
        }
        .onChange(of: scenePhase) { _, phase in
            // Coming back from the firing alarm's own UI lands here.
            if phase == .active {
                now = Date()
                refreshAlarmState()
                clearPermissionPromptIfGranted()
            }
        }
        .onDisappear {
            scheduleTask?.cancel()
            scheduleTask = nil
            removeTask?.cancel()
            removeTask = nil
            refreshTask?.cancel()
            refreshTask = nil
            statusDismissTask?.cancel()
            statusDismissTask = nil
        }
    }

    private var bottomBar: some View {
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

            AlarmPanel(
                alarm: scheduledAlarm,
                now: now,
                repeatsDaily: repeatBinding,
                isBusy: isScheduling || isRemoving,
                isRemoving: isRemoving,
                accent: accent,
                onRemove: { removeTask = Task { await removeAlarm() } }
            )

            AlarmCTA(
                time: wake.display,
                isScheduling: isScheduling,
                accent: accent,
                action: {
                    scheduleTask?.cancel()
                    scheduleTask = Task { await schedule() }
                }
            )
            .disabled(isRemoving)

            // Real people only; the diagnostic entry is generated. App Review
            // guideline 5.2 wants no implied endorsement. It sits in the fixed
            // bar, not the scroll: at the end of the scroll the CTA covered
            // its first line and left "endorsed by <name>." showing alone.
            if person.dynamicOffsetMinutes == nil {
                AffiliationLine(name: person.name)
            }
        }
        .padding(.horizontal, 28)
        .padding(.top, 24)
        .padding(.bottom, 18)
        .background(
            // The gradient fills the whole background region, safe area
            // included. Pinning a fixed-height gradient to the bottom of
            // the bar left the home-indicator strip unpainted, so the
            // nebula showed through as a lighter band under the CTA — and
            // the band grew when the Alarm set row appeared.
            LinearGradient(
                colors: [.clear, Color.black.opacity(0.35), Color.black.opacity(0.55)],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
            .ignoresSafeArea(edges: .bottom)
        )
        .sensoryFeedback(.success, trigger: scheduleSuccessCount)
    }

    /// Polls the real alarm state. Skipped while a schedule or remove is in
    /// flight so a poll cannot overwrite the result of the user's own action,
    /// and `.unknown` is discarded rather than shown — a failed lookup is not
    /// evidence the alarm is gone.
    private func refreshAlarmState() {
        guard !isScheduling, !isRemoving, refreshTask == nil else { return }
        let epoch = alarmStateEpoch
        refreshTask = Task {
            let state = await AlarmService.shared.alarmState(for: person)
            defer { refreshTask = nil }
            guard !Task.isCancelled, epoch == alarmStateEpoch, !isScheduling, !isRemoving else { return }
            guard state != .unknown, state != alarmState else { return }
            withAnimation(.spring(response: 0.50, dampingFraction: 0.85)) {
                alarmState = state
                if let scheduledAlarm { repeatsDaily = scheduledAlarm.repeats }
                if state == .notSet {
                    statusDismissTask?.cancel()
                    status = nil
                }
            }
        }
    }

    /// The pill is a confirmation, not a permanent label. It used to stay on
    /// screen for the life of the view: after the alarm fired and was stopped
    /// nothing ever cleared it, so the screen kept announcing "Alarm set for
    /// 22:10" long after 22:10 had passed — and it floats over the scroll
    /// content, so a stale pill also swallows whatever is under it.
    /// Errors stay until the next action, because they ask the user to do
    /// something.
    private func showStatus(_ text: String, sticky: Bool = false) {
        status = text
        // The pill is the only confirmation besides a haptic, and VoiceOver
        // does not read text that merely appears.
        AccessibilityNotification.Announcement(text).post()
        statusDismissTask?.cancel()
        statusDismissTask = nil
        guard !sticky else { return }
        statusDismissTask = Task {
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.30)) { status = nil }
        }
    }

    /// Coming back from Settings with alarms now allowed: the sticky "turn
    /// them on in Settings" error and the link under it no longer apply, yet
    /// they stayed until the next tap.
    private func clearPermissionPromptIfGranted() {
        guard needsSettingsLink else { return }
        Task {
            guard await AlarmService.shared.currentAuthorization() == .authorized else { return }
            withAnimation(.spring(response: 0.50, dampingFraction: 0.85)) {
                needsSettingsLink = false
                if status == AlarmServiceError.notAuthorized.errorDescription { status = nil }
            }
        }
    }

    private func removeAlarm() async {
        isRemoving = true
        alarmStateEpoch += 1
        defer { isRemoving = false }
        let state = await AlarmService.shared.removeAlarm(for: person)
        guard !Task.isCancelled else { return }
        withAnimation(.spring(response: 0.50, dampingFraction: 0.85)) {
            switch state {
            case .notSet:
                alarmState = .notSet
                showStatus("Alarm removed")
            case .set:
                // Cancel failed; the alarm is still scheduled.
                alarmState = state
                showStatus("Couldn't remove the alarm. Try again.", sticky: true)
            case .unknown:
                // Couldn't confirm removal — keep claiming the alarm exists
                // rather than silently hiding it. An alarm app over-reports.
                // `alarmState` is left as it was: Remove is only offered while
                // it is `.set`.
                showStatus("Couldn't confirm the alarm state. Try again.", sticky: true)
            }
        }
    }

    /// `savingChoice` is set only when the switch asked for this: the wake
    /// button reuses whatever the switch shows, which for a person with an
    /// alarm mirrors that alarm rather than the user's saved choice.
    private func schedule(savingChoice: Bool = false) async {
        isScheduling = true
        alarmStateEpoch += 1
        defer { isScheduling = false }
        // Re-stamp `now` first so the alarm, the button and the status line
        // cannot name three different minutes.
        now = Date()
        let resolved = person.resolvedWake(now: now)
        let daily = repeatsDaily
        do {
            try await AlarmService.shared.scheduleWakeAlarm(for: person, at: resolved, repeatsDaily: daily)
            // Before the cancellation check: the alarm changed even if the
            // user has already left the screen.
            if savingChoice { prefersDaily = daily }
            guard !Task.isCancelled else { return }
            withAnimation(.spring(response: 0.50, dampingFraction: 0.85)) {
                showStatus(daily
                    ? "Alarm set for \(resolved.display), every day"
                    : "Alarm set for \(resolved.display)")
                needsSettingsLink = false
                alarmState = .set(AlarmSnapshot(
                    id: AlarmService.alarmID(for: person),
                    hour: resolved.hour,
                    minute: resolved.minute,
                    repeats: daily
                ))
            }
            scheduleSuccessCount += 1
        } catch is CancellationError {
            return
        } catch {
            guard !Task.isCancelled else { return }
            let isAuthError = (error as? AlarmServiceError) == .notAuthorized
            withAnimation(.spring(response: 0.50, dampingFraction: 0.85)) {
                if isAuthError {
                    showStatus(error.localizedDescription, sticky: true)
                    needsSettingsLink = true
                } else {
                    showStatus("Couldn't set the alarm. Try again.", sticky: true)
                    needsSettingsLink = false
                }
            }
            // The replace flow may have removed the previous alarm before
            // failing — re-query so the row never claims more than is true.
            let state = await AlarmService.shared.alarmState(for: person)
            guard !Task.isCancelled else { return }
            withAnimation {
                // A failed lookup is not evidence the alarm is gone. Wiping
                // the state here hid the Remove row for an alarm that may
                // still ring; the poll corrects it once a lookup succeeds.
                if state != .unknown { alarmState = state }
                // A failed flip of the switch may leave the old alarm in place;
                // the switch must show what that alarm actually does.
                if let scheduledAlarm {
                    repeatsDaily = scheduledAlarm.repeats
                } else if savingChoice {
                    repeatsDaily = prefersDaily
                }
            }
        }
    }
}

// MARK: - Hero

private struct Hero: View {
    let person: Person
    let wake: ResolvedWake
    let accent: AccentSignature
    let ringTrim: CGFloat

    var body: some View {
        VStack(spacing: 18) {
            // Only a real portrait earns a spot here; the moon fallback would
            // repeat what the clock face below already says.
            if person.avatarImage != nil {
                PersonAvatar(person: person, accent: accent, size: 92)
                    .shadow(color: accent.glow.opacity(0.45), radius: 18)
            }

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

                SleepClockFace(person: person, wake: wake, accent: accent, trim: ringTrim)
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
    let wake: ResolvedWake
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
                    Text(wake.display)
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
        Double(wake.hour * 60 + wake.minute) / 1440.0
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
    let wake: ResolvedWake
    let accent: AccentSignature

    var body: some View {
        HStack(spacing: 0) {
            StatColumn(label: "Sleep", value: sleepDisplay)
            VerticalHairline()
            StatColumn(label: "Wake", value: wake.display)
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

    /// Same placeholder as the window: a missing sleep time printed its raw
    /// "--:--" next to a window of "--".
    private var sleepDisplay: String {
        Person.components(from: person.sleepTime) == nil ? "--" : person.sleepTime
    }

    private var sleepWindow: String {
        // No sleep time means no window. Falling back to 22:00 here printed a
        // confident duration for a profile that never stated one.
        guard let s = Person.components(from: person.sleepTime) else { return "--" }
        var minutes = (wake.hour * 60 + wake.minute) - (s.hour * 60 + s.minute)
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

private struct AffiliationLine: View {
    let name: String
    var body: some View {
        Text("Times are estimates from public interviews. Not affiliated with or endorsed by \(name).")
            .font(.system(.caption2, design: .rounded))
            .foregroundStyle(.white.opacity(0.5))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }
}

// MARK: - CTA

/// One glass panel above the CTA: the scheduled alarm (when there is one) and
/// the "Repeat every day" switch. Internal, not private, for snapshot tests.
struct AlarmPanel: View {
    let alarm: AlarmSnapshot?
    let now: Date
    @Binding var repeatsDaily: Bool
    let isBusy: Bool
    let isRemoving: Bool
    let accent: AccentSignature
    let onRemove: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            if let alarm {
                HStack(spacing: 8) {
                    Image(systemName: "bell.badge.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(accent.primary)
                        // Same slot as the repeat icon below, so both labels
                        // start on one line; the glyphs differ in width.
                        .frame(width: 16)
                        .accessibilityHidden(true)

                    Text(alarm.countdownText(now: now) ?? "Alarm set")
                        .font(.system(.footnote, design: .rounded).weight(.medium))
                        .monospacedDigit()
                        .foregroundStyle(.white.opacity(0.85))
                        .contentTransition(.numericText())

                    Spacer(minLength: 8)

                    Button(action: onRemove) {
                        Text(isRemoving ? "Removing…" : "Remove")
                            .font(.system(.footnote, design: .rounded).weight(.medium))
                            .foregroundStyle(.white.opacity(0.55))
                    }
                    .buttonStyle(PressStyle(scale: 0.96))
                    .disabled(isBusy)
                    .accessibilityLabel("Remove alarm")
                    .accessibilityHint("Cancels this person's scheduled wake-up")
                }
                .padding(.vertical, 11)
                .transition(.opacity)

                Rectangle()
                    .fill(Color.white.opacity(0.08))
                    .frame(height: 0.5)
            }

            Toggle(isOn: $repeatsDaily) {
                HStack(spacing: 8) {
                    Image(systemName: "repeat")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.55))
                        .frame(width: 16)
                        .accessibilityHidden(true)
                    Text("Repeat every day")
                        .font(.system(.footnote, design: .rounded).weight(.medium))
                        .foregroundStyle(.white.opacity(0.75))
                }
            }
            .tint(accent.primary)
            .disabled(isBusy)
            .padding(.vertical, 7)
            .accessibilityHint(alarm == nil
                ? "Makes the next alarm you set ring every morning"
                : "Changes this alarm right away")
        }
        .padding(.horizontal, 18)
        .glassSurface(cornerRadius: 18, materialOpacity: 0.5, borderOpacity: 0.12)
        // Solid like the CTA's coal fill. The panel is always on screen
        // and the scroll content passes under it, so plain glass let the
        // quote text read through the switch.
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.nebulaCoal)
        )
        .animation(.spring(response: 0.50, dampingFraction: 0.85), value: alarm)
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
        // Blocks taps rather than disabling: disabled buttons now dim, and a
        // dim on every quick schedule would read as a blink. The spinner
        // already says it's busy. Removing still disables (and dims) it.
        .allowsHitTesting(!isScheduling)
        .buttonStyle(PressStyle(scale: 0.97, damping: 0.70))
    }
}

private struct StatusPill: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(.footnote, design: .rounded).weight(.medium))
            .foregroundStyle(.white.opacity(0.9))
            // The permission error wraps to two lines; left-aligned lines
            // looked lopsided inside a centered capsule.
            .multilineTextAlignment(.center)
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
