import SwiftUI

struct PeopleListView: View {
    @State private var people: [Person] = Person.loadAll()

    var body: some View {
        NavigationStack {
            ZStack {
                NightBackground()

                ScrollView {
                    VStack(spacing: 14) {
                        Header()
                            .padding(.top, 12)
                            .padding(.bottom, 4)

                        ForEach(people) { person in
                            NavigationLink(value: person) {
                                PersonCard(person: person)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 32)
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
        }
    }
}

private struct Header: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "moon.stars.fill")
                    .foregroundStyle(Color.moonGold)
                Text("Routines")
                    .font(.system(.caption, design: .rounded).weight(.medium))
                    .foregroundStyle(.white.opacity(0.6))
                    .textCase(.uppercase)
                    .tracking(2)
            }
            Text("Wake up\nlike them")
                .font(.system(size: 38, weight: .light, design: .rounded))
                .foregroundStyle(.white)
                .lineSpacing(-4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct PersonCard: View {
    let person: Person

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.moonGold.opacity(0.35), Color.moonGold.opacity(0.05)],
                            center: .center,
                            startRadius: 4,
                            endRadius: 26
                        )
                    )
                    .frame(width: 48, height: 48)
                Image(systemName: iconName(for: person))
                    .font(.system(size: 20))
                    .foregroundStyle(Color.moonGold)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(person.name)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(.white)
                Text(person.role)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.white.opacity(0.55))
                    .lineLimit(1)
            }

            Spacer(minLength: 6)

            VStack(alignment: .trailing, spacing: 2) {
                Text(person.displayWakeTime)
                    .font(.system(.title3, design: .rounded).weight(.medium).monospacedDigit())
                    .foregroundStyle(Color.moonGold)
                Text("wake")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
                    .textCase(.uppercase)
                    .tracking(1.4)
            }
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial)
                .opacity(0.6)
        )
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.03))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.5)
        )
    }

    private func iconName(for person: Person) -> String {
        if person.dynamicOffsetMinutes != nil { return "sparkles" }
        return "moon.stars.fill"
    }
}
