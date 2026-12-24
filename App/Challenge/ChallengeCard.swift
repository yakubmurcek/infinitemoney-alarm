import SwiftUI

/// The challenge on the main screen: an invitation, today's state, or, while
/// the window is open, the way to the tap.
struct ChallengeCard: View {
    let store: ChallengeStore
    let now: Date
    let action: () -> Void

    private var isOpen: Bool { store.dayToTap(at: now) != nil }

    private var title: String {
        guard store.challenge != nil else { return "Bet a friend you'll wake up" }
        return isOpen ? "Tap in now" : "Wake-up challenge"
    }

    private var line: String {
        guard let challenge = store.challenge, let me = store.me else { return "7 mornings. Miss one and they all see it." }
        if isOpen { return "Your friends are watching." }
        if challenge.isOver(at: now, in: me.timeZone) { return "Finished. See who owes what." }
        return ChallengeText.status(challenge, me: me, now: now)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: isOpen ? "hand.tap.fill" : "person.2.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color.accentPeach)
                    .frame(width: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.body.weight(.semibold)).foregroundStyle(.white)
                    Text(line)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 6)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.white.opacity(0.4))
            }
            .padding(16)
            .glassSurface(cornerRadius: 20)
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.accentPeach.opacity(isOpen ? 0.9 : 0), lineWidth: 1.5))
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier("challengeCard")
    }
}
