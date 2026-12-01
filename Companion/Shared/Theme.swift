import SwiftUI

/// Stillroom's shared spacing, shapes, type and motion. Colors live in the asset catalog with light and dark
/// variants: Canvas (the paper backdrop), CanvasTint (the hero's blue wash), Surface (cards), Ink and Muted (text),
/// Line and Soft (hairlines and quiet fills), Brand (the companion's navy), Periwinkle (the person's pebble),
/// UserBubble/UserBubbleText, AccentColor, Emergency and LaunchBackground.
///
/// The look is paper and ink: solid cards, serif titles, navy and periwinkle. Liquid Glass is only for the system
/// chrome (tab bar, toolbars) and floating controls such as the composer; content stays solid so it reads clearly.
/// Emergency red is only for real emergency options (crisis screen rows and the crisis card).
enum Theme {
    enum Spacing {
        static let tight: CGFloat = 4
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let section: CGFloat = 24
        static let screen: CGFloat = 32
        /// Keeps bubbles from spanning the full width, so the two sides read as a conversation.
        static let bubbleInset: CGFloat = 48
    }

    enum Radius {
        static let bubble: CGFloat = 22
        static let bubbleTail: CGFloat = 6
        static let card: CGFloat = 22
        static let hero: CGFloat = 26
        static let field: CGFloat = 24
        static let tile: CGFloat = 14
    }

    /// Content stops widening here, so lines stay readable on wide displays such as iPhone Duo's inner screen.
    static let readableWidth: CGFloat = 680
    static let minTapTarget: CGFloat = 44
    static let largeTapTarget: CGFloat = 64
    /// Messages from the same side closer together than this are drawn as one group.
    static let groupingGap: TimeInterval = 5 * 60
    /// A time label appears before a message that follows a pause longer than this.
    static let timestampGap: TimeInterval = 15 * 60

    /// Screen-level changes: pages, sheets of content appearing, new messages.
    static let spring = Animation.spring(duration: 0.5, bounce: 0.2)
    /// Small, immediate feedback: presses, toggles, buttons appearing.
    static let snappy = Animation.snappy(duration: 0.28)
    /// Fades and state changes that shouldn't bounce.
    static let motion = Animation.smooth(duration: 0.4)
}

extension Font {
    /// Stillroom's serif titles (New York), tightened like the mockup's display type.
    static func serif(_ style: Font.TextStyle, weight: Font.Weight = .medium) -> Font {
        .system(style, design: .serif, weight: weight)
    }
}

extension View {
    /// A big serif screen title in ink, as on Home, Journal and the chat's empty state.
    func displayTitle(_ style: Font.TextStyle = .largeTitle) -> some View {
        font(.serif(style))
            .tracking(-0.8)
            .foregroundStyle(Color(.ink))
    }

    /// A solid content card: surface fill, a hairline edge, generous corners.
    func card(padding: CGFloat = Theme.Spacing.large, radius: CGFloat = Theme.Radius.card) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.surface), in: .rect(cornerRadius: radius))
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(Color(.line), lineWidth: 1)
            }
    }
}
