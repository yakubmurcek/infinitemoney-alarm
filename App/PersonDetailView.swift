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
    @State private var showPaywall = false
    /// Set when the paywall unlocked from this screen's button: the alarm
    /// the person asked for is set as soon as the sheet is gone.
    @State private var scheduleAfterUnlock = false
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
                    VStack(spacing: 24) {
                        Hero(person: person, wake: wake, accent: accent, ringTrim: ringTrim)
                            .padding(.top, 4)

                        // The routine sits right under the dial, above the
                        // fold: it is the story the screen is selling, and
                        // below the old stats card it never showed at all.
                        VStack(alignment: .leading, spacing: 12) {
                            if !person.notes.isEmpty {
                                MorningNotes(text: person.notes, accent: accent)
                            }
                            if let source = person.source {
                                SourceLine(text: source)
                            }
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
                    // Its own height first. At accessibility sizes the bar
                    // was squeezed and its labels truncated mid-word; the
                    // scroll view above can shrink instead.
                    .fixedSize(horizontal: false, vertical: true)
                    // Arrives with the content; it used to pop in at full
                    // strength while everything above was still fading in.
                    .opacity(contentOpacity)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .sheet(isPresented: $showPaywall, onDismiss: {
            guard scheduleAfterUnlock else { return }
            scheduleAfterUnlock = false
            isScheduling = true
            scheduleTask?.cancel()
            scheduleTask = Task { await schedule() }
        }) {
            PaywallView(
                context: .feature(person: person),
                onUnlocked: {
                    scheduleAfterUnlock = true
                    showPaywall = false
                },
                onClose: { showPaywall = false }
            )
            .interactiveDismissDisabled(false)
        }
        .onChange(of: showPaywall) { _, isUp in ChallengeRouter.shared.paywallIsUp = isUp }
        .onChange(of: ChallengeRouter.shared.wantsChallenge) { _, wanted in
            if wanted { showPaywall = false }
        }
        .onAppear {
            Analytics.track(.personViewed, ["person": person.id])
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
                            .font(.caption)
                        Text("Open Settings")
                            .font(.footnote.weight(.semibold))
                    }
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(Capsule(style: .continuous).fill(Color.nebulaCoal.opacity(0.8)))
                    .glassSurface(cornerRadius: 20, materialOpacity: 0.65, borderOpacity: 0.16)
                }
                .accessibilityHint("Opens iOS Settings to allow alarms")
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            AlarmPanel(
                alarm: scheduledAlarm,
                showsRepeat: Store.shared.hasAccess || scheduledAlarm != nil,
                now: now,
                repeatsDaily: repeatBinding,
                isBusy: isScheduling || isRemoving,
                isRemoving: isRemoving,
                accent: accent,
                onRemove: { removeTask = Task { await removeAlarm() } }
            )

            // Once the alarm rings at this time the panel above is the control;
            // a second big button for the same alarm crowded the note away.
            if !(scheduledAlarm?.rings(at: wake) == true) || isScheduling {
                AlarmCTA(
                    time: wake.display,
                    isScheduling: isScheduling,
                    // "Alarm on for 04:15" only when the alarm really rings at
                    // the time on the button. An alarm at another time (a
                    // dynamic entry a minute later, or a wake time corrected in
                    // an update) leaves the button lit, so a tap moves it.
                    isSet: scheduledAlarm?.rings(at: wake) == true,
                    isLocked: !Store.shared.hasAccess,
                    accent: accent,
                    action: {
                        // `allowsHitTesting` on the button stops touches only. A
                        // VoiceOver or Switch Control activation still lands, and a
                        // second schedule cancelled the first, whose cleanup then
                        // ended "Setting alarm…" while the second still ran.
                        guard !isScheduling else { return }
                        guard Store.shared.hasAccess else {
                            showPaywall = true
                            return
                        }
                        // Claimed now, not when the task starts, so two
                        // activations in one run-loop turn can't both pass.
                        isScheduling = true
                        scheduleTask?.cancel()
                        scheduleTask = Task { await schedule() }
                    }
                )
                .disabled(isRemoving)
            }

            if !Store.shared.hasAccess, let plan = Store.shared.plans.first(where: { $0.trialDays != nil }), let days = plan.trialDays {
                Text("\(days) days free, then \(plan.price)/\(plan.unit)")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.65))
                    .padding(.top, -4)
            }

            // Real people only; the diagnostic entry is generated. App Review
            // guideline 5.2 wants no implied endorsement. It sits in the fixed
            // bar, not the scroll: at the end of the scroll the CTA covered
            // its first line and left "endorsed by <name>." showing alone.
            if person.dynamicOffsetMinutes == nil {
                AffiliationLine(name: person.name, hasPortrait: person.avatarImage != nil)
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
                colors: [.clear, Color.nebulaCoal.opacity(0.30), Color.nebulaCoal.opacity(0.50)],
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
                    // The alarm rang and is gone: the switch is about the
                    // next alarm again, so it shows the saved choice.
                    repeatsDaily = prefersDaily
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
                AlarmLedger.recordRemoved(personID: person.id)
                Analytics.track(.alarmRemoved, ["person": person.id])
                alarmState = .notSet
                // Back to the saved choice. It kept the removed alarm's
                // recurrence, so the next tap could set a daily alarm after
                // the user had last chosen "once" (or the other way round).
                repeatsDaily = prefersDaily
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
        // A flip of the switch changes how often the alarm rings, not when:
        // it keeps the alarm's own time. Re-resolving moved a dynamic entry's
        // alarm to a new minute, and would move any alarm whose person's
        // time has since changed.
        let resolved = (savingChoice ? scheduledAlarm?.wake : nil) ?? person.resolvedWake(now: now)
        let daily = repeatsDaily
        do {
            try await AlarmService.shared.scheduleWakeAlarm(for: person, at: resolved, repeatsDaily: daily)
            // Before the cancellation check: the alarm changed even if the
            // user has already left the screen.
            if savingChoice { prefersDaily = daily }
            AlarmLedger.recordScheduled(person: person, wake: resolved, repeats: daily)
            Analytics.track(.alarmSet, ["person": person.id, "repeats": daily, "where": "detail"])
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
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 8) {
            // Only a real portrait earns a spot here; the monogram would
            // repeat the name right under it.
            if person.avatarImage != nil {
                PersonAvatar(person: person, accent: accent, size: 58)
                    .shadow(color: accent.glow.opacity(0.45), radius: 18)
                    .padding(.bottom, 6)
            }

            Eyebrow(text: person.role.uppercased(), size: 11, tracking: 2.6, opacity: 0.6)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            Text(person.name)
                .scaledFont(34, relativeTo: .largeTitle, design: .serif)
                .italic()
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)

            SleepClockFace(
                person: person,
                wake: wake,
                accent: accent,
                trim: ringTrim,
                showsSummary: !typeSize.isAccessibilitySize
            )
            .frame(width: 204, height: 204)
            .padding(.top, 4)
            .visualEffect { content, geo in
                let minY = geo.frame(in: .scrollView).minY
                let scrolled = max(0, -minY)
                return content
                    .opacity(1 - min(scrolled / 220, 0.85))
                    .scaleEffect(1 - min(scrolled / 900, 0.06))
                    .blur(radius: min(scrolled / 40, 6))
            }

            // At accessibility sizes the line no longer fits inside the
            // dial, so it moves under it.
            if typeSize.isAccessibilitySize, let summary = person.nightSummary(wake: wake) {
                Text(summary)
                    .font(.footnote)
                    .monospacedDigit()
                    .foregroundStyle(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.top, 6)
            }

            if person.dynamicOffsetMinutes != nil {
                Eyebrow(text: "DYNAMIC TEST", size: 10, tracking: 2.0, opacity: 0.7)
                    .padding(.top, 4)
            }
        }
    }
}

extension Person {
    /// "Bed 22:00 · 6h 15m sleep", or nil when no bedtime was reported.
    /// Falling back to 22:00 here would print a confident duration for a
    /// profile that never stated one.
    func nightSummary(wake: ResolvedWake) -> String? {
        guard let s = Person.components(from: sleepTime) else { return nil }
        var minutes = (wake.hour * 60 + wake.minute) - (s.hour * 60 + s.minute)
        if minutes <= 0 { minutes += 24 * 60 }
        let h = minutes / 60
        let m = minutes % 60
        let window = m == 0 ? "\(h)h" : "\(h)h \(m)m"
        return "Bed \(Clock.spoken(sleepTime)) · \(window) sleep"
    }
}

// MARK: - Sleep clock face

/// A 24-hour dial, midnight at the top. The lit arc runs from bedtime (the
/// moon) to the wake time (the star).
private struct SleepClockFace: View {
    let person: Person
    let wake: ResolvedWake
    let accent: AccentSignature
    let trim: CGFloat
    let showsSummary: Bool

    private let lineWidth: CGFloat = 6

    var body: some View {
        GeometryReader { geo in
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let ring = min(geo.size.width, geo.size.height) / 2 - lineWidth

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accent.primary.opacity(0.12), accent.primary.opacity(0.02), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: ring
                        )
                    )

                Circle()
                    .stroke(Color.white.opacity(0.06), lineWidth: lineWidth)
                    .padding(lineWidth)

                ForEach(0..<24, id: \.self) { h in
                    Rectangle()
                        .fill(Color.white.opacity(h % 6 == 0 ? 0.45 : 0.14))
                        .frame(width: h % 6 == 0 ? 1.5 : 1, height: h % 6 == 0 ? 8 : 4)
                        .offset(y: -(ring - 16))
                        .rotationEffect(.degrees(Double(h) / 24 * 360))
                }

                ForEach([0, 6, 12, 18], id: \.self) { h in
                    let a = Double(h) / 24 * 2 * .pi - .pi / 2
                    Text(String(format: "%02d", h))
                        .font(.system(size: 9, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(.white.opacity(0.35))
                        .position(x: center.x + cos(a) * (ring - 30), y: center.y + sin(a) * (ring - 30))
                }
                .accessibilityHidden(true)

                // No reported bedtime, no night: the arc and the moon would
                // be drawn from the 22:00 parse fallback and read as a real
                // measurement. Only the wake star is shown then.
                if let sleepFrac {
                    // The arc's own glow, under the crisp stroke.
                    SleepArc(sleepFrac: sleepFrac, wakeFrac: wakeFrac, trim: trim)
                        .stroke(accent.primary.opacity(0.45), style: StrokeStyle(lineWidth: lineWidth + 6, lineCap: .round))
                        .blur(radius: 8)
                        .padding(lineWidth)

                    SleepArc(sleepFrac: sleepFrac, wakeFrac: wakeFrac, trim: trim)
                        .stroke(
                            AngularGradient(
                                gradient: Gradient(stops: [
                                    .init(color: accent.secondary.opacity(0.35), location: 0.0),
                                    .init(color: accent.primary.opacity(0.75), location: 0.55),
                                    .init(color: accent.primary.mix(with: .white, by: 0.35), location: 1.0)
                                ]),
                                center: .center,
                                startAngle: .degrees(sleepFrac * 360 - 90),
                                endAngle: .degrees(sleepFrac * 360 - 90 + arcLengthDegrees(from: sleepFrac))
                            ),
                            style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                        )
                        .padding(lineWidth)
                }

                if trim > 0.05 {
                    if let sleepFrac {
                        let sleepAngle = sleepFrac * 2 * .pi - .pi / 2
                        ZStack {
                            Circle()
                                .fill(Color.nebulaVoid)
                                .frame(width: 20, height: 20)
                            Circle()
                                .strokeBorder(accent.primary.opacity(0.5), lineWidth: 0.75)
                                .frame(width: 20, height: 20)
                            Image(systemName: "moon.fill")
                                .font(.system(size: 9))
                                .foregroundStyle(accent.primary.mix(with: .white, by: 0.3))
                        }
                        .position(x: center.x + cos(sleepAngle) * ring, y: center.y + sin(sleepAngle) * ring)
                        .opacity(Double(trim))
                        .accessibilityHidden(true)
                    }

                    let wakeAngle = wakeFrac * 2 * .pi - .pi / 2
                    PulsingStar(accent: accent)
                        .position(x: center.x + cos(wakeAngle) * ring, y: center.y + sin(wakeAngle) * ring)
                        .opacity(Double(trim))
                }

                VStack(spacing: 4) {
                    Eyebrow(text: "WAKES AT", size: 10, tracking: 3.0, opacity: 0.6)
                    Text(wake.display)
                        .scaledFont(62, relativeTo: .largeTitle, weight: .ultraLight, design: .rounded)
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .shadow(color: accent.glow.opacity(0.7), radius: 18)
                    if showsSummary, let summary = person.nightSummary(wake: wake) {
                        Text(summary)
                            .font(.footnote)
                            .monospacedDigit()
                            .foregroundStyle(.white.opacity(0.65))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                .frame(maxWidth: ring * 1.25)
            }
        }
    }

    /// `nil` when the profile reports no bedtime.
    private var sleepFrac: Double? {
        Person.components(from: person.sleepTime).map { Double($0.hour * 60 + $0.minute) / 1440.0 }
    }

    private var wakeFrac: Double {
        Double(wake.hour * 60 + wake.minute) / 1440.0
    }

    private func arcLengthDegrees(from sleepFrac: Double) -> Double {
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

// MARK: - Morning notes

/// The routine as an editorial paragraph. Not set in quotation marks: these
/// are descriptions from interviews, not the person's own words.
private struct MorningNotes: View {
    let text: String
    let accent: AccentSignature

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Capsule()
                    .fill(accent.primary)
                    .frame(width: 14, height: 1.5)
                Eyebrow(text: "THEIR MORNING", size: 10, tracking: 2.6, opacity: 0.6)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            Text(text)
                .font(.body)
                .foregroundStyle(.white.opacity(0.92))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Source

private struct SourceLine: View {
    let text: String
    var body: some View {
        Text("Source: \(text)")
            .font(.caption)
            // Deliberately dim attribution line, still above 4.5:1 on the
            // dark sky.
            .foregroundStyle(.white.opacity(0.5))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct AffiliationLine: View {
    let name: String
    var hasPortrait = false
    var body: some View {
        Text(hasPortrait
             ? "Cartoon portrait. Times are estimates from public interviews. Not affiliated with or endorsed by \(name)."
             : "Times are estimates from public interviews. Not affiliated with or endorsed by \(name).")
            .font(.caption2)
            .foregroundStyle(.white.opacity(0.55))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }
}

// MARK: - CTA

/// One panel above the CTA: the scheduled alarm (when there is one) and the
/// "Repeat every day" switch. Internal, not private, for snapshot tests.
struct AlarmPanel: View {
    let alarm: AlarmSnapshot?
    /// Off while Pro is locked: no live settings on an alarm you can't set.
    var showsRepeat = true
    let now: Date
    @Binding var repeatsDaily: Bool
    let isBusy: Bool
    let isRemoving: Bool
    let accent: AccentSignature
    let onRemove: () -> Void

    private func alarmSummary(_ alarm: AlarmSnapshot) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(accent.primary.opacity(0.18))
                Image(systemName: "bell.fill")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(accent.primary)
            }
            .frame(width: 30, height: 30)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 1) {
                Text(alarm.countdownText(now: now) ?? "Alarm set")
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                Text(alarm.repeats ? "Every day" : "Once")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.6))
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var removeButton: some View {
        Button(action: onRemove) {
            Text(isRemoving ? "Removing…" : "Remove")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.85))
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(Capsule(style: .continuous).fill(Color.white.opacity(0.08)))
                .overlay(Capsule(style: .continuous).strokeBorder(Color.white.opacity(0.16), lineWidth: 0.5))
        }
        .buttonStyle(PressStyle(scale: 0.96))
        .disabled(isBusy)
        .accessibilityLabel("Remove alarm")
        .accessibilityHint("Cancels this person's scheduled wake-up")
    }

    var body: some View {
        VStack(spacing: 0) {
            if let alarm {
                // Side by side when it fits; at large text sizes the Remove
                // button drops under the countdown instead of truncating.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        alarmSummary(alarm)
                        Spacer(minLength: 8)
                        removeButton
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        alarmSummary(alarm)
                        removeButton
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.vertical, 12)
                .transition(.opacity)

                if showsRepeat {
                    Rectangle()
                        .fill(Color.white.opacity(0.08))
                        .frame(height: 0.5)
                }
            }

            if showsRepeat {
            Toggle(isOn: $repeatsDaily) {
                HStack(spacing: 12) {
                    Image(systemName: "repeat")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.6))
                        // Same slot as the bell above, so both labels start
                        // on one line.
                        .frame(width: 30)
                        .accessibilityHidden(true)
                    Text("Repeat every day")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .tint(accent.primary)
            .disabled(isBusy)
            .padding(.vertical, 8)
            .accessibilityHint(alarm == nil
                ? "Makes the next alarm you set ring every morning"
                : "Changes this alarm right away")
            }
        }
        .padding(.horizontal, 14)
        .glassSurface(cornerRadius: 22, materialOpacity: 0.5, borderOpacity: 0.10)
        // Solid underneath. The panel is always on screen and the scroll
        // content passes under it, so plain glass let the notes read
        // through the switch.
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.nebulaCoal)
        )
        .animation(.spring(response: 0.50, dampingFraction: 0.85), value: alarm)
    }
}

/// Lit while there is something to do; once the alarm is on it turns into a
/// quiet confirmation. Tapping it then sets the same alarm again.
private struct AlarmCTA: View {
    let time: String
    let isScheduling: Bool
    let isSet: Bool
    /// No Pro yet: the button says it unlocks, and that the trial is free.
    var isLocked = false
    let accent: AccentSignature
    let action: () -> Void

    private var label: String {
        let spoken = Clock.spoken(time)
        if isScheduling { return "Setting alarm…" }
        if isSet { return "Alarm on for \(spoken)" }
        return isLocked ? "Unlock to wake at \(spoken)" : "Wake at \(spoken)"
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Group {
                    if isScheduling {
                        Image(systemName: "circle.dotted")
                            .symbolEffect(.rotate, options: .repeating)
                    } else {
                        Image(systemName: isSet ? "checkmark" : isLocked ? "lock.fill" : "alarm.fill")
                    }
                }
                // The text says it all; VoiceOver would read the glyph first.
                .accessibilityHidden(true)
                Text(label)
            }
            .font(.headline)
            .monospacedDigit()
            .foregroundStyle(isSet ? Color.white : Color.nebulaVoid)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background {
                if isSet {
                    Capsule(style: .continuous)
                        .fill(Color.nebulaCoal)
                        .overlay(Capsule(style: .continuous).fill(accent.primary.opacity(0.14)))
                        .overlay(
                            Capsule(style: .continuous)
                                .strokeBorder(accent.primary.opacity(0.65), lineWidth: 1)
                        )
                } else {
                    LitCapsuleFill(accent: accent)
                }
            }
            .shadow(color: accent.glow.opacity(isSet ? 0.25 : 0.55), radius: 24, x: 0, y: 10)
            .animation(.spring(response: 0.45, dampingFraction: 0.85), value: isSet)
        }
        // Blocks taps rather than disabling: disabled buttons now dim, and a
        // dim on every quick schedule would read as a blink. The spinner
        // already says it's busy. Removing still disables (and dims) it.
        .allowsHitTesting(!isScheduling)
        .buttonStyle(PressStyle(scale: 0.97, damping: 0.70))
        .accessibilityHint(isSet ? "Sets this alarm again" : "Sets a wake-up alarm for this time")
    }
}

private struct StatusPill: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.footnote.weight(.medium))
            .foregroundStyle(.white.opacity(0.92))
            .fixedSize(horizontal: false, vertical: true)
            // The permission error wraps to two lines; left-aligned lines
            // looked lopsided inside a centered capsule.
            .multilineTextAlignment(.center)
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .background(Capsule(style: .continuous).fill(Color.nebulaCoal.opacity(0.85)))
            .glassSurface(cornerRadius: 22, materialOpacity: 0.6, borderOpacity: 0.12)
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
