import Combine
import SwiftUI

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
                                        PersonCard(person: person, now: now)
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
            .onAppear { now = Date() }
            .onReceive(clock) { now = $0 }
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

// MARK: - PersonCard

struct PersonCard: View {
    let person: Person
    /// Instant the wake time is resolved against. Defaults to now so previews
    /// and snapshot tests stay one-liners; the list passes its ticking clock.
    var now: Date = Date()

    private var wake: ResolvedWake { person.resolvedWake(now: now) }
    private var accent: AccentSignature { personAccent(for: person, now: now) }
    private var wakeFrac: Double {
        Double(wake.hour * 60 + wake.minute) / 1440.0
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
                    Text(wake.display)
                        .font(.system(size: 22, design: .rounded).weight(.medium).monospacedDigit())
                        .foregroundStyle(accent.primary)
                    Text("WAKE")
                        .font(.system(size: 10, design: .rounded).weight(.semibold))
                        .foregroundStyle(.white.opacity(0.40))
                        .tracking(1.6)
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
