import SwiftUI

/// What a new conversation opens with: the pebbles, a gentle question and a few ways to begin, since a blank page
/// can be hard.
struct ChatEmptyState: View {
    let pick: (String) -> Void

    private static let starters: [LocalizedStringResource] = [
        "I want to vent",
        "Help me untangle a thought",
        "Something good happened",
        "Help me wind down before sleep",
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                PebblePair()
                    .frame(width: 96)

                VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                    Text("What's on your mind?")
                        .displayTitle()
                        .accessibilityAddTraits(.isHeader)
                    Text("You can start anywhere, even mid-thought. Everything stays on this phone.")
                        .foregroundStyle(Color(.muted))
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                    ForEach(Self.starters.indices, id: \.self) { index in
                        let starter = Self.starters[index]
                        Button {
                            pick(String(localized: starter))
                        } label: {
                            Text(starter)
                                .font(.body.weight(.medium))
                                .foregroundStyle(Color(.ink))
                                .padding(.horizontal, Theme.Spacing.large)
                                .padding(.vertical, Theme.Spacing.medium)
                                .frame(minHeight: Theme.minTapTarget)
                                .background(Color(.userBubble).opacity(0.55), in: Self.chip)
                                .overlay { Self.chip.strokeBorder(Color(.line), lineWidth: 1) }
                        }
                        .buttonStyle(.pressable)
                    }
                }
            }
            .padding(Theme.Spacing.section)
            .frame(maxWidth: Theme.readableWidth, alignment: .leading)
            .containerRelativeFrame(.vertical, alignment: .center)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
    }

    /// the mockup's starter shape: round, with one tucked corner like a speech bubble
    private static let chip = UnevenRoundedRectangle(topLeadingRadius: 17, bottomLeadingRadius: 8,
                                                     bottomTrailingRadius: 20, topTrailingRadius: 20)
}

#Preview {
    ChatEmptyState { _ in }
        .background(AppBackground())
}
