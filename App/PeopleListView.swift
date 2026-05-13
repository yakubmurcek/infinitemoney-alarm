import SwiftUI
import UIKit

struct PeopleListView: View {
    @State private var people: [Person] = Person.loadAll()
    @State private var hasAppeared = false
    @State private var searchText: String = ""
    @State private var journal = WakeJournal.shared
    @State private var alarmsDenied = false
    @State private var authBannerDismissed = false
    @Environment(\.scenePhase) private var scenePhase

    private var filteredPeople: [Person] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return people }
        return people.filter {
            $0.name.lowercased().contains(q) || $0.role.lowercased().contains(q)
        }
    }

    private var prompt: WakeEntry? { journal.currentPrompt() }

    private var showAuthBanner: Bool { alarmsDenied && !authBannerDismissed }

    private var headerTopPadding: CGFloat {
        if showAuthBanner || prompt != nil { return 4 }
        return 32
    }

    private func refreshAlarmAuth() {
        let denied = AlarmService.isAuthorizationDenied()
        if denied != alarmsDenied {
            withAnimation(.easeOut(duration: 0.30)) {
                alarmsDenied = denied
            }
        }
        // Re-armed: if user re-grants permission, allow the banner to surface again
        // next time they revoke.
        if !denied && authBannerDismissed {
            authBannerDismissed = false
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if showAuthBanner {
                            AuthDeniedBanner {
                                withAnimation(.easeOut(duration: 0.25)) {
                                    authBannerDismissed = true
                                }
                            }
                            .padding(.top, 24)
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }

                        if let prompt, let promptPerson = people.first(where: { $0.id == prompt.personId }) {
                            WakePromptPill(
                                person: promptPerson,
                                scheduledFor: prompt.scheduledFor,
                                onResponse: { outcome in
                                    journal.finalize(id: prompt.id, outcome: outcome)
                                }
                            )
                            .padding(.top, showAuthBanner ? 4 : 24)
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }

                        Header()
                            .padding(.top, headerTopPadding)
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
                                        streak: journal.streak(for: person.id)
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
                    .animation(.spring(response: 0.45, dampingFraction: 0.85), value: prompt?.id)
                }
                .scrollIndicators(.hidden)

                if people.isEmpty {
                    ContentUnavailableView(
                        "No routines bundled",
                        systemImage: "moon.stars",
                        description: Text("Check that people.json is in the app bundle.")
                    )
                    .foregroundStyle(.white.opacity(0.7))
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(for: Person.self) { person in
                PersonDetailView(person: person)
            }
            .task {
                if !hasAppeared { hasAppeared = true }
                journal.cleanupExpired()
                refreshAlarmAuth()
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    journal.cleanupExpired()
                    refreshAlarmAuth()
                }
            }
        }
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

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.40))
                }
                .buttonStyle(.plain)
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

// MARK: - Auth banner

struct AuthDeniedBanner: View {
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "bell.slash.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.orange.opacity(0.85))

            VStack(alignment: .leading, spacing: 1) {
                Text("Alarms are off")
                    .font(.system(.footnote, design: .rounded).weight(.semibold))
                    .foregroundStyle(.white.opacity(0.92))
                Text("Enable in Settings to wake up.")
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(.white.opacity(0.55))
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            if let url = URL(string: UIApplication.openSettingsURLString) {
                Link(destination: url) {
                    Text("Open")
                        .font(.system(.footnote, design: .rounded).weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(
                            Capsule().fill(Color.orange.opacity(0.70))
                        )
                }
                .accessibilityHint("Opens iOS Settings to allow alarms")
            }

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.50))
                    .frame(width: 22, height: 22)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .opacity(0.65)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.orange.opacity(0.35), lineWidth: 0.6)
        )
    }
}

// MARK: - Wake prompt

struct WakePromptPill: View {
    let person: Person
    let scheduledFor: Date
    let onResponse: (WakeOutcome) -> Void

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()

    private var accent: AccentSignature { personAccent(for: person) }

    private var timeString: String {
        Self.timeFormatter.string(from: scheduledFor)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text("DID YOU WAKE ON TIME?")
                    .font(.system(size: 11, design: .rounded).weight(.semibold))
                    .tracking(2.6)
                    .foregroundStyle(accent.primary.opacity(0.80))
                Text("\(person.name) at \(timeString)")
                    .font(.system(size: 16, design: .rounded).weight(.medium))
                    .foregroundStyle(.white.opacity(0.92))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }

            HStack(spacing: 10) {
                PromptButton(
                    title: "On time",
                    icon: "sun.max.fill",
                    isPrimary: true,
                    accent: accent
                ) {
                    onResponse(.onTime)
                }
                PromptButton(
                    title: "Slept through",
                    icon: "zzz",
                    isPrimary: false,
                    accent: accent
                ) {
                    onResponse(.missed)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial)
                .opacity(0.65)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(accent.primary.opacity(0.35), lineWidth: 0.8)
        )
        .shadow(color: accent.glow.opacity(0.30), radius: 18, x: 0, y: 8)
    }
}

private struct PromptButton: View {
    let title: String
    let icon: String
    let isPrimary: Bool
    let accent: AccentSignature
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                Text(title)
                    .font(.system(.footnote, design: .rounded).weight(.semibold))
            }
            .foregroundStyle(isPrimary ? .white : .white.opacity(0.85))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(
                Capsule(style: .continuous)
                    .fill(isPrimary ? accent.primary.opacity(0.55) : Color.white.opacity(0.05))
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(
                        isPrimary ? accent.primary.opacity(0.65) : Color.white.opacity(0.12),
                        lineWidth: 0.8
                    )
            )
        }
        .buttonStyle(PressStyle(scale: 0.96))
    }
}

// MARK: - PersonCard

struct PersonCard: View {
    let person: Person
    var streak: Int = 0

    private var accent: AccentSignature { personAccent(for: person) }
    private var wakeFrac: Double {
        let c = person.wakeComponents
        return Double(c.hour * 60 + c.minute) / 1440.0
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                AccentMoonBadge(accent: accent, person: person)

                VStack(alignment: .leading, spacing: 2) {
                    Text(person.name)
                        .font(.system(size: 17, design: .serif).italic())
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Text(person.role)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                        .lineLimit(1)
                }

                Spacer(minLength: 6)

                VStack(alignment: .trailing, spacing: 2) {
                    Text(person.displayWakeTime)
                        .font(.system(size: 22, design: .rounded).weight(.medium).monospacedDigit())
                        .foregroundStyle(accent.primary)
                    Text(streak > 0 ? "DAY \(streak)" : "WAKE")
                        .font(.system(size: 10, design: .rounded).weight(.semibold))
                        .foregroundStyle(streak > 0 ? accent.primary.opacity(0.85) : .white.opacity(0.40))
                        .tracking(1.6)
                        .contentTransition(.numericText())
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
                .strokeBorder(accent.glow.opacity(0.18), lineWidth: 1)
                .blendMode(.plusLighter)
        )
    }
}

// MARK: - Moon badge

struct AccentMoonBadge: View {
    let accent: AccentSignature
    let person: Person

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [accent.primary.opacity(0.30), accent.primary.opacity(0.04)],
                        center: .center,
                        startRadius: 4,
                        endRadius: 26
                    )
                )
                .frame(width: 48, height: 48)
            Image(systemName: iconName)
                .font(.system(size: 20))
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
