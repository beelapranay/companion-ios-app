import SwiftUI

/// A chat bubble, as in the Stillroom mockup: white text on the companion's navy for replies, ink on soft
/// periwinkle for the person. Bubbles are content, so they stay solid rather than glass. The bottom corner on the
/// speaker's side is tucked in as a small tail, and a message that continues a group tucks in its top corner on
/// that side too.
struct MessageBubble: View {
    let text: String
    let isUser: Bool
    var joinsPrevious = false

    var body: some View {
        Text(text)
            .textSelection(.enabled)
            .foregroundStyle(isUser ? Color(.userBubbleText) : .white)
            .padding(.horizontal, Theme.Spacing.large)
            .padding(.vertical, Theme.Spacing.medium)
            .background(isUser ? Color(.userBubble) : Color(.brand), in: shape)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(isUser ? Text("You: \(text)") : Text("Stillroom: \(text)"))
    }

    private var shape: UnevenRoundedRectangle {
        let round = Theme.Radius.bubble
        let tucked = Theme.Radius.bubbleTail
        let top = joinsPrevious ? tucked : round
        return isUser
            ? UnevenRoundedRectangle(topLeadingRadius: round, bottomLeadingRadius: round,
                                     bottomTrailingRadius: tucked, topTrailingRadius: top)
            : UnevenRoundedRectangle(topLeadingRadius: top, bottomLeadingRadius: tucked,
                                     bottomTrailingRadius: round, topTrailingRadius: round)
    }
}

#Preview {
    VStack(spacing: 8) {
        MessageBubble(text: "I couldn't sleep again last night.", isUser: true)
        MessageBubble(text: "that sounds exhausting", isUser: false)
    }
    .padding()
    .background(AppBackground())
}
