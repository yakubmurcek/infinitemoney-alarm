import SwiftUI

struct PersonDetailView: View {
    let person: Person
    @State private var status: String?
    @State private var isScheduling = false

    var body: some View {
        ZStack {
            NightBackground()

            ScrollView {
                VStack(spacing: 24) {
                    Hero(person: person)
                        .padding(.top, 8)

                    GlassCard {
                        VStack(spacing: 0) {
                            DetailRow(icon: "sun.max.fill", iconColor: .moonGold, label: "Wake", value: person.displayWakeTime)
                            Divider().background(Color.white.opacity(0.06))
                            DetailRow(icon: "moon.fill", iconColor: .white.opacity(0.7), label: "Sleep", value: person.sleepTime)
                            Divider().background(Color.white.opacity(0.06))
                            DetailRow(icon: "person.fill", iconColor: .white.opacity(0.7), label: "Role", value: person.role)
                        }
                    }

                    if !person.notes.isEmpty {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 10) {
                                SectionLabel("Notes")
                                Text(person.notes)
                                    .font(.system(.body, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.85))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }

                    AlarmButton(
                        time: person.displayWakeTime,
                        isScheduling: isScheduling,
                        action: { Task { await schedule() } }
                    )
                    .padding(.top, 4)

                    if let status {
                        Text(status)
                            .font(.system(.footnote, design: .rounded))
                            .foregroundStyle(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                            .transition(.opacity)
                    }

                    if let source = person.source {
                        VStack(alignment: .leading, spacing: 6) {
                            SectionLabel("Source")
                            Text(source)
                                .font(.system(.footnote, design: .rounded))
                                .foregroundStyle(.white.opacity(0.55))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 8)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle(person.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    private func schedule() async {
        isScheduling = true
        defer { isScheduling = false }
        do {
            let scheduledFor = person.displayWakeTime
            try await AlarmService.shared.scheduleWakeAlarm(for: person)
            withAnimation { status = "Alarm set for \(scheduledFor)." }
        } catch {
            withAnimation { status = "Failed: \(error.localizedDescription)" }
        }
    }
}

private struct Hero: View {
    let person: Person

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.moonGold.opacity(0.35), Color.moonGold.opacity(0.05), .clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 110
                        )
                    )
                    .frame(width: 220, height: 220)
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 64, weight: .light))
                    .foregroundStyle(Color.moonGold)
                    .shadow(color: .moonGold.opacity(0.5), radius: 18)
            }

            VStack(spacing: 6) {
                Text(person.displayWakeTime)
                    .font(.system(size: 64, weight: .ultraLight, design: .rounded).monospacedDigit())
                    .foregroundStyle(.white)
                Text("wake up like \(person.name.lowercased())")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
    }
}

private struct DetailRow: View {
    let icon: String
    let iconColor: Color
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(iconColor)
                .frame(width: 24)
            Text(label)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.white.opacity(0.6))
            Spacer()
            Text(value)
                .font(.system(.subheadline, design: .rounded).monospacedDigit())
                .foregroundStyle(.white)
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .padding(.vertical, 10)
    }
}

private struct SectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(.system(.caption2, design: .rounded).weight(.semibold))
            .foregroundStyle(.white.opacity(0.5))
            .textCase(.uppercase)
            .tracking(1.6)
    }
}

private struct AlarmButton: View {
    let time: String
    let isScheduling: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if isScheduling {
                    ProgressView().tint(.black)
                } else {
                    Image(systemName: "alarm.fill")
                }
                Text(isScheduling ? "Scheduling…" : "Set alarm for \(time)")
                    .font(.system(.headline, design: .rounded))
                    .monospacedDigit()
            }
            .foregroundStyle(Color.black.opacity(0.85))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(
                    colors: [.moonGold, Color.moonGold.opacity(0.82)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: Color.moonGold.opacity(0.45), radius: 22, x: 0, y: 8)
        }
        .disabled(isScheduling)
    }
}
