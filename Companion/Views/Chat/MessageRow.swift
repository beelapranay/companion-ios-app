import SwiftUI

/// One conversation entry: a user bubble on the trailing side, a reply (with its check-in, if any) on the leading
/// side, or the crisis card at full width. The first message of a group is labelled with its speaker's pebble:
/// "You" or "Stillroom · AI".
struct MessageRow: View {
    let message: ChatMessage
    var joinsPrevious = false
    let answerCheckIn: (UUID, Bool) -> Void
    let openSupport: () -> Void

    var body: some View {
        switch message.role {
        case .user:
            VStack(alignment: .trailing, spacing: Theme.Spacing.tight + 2) {
                if !joinsPrevious {
                    SpeakerLabel(isUser: true)
                }
                MessageBubble(text: message.text, isUser: true, joinsPrevious: joinsPrevious)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.leading, Theme.Spacing.bubbleInset)
        case .assistant:
            VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                if !joinsPrevious {
                    SpeakerLabel(isUser: false)
                }
                if message.isStreaming && message.text.isEmpty {
                    TypingIndicator()
                } else {
                    ReplyBubbles(text: message.text, joinsPrevious: joinsPrevious)
                }
                if message.checkIn != .none {
                    CheckInCard(state: message.checkIn, answer: answer)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.trailing, Theme.Spacing.bubbleInset)
        case .crisisCard:
            CrisisCard(action: openSupport)
        }
    }

    private func answer(safe: Bool) {
        answerCheckIn(message.id, safe)
    }
}

/// "You" with the person's pebble after it, or the companion's pebble and "Stillroom · AI".
private struct SpeakerLabel: View {
    let isUser: Bool
    @ScaledMetric(relativeTo: .caption) private var pebble = 15.0

    var body: some View {
        HStack(spacing: Theme.Spacing.tight + 2) {
            if isUser {
                Text("You")
                PebbleMark(pebble: .person)
                    .frame(height: pebble)
            } else {
                PebbleMark(pebble: .companion)
                    .frame(height: pebble)
                Text("Stillroom · AI")
            }
        }
        .font(.caption)
        .foregroundStyle(Color(.muted))
        .accessibilityHidden(true)
    }
}
