import Combine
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
                        VStack(alignment: .leading, spacing: 14) {
                            Header()
                                .padding(.top, 32)
                                .padding(.bottom, 14)

                            SearchField(text: $searchText)
                                .padding(.bottom, 4)

                            if filteredPeople.isEmpty && !searchText.isEmpty {
                                Text("NO MATCHES")
                                    .font(.system(size: 11, design: .rounded).weight(.semibold))
                                    .foregroundStyle(.white.opacity(0.45))
                                    .tracking(2.4)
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
                            }
                        }
                        .padding(.horizontal, 22)
                        .padding(.bottom, 40)
                    }
                    .scrollIndicators(.hidden)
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
            Text("WAKE LIKE")
                .font(.system(size: 12, design: .rounded).weight(.semibold))
                .foregroundStyle(.white.opacity(0.50))
                .tracking(3.8)

            Text("the ones who\nbuilt the future")
                .font(.system(size: 40, weight: .regular, design: .serif))
                .italic()
                .foregroundStyle(.white)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)

            Rectangle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 36, height: 1)
                .padding(.top, 6)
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
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.45))

            TextField("", text: $text, prompt: Text("Find a routine").foregroundColor(.white.opacity(0.40)))
                .font(.system(.body, design: .rounded))
                .foregroundStyle(.white.opacity(0.92))
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                .accessibilityLabel("Search routines")

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.40))
                }
                .buttonStyle(.plain)
                // Without a label VoiceOver reads the symbol's name, which
                // does not say what the button does.
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.vertical, 11)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial)
                .opacity(0.55)
        )
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.02))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.5)
        )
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

    private var wake: ResolvedWake { person.resolvedWake(now: now) }
    private var accent: AccentSignature { personAccent(for: person, now: now) }
    private var wakeFrac: Double {
        Double(wake.hour * 60 + wake.minute) / 1440.0
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                PersonAvatar(person: person, accent: accent)

                VStack(alignment: .leading, spacing: 2) {
                    // `.body` is 17pt at the default size and scales with
                    // Dynamic Type like the role line; a fixed 17 left the
                    // role larger than the name at big text sizes. Two lines
                    // so a scaled-up name wraps instead of truncating.
                    Text(person.name)
                        .font(.system(.body, design: .serif).italic())
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .truncationMode(.tail)
                    Text(person.role)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                        .lineLimit(1)
                }

                Spacer(minLength: 6)

                VStack(alignment: .trailing, spacing: 2) {
                    Text(wake.display)
                        .font(.system(size: 22, design: .rounded).weight(.medium).monospacedDigit())
                        .foregroundStyle(accent.primary)
                    if let alarm {
                        HStack(spacing: 4) {
                            Image(systemName: "bell.fill")
                                .font(.system(size: 8, weight: .semibold))
                            Text(alarm.repeats ? "DAILY" : "ON")
                                .font(.system(size: 10, design: .rounded).weight(.semibold))
                                .tracking(1.6)
                        }
                        .foregroundStyle(accent.primary.opacity(0.85))
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(alarm.repeats ? "Alarm on, every day" : "Alarm on")
                    } else {
                        Text("WAKE")
                            .font(.system(size: 10, design: .rounded).weight(.semibold))
                            .foregroundStyle(.white.opacity(0.40))
                            .tracking(1.6)
                    }
                }
            }

            HourBar(wakeFrac: wakeFrac, accent: accent)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial)
                .opacity(0.55)
        )
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white.opacity(0.02))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(accent.glow.opacity(alarm == nil ? 0.18 : 0.55), lineWidth: 1)
                .blendMode(.plusLighter)
        )
    }
}

// MARK: - Person avatar

extension Person {
    /// Illustrated portrait bundled as `avatar_<id>` in
    /// `Assets.xcassets/Avatars` (see `scripts/import-avatars.sh`); `nil` for
    /// anyone who doesn't have one yet.
    var avatarImage: UIImage? { UIImage(named: "avatar_\(id)") }
}

/// The person's portrait on an accent glow, or the moon badge when there is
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
            AccentMoonBadge(accent: accent, person: person, size: size)
        }
    }
}

// MARK: - Moon badge

struct AccentMoonBadge: View {
    let accent: AccentSignature
    let person: Person
    var size: CGFloat = 48

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [accent.primary.opacity(0.30), accent.primary.opacity(0.04)],
                        center: .center,
                        startRadius: size / 12,
                        endRadius: size * 26 / 48
                    )
                )
                .frame(width: size, height: size)
            Image(systemName: iconName)
                .font(.system(size: size * 20 / 48))
                .foregroundStyle(accent.primary)
        }
    }

    private var iconName: String {
        person.dynamicOffsetMinutes != nil ? "sparkles" : "moon.stars.fill"
    }
}

#Preview {
    PeopleListView()
        .preferredColorScheme(.dark)
}
