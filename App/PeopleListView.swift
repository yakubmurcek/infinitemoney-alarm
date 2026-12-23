import Combine
import StoreKit
import SwiftUI
import UIKit

struct PeopleListView: View {
    @State private var people: [Person] = Person.loadAll()
    @State private var hasAppeared = false
    @State private var searchText: String = ""
    /// Drives the wake-time labels. A `dynamicOffsetMinutes` profile resolves
    /// against "now", so without a ticking source the list keeps showing
    /// whatever it computed at launch while the detail screen, which resolves
    /// on open, shows the real value. Ticking also refreshes the list when the
    /// user comes back from a detail screen.
    @State private var now = Date()
    private let clock = Timer.publish(every: 15, on: .main, in: .common).autoconnect()
    /// Scheduled alarms by id, so each card can say whether it is on. Without
    /// this, an alarm set on one detail screen was invisible from the list, and
    /// setting a second person quietly stacked a second alarm.
    @State private var alarms: [UUID: AlarmSnapshot] = [:]
    @Environment(\.scenePhase) private var scenePhase
    @State private var store = Store.shared
    @State private var showPaywall = false
    @State private var challenges = ChallengeStore.shared
    @State private var showChallenge = false
    @State private var router = ChallengeRouter.shared
    @AppStorage(DefaultsKey.matchedPersonID) private var matchedID: String = ""

    private var match: Person? { people.first { $0.id == matchedID } }

    private var filteredPeople: [Person] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return people }
        return people.filter {
            $0.name.lowercased().contains(q) || $0.role.lowercased().contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                NebulaBackground()

                if people.isEmpty {
                    ContentUnavailableView(
                        "No routines bundled",
                        systemImage: "moon.stars",
                        description: Text("Check that people.json is in the app bundle.")
                    )
                    .foregroundStyle(.white.opacity(0.7))
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            Header()
                                .padding(.top, 28)
                                .padding(.bottom, 10)

                            if !store.hasAccess {
                                UnlockBanner(person: match) { showPaywall = true }
                                    .padding(.bottom, 6)
                            } else if let match, alarms.isEmpty, searchText.isEmpty {
                                // Paid, and nothing rings yet ("Set it later").
                                NavigationLink(value: match) {
                                    SetAlarmBanner(person: match)
                                }
                                .buttonStyle(PressStyle())
                                .accessibilityIdentifier("setAlarmBanner")
                                .padding(.bottom, 6)
                            }

                            if let match, searchText.isEmpty {
                                Eyebrow(text: "YOUR MATCH", size: 10)
                                    .padding(.leading, 4)
                                NavigationLink(value: match) {
                                    PersonCard(person: match, now: now, alarm: alarms[AlarmService.alarmID(for: match)], showsCountdown: true)
                                }
                                .buttonStyle(PressStyle())
                                .accessibilityIdentifier("matchCard")
                                // Locked, the unlock banner above is the one way in.
                                if store.hasAccess {
                                    MatchAlarmSwitch(
                                        person: match,
                                        alarm: alarms[AlarmService.alarmID(for: match)],
                                        onChanged: { await refreshAlarms() }
                                    )
                                }
                            }

                            if searchText.isEmpty {
                                ChallengeCard(store: challenges, now: now) { showChallenge = true }
                            }

                            SearchField(text: $searchText)
                                .padding(.bottom, 4)

                            if filteredPeople.isEmpty && !searchText.isEmpty {
                                Text("No one by that name yet.")
                                    .font(.system(.callout, design: .serif).italic())
                                    .foregroundStyle(.white.opacity(0.55))
                                    .frame(maxWidth: .infinity)
                                    .padding(.top, 28)
                            } else {
                                ForEach(Array(filteredPeople.enumerated()), id: \.element.id) { index, person in
                                    NavigationLink(value: person) {
                                        PersonCard(
                                            person: person,
                                            now: now,
                                            alarm: alarms[AlarmService.alarmID(for: person)]
                                        )
                                    }
                                    .buttonStyle(PressStyle())
                                    .opacity(hasAppeared ? 1 : 0)
                                    .offset(y: hasAppeared ? 0 : 16)
                                    .scaleEffect(hasAppeared ? 1 : 0.985)
                                    .animation(
                                        .easeOut(duration: 0.55)
                                            .delay(0.10 + 0.06 * Double(min(index, 8))),
                                        value: hasAppeared
                                    )
                                }

                                // The portraits are likenesses of real people,
                                // so the list says up front that none of them
                                // is involved (App Review 5.2).
                                Text("Cartoon portraits drawn for this app. Not affiliated with or endorsed by anyone shown.")
                                    .font(.caption2)
                                    .foregroundStyle(.white.opacity(0.5))
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                                    .padding(.top, 16)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView(
                    context: .list(person: match),
                    onUnlocked: { showPaywall = false },
                    onClose: { showPaywall = false }
                )
            }
            .sheet(isPresented: $showChallenge) {
                ChallengeView(people: people)
            }
            .onChange(of: router.wantsChallenge, initial: true) { _, wanted in
                guard wanted else { return }
                router.wantsChallenge = false
                guard showPaywall || router.paywallIsUp else { showChallenge = true; return }
                showPaywall = false
                Task {
                    try? await Task.sleep(for: .milliseconds(700))
                    showChallenge = true
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(for: Person.self) { person in
                PersonDetailView(person: person)
            }
            .task {
                if !hasAppeared { hasAppeared = true }
            }
            .onAppear {
                now = Date()
                Task { await refreshAlarms() }
            }
            .onReceive(clock) {
                now = $0
                Task { await refreshAlarms() }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { Task { await refreshAlarms() } }
            }
        }
    }
}

extension PeopleListView {
    /// A failed lookup keeps the markers already shown rather than clearing them.
    private func refreshAlarms() async {
        guard let latest = await AlarmService.shared.scheduledAlarms() else { return }
        if latest != alarms { withAnimation(.easeOut(duration: 0.25)) { alarms = latest } }
    }
}

// MARK: - Header

private struct Header: View {

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // The menu scrolls away with the title; pinned, it floated over
            // the cards.
            HStack {
                Eyebrow(text: "WAKE LIKE")
                Spacer()
                AccountMenu()
            }
            .padding(.top, -14)

            Text("the ones who\nbuilt the future")
                .scaledFont(42, relativeTo: .largeTitle, design: .serif)
                .italic()
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, Color.accentPeach.mix(with: .white, by: 0.55)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .lineSpacing(0)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - SearchField

struct SearchField: View {
    @Binding var text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white.opacity(0.45))

            TextField("", text: $text, prompt: Text("Search a name or company").foregroundColor(.white.opacity(0.40)))
                .font(.body)
                .foregroundStyle(.white.opacity(0.92))
                .tint(.accentPeach)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                .accessibilityLabel("Search routines")

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.40))
                }
                .buttonStyle(.plain)
                // Without a label VoiceOver reads the symbol's name, which
                // does not say what the button does.
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .glassSurface(cornerRadius: 24, materialOpacity: 0.5, borderOpacity: 0.08)
    }
}

// MARK: - PersonCard

struct PersonCard: View {
    let person: Person
    /// Instant the wake time is resolved against. Defaults to now so previews
    /// and snapshot tests stay one-liners; the list passes its ticking clock.
    var now: Date = Date()
    /// This person's scheduled alarm, if any.
    var alarm: AlarmSnapshot? = nil
    /// "Rings in 7h 2m · Every day" under the name, for the match card.
    var showsCountdown = false

    private var wake: ResolvedWake { person.resolvedWake(now: now) }
    private var accent: AccentSignature { personAccent(for: person, now: now) }
    private var wakeFrac: Double {
        Double(wake.hour * 60 + wake.minute) / 1440.0
    }
    private var sleepFrac: Double? {
        Person.components(from: person.sleepTime).map { Double($0.hour * 60 + $0.minute) / 1440.0 }
    }

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // At accessibility sizes the time drops under the name; side by side
        // it squeezed the name into a narrow, many-line column.
        let row = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(spacing: 14))
        VStack(spacing: 16) {
            row {
                PersonAvatar(person: person, accent: accent)

                VStack(alignment: .leading, spacing: 3) {
                    // Scales with Dynamic Type like the role line, and wraps
                    // to two lines rather than truncating at big sizes.
                    Text(person.name)
                        .scaledFont(20, relativeTo: .body, design: .serif)
                        .italic()
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .truncationMode(.tail)
                    Text(subtitle)
                        .font(.footnote)
                        .monospacedDigit()
                        .foregroundStyle(.white.opacity(showsCountdown && alarm != nil ? 0.8 : 0.55))
                        .lineLimit(1)
                }
                .layoutPriority(1)

                if !typeSize.isAccessibilitySize {
                    Spacer(minLength: 6)
                }

                VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 4) {
                    Text(wake.display)
                        .scaledFont(24, relativeTo: .title2, weight: .medium, design: .rounded)
                        .monospacedDigit()
                        .foregroundStyle(accent.primary.mix(with: .white, by: 0.2))
                        .lineLimit(1)
                        .fixedSize()
                    if let alarm {
                        HStack(spacing: 4) {
                            Image(systemName: "bell.fill")
                                .font(.system(size: 8, weight: .bold))
                            Text(badgeText(for: alarm))
                                .scaledFont(9, relativeTo: .caption2, weight: .bold)
                                .tracking(1.4)
                        }
                        .foregroundStyle(Color.nebulaVoid)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(accent.primary))
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(badgeAccessibilityLabel(for: alarm))
                    } else {
                        Eyebrow(text: "WAKES", size: 9, tracking: 1.8, opacity: 0.40)
                    }
                }
            }

            HourBar(wakeFrac: wakeFrac, accent: accent, sleepFrac: sleepFrac)
                .accessibilityHidden(true)
        }
        .padding(.top, 16)
        .padding(.bottom, 14)
        .padding(.horizontal, 16)
        .glassSurface(cornerRadius: 24, materialOpacity: 0.5, borderOpacity: 0.08)
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(accent.primary.opacity(alarm == nil ? 0.0 : 0.65), lineWidth: 1)
        )
        .shadow(color: alarm == nil ? .clear : accent.glow.opacity(0.35), radius: 18)
    }

    private var subtitle: String {
        guard showsCountdown, let alarm, let countdown = alarm.countdownText(now: now) else { return person.role }
        return countdown
    }

    /// The alarm's own time when it isn't the one shown on the card. Next to
    /// "04:30" a bare "ON" claimed a 04:30 alarm while it still rang at 04:15
    /// (a wake time corrected in an update), and the detail screen said
    /// otherwise.
    private func differentTime(of alarm: AlarmSnapshot) -> String? {
        guard let own = alarm.wake, !alarm.rings(at: wake) else { return nil }
        return own.display
    }

    func badgeText(for alarm: AlarmSnapshot) -> String {
        let word = alarm.repeats ? "DAILY" : "ON"
        return differentTime(of: alarm).map { "\(word) \($0)" } ?? word
    }

    func badgeAccessibilityLabel(for alarm: AlarmSnapshot) -> String {
        let base = alarm.repeats ? "Alarm on, every day" : "Alarm on"
        return differentTime(of: alarm).map { "\(base), at \($0)" } ?? base
    }
}

// MARK: - Person avatar

extension Person {
    /// Illustrated portrait bundled as `avatar_<id>` in
    /// `Assets.xcassets/Avatars` (see `scripts/import-avatars.sh`); `nil` for
    /// anyone who doesn't have one yet.
    var avatarImage: UIImage? {
        #if DEBUG
        // App Store captures: no faces in store screenshots (Content Rights).
        if ProcessInfo.processInfo.arguments.contains("-HidePortraits") { return nil }
        #endif
        return UIImage(named: "avatar_\(id)")
    }

    /// "Bob Iger" -> "BI". Two letters at most, so a middle name never
    /// crowds the badge.
    var initials: String {
        let letters = name.split(separator: " ").compactMap(\.first)
        guard let first = letters.first else { return "" }
        guard letters.count > 1, let last = letters.last else { return String(first) }
        return String(first) + String(last)
    }
}

/// The person's portrait on an accent glow, or their monogram when there is
/// no portrait. `image` is injectable so snapshot tests don't depend on which
/// avatars happen to be bundled.
struct PersonAvatar: View {
    let person: Person
    let accent: AccentSignature
    var size: CGFloat = 48
    private let image: UIImage?

    init(person: Person, accent: AccentSignature, size: CGFloat = 48, image: UIImage? = nil) {
        self.person = person
        self.accent = accent
        self.size = size
        self.image = image ?? person.avatarImage
    }

    var body: some View {
        if let image {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accent.primary.opacity(0.38), accent.primary.opacity(0.06)],
                            center: .center,
                            startRadius: size * 0.08,
                            endRadius: size * 0.56
                        )
                    )
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .strokeBorder(accent.glow.opacity(0.35), lineWidth: 1)
                    .blendMode(.plusLighter)
            )
            // The name is always rendered next to it, so VoiceOver would only
            // hear it twice.
            .accessibilityHidden(true)
        } else {
            MonogramBadge(accent: accent, person: person, size: size)
        }
    }
}

// MARK: - Monogram badge

/// Serif initials in a fine ring, like a signet. Tells people apart at a
/// glance without a likeness; every card used to carry the same moon.
struct MonogramBadge: View {
    let accent: AccentSignature
    let person: Person
    var size: CGFloat = 48

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [accent.primary.opacity(0.26), accent.primary.opacity(0.04)],
                        center: UnitPoint(x: 0.35, y: 0.25),
                        startRadius: 0,
                        endRadius: size * 0.75
                    )
                )
            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [accent.primary.opacity(0.85), accent.primary.opacity(0.15)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )

            if person.dynamicOffsetMinutes != nil {
                Image(systemName: "sparkles")
                    .font(.system(size: size * 0.38))
                    .foregroundStyle(accent.primary)
            } else {
                Text(person.initials)
                    .font(.system(size: size * 0.36, weight: .regular, design: .serif))
                    .foregroundStyle(accent.primary.mix(with: .white, by: 0.35))
                    .tracking(0.5)
            }
        }
        .frame(width: size, height: size)
        // The name sits right next to it.
        .accessibilityHidden(true)
    }
}

#Preview {
    PeopleListView()
        .preferredColorScheme(.dark)
}


// MARK: - Unlock and account

/// Shown to people who closed the paywall: the list is browsable, alarms
/// need Pro.
private struct UnlockBanner: View {
    let person: Person?
    let action: () -> Void

    var body: some View {
        let accent = person.map { personAccent(for: $0) } ?? .dawnBand
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: "alarm.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(accent.glow)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Unlock alarms")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.white)
                    Text(person.map { "Start waking at \(Clock.spoken($0.wakeTime)) like \($0.name)." } ?? "Set any of these mornings as your alarm.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.6))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 6)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.4))
            }
            .padding(16)
            .glassSurface(cornerRadius: 20)
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(accent.glow.opacity(0.45), lineWidth: 1))
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier("unlockBanner")
    }
}

private struct SetAlarmBanner: View {
    let person: Person

    var body: some View {
        let accent = personAccent(for: person)
        HStack(spacing: 14) {
            Image(systemName: "alarm.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(accent.glow)
            VStack(alignment: .leading, spacing: 2) {
                Text("Set your \(Clock.spoken(person.wakeTime)) alarm")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
                Styled.sentence([.plain("Like "), .name(person.name), .plain(", from tomorrow.")], size: 13)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.6))
            }
            Spacer(minLength: 6)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.4))
        }
        .padding(16)
        .glassSurface(cornerRadius: 20)
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(accent.glow.opacity(0.45), lineWidth: 1))
    }
}

/// The match's alarm as a switch, right on the home list (research: Alarmy's
/// home is the alarm itself). Locked: opens the paywall instead.
private struct MatchAlarmSwitch: View {
    let person: Person
    let alarm: AlarmSnapshot?
    let onChanged: () async -> Void

    @State private var busy = false
    @AppStorage(DefaultsKey.repeatsDaily) private var prefersDaily = true

    var body: some View {
        let accent = personAccent(for: person)
        let time = Clock.spoken(person.wakeTime)
        Toggle(isOn: Binding(get: { alarm != nil }, set: { on in Task { await set(on) } })) {
            VStack(alignment: .leading, spacing: 1) {
                Text(alarm == nil ? "Alarm off" : "Alarm on")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text(alarm.map { $0.repeats ? "Every day at \(time)" : "Once, at \(time)" } ?? "Turn on to wake at \(time)")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .tint(accent.primary)
        .disabled(busy)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .glassSurface(cornerRadius: 18)
        .accessibilityIdentifier("matchSwitch")
    }

    private func set(_ on: Bool) async {
        busy = true
        defer { busy = false }
        if on {
            let wake = person.resolvedWake()
            let daily = prefersDaily
            guard await AlarmService.shared.requestAuthorization() == .authorized else { return }
            do {
                try await AlarmService.shared.scheduleWakeAlarm(for: person, at: wake, repeatsDaily: daily)
                AlarmLedger.recordScheduled(person: person, wake: wake, repeats: daily)
                Analytics.track(.alarmSet, ["person": person.id, "repeats": daily, "where": "list_switch"])
            } catch {}
        } else {
            _ = await AlarmService.shared.removeAlarm(for: person)
            AlarmLedger.recordRemoved(personID: person.id)
            Analytics.track(.alarmRemoved, ["person": person.id, "where": "list_switch"])
        }
        await onChanged()
    }
}

private struct AccountMenu: View {
    @State private var restoreMessage: String?
    @Environment(\.openURL) private var openURL

    var body: some View {
        Menu {
            Button {
                Task {
                    Analytics.track(.restoreTapped, ["source": "menu"])
                    let outcome = await Store.shared.restore()
                    Analytics.track(.restoreFinished, ["result": "\(outcome)", "source": "menu"])
                    switch outcome {
                    case .restored: restoreMessage = "Your subscription is active."
                    case .nothingToRestore: restoreMessage = "No active subscription found for this Apple Account."
                    case .failed(let reason): restoreMessage = reason
                    }
                }
            } label: { Label("Restore purchases", systemImage: "arrow.clockwise") }
            Button {
                Task { await manageSubscriptions() }
            } label: { Label("Subscription", systemImage: "creditcard") }
            Button {
                openURL(URL(string: "https://apps.apple.com/app/id6817108927?action=write-review")!)
            } label: { Label("Rate Sleep Like CEO", systemImage: "star") }
            Divider()
            Button("Terms of Use") { openURL(Legal.terms) }
            Button("Privacy Policy") { openURL(Legal.privacy) }
            Button("Support") { openURL(Legal.support) }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white.opacity(0.7))
                .frame(width: 38, height: 38)
                .glassSurface(cornerRadius: 19, materialOpacity: 0.35, borderOpacity: 0.06)
        }
        .accessibilityLabel("More")
        .accessibilityIdentifier("accountMenu")
        .alert("Restore", isPresented: Binding(get: { restoreMessage != nil }, set: { if !$0 { restoreMessage = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(restoreMessage ?? "")
        }
    }

    @MainActor
    private func manageSubscriptions() async {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return }
        try? await AppStore.showManageSubscriptions(in: scene)
    }
}
