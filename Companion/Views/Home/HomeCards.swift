import SwiftUI

/// The navy "Here to listen" card that leads to the chat, with a little speech-bubble-and-pebble drawing.
struct ChatPromoCard: View {
    let talk: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            Label("AI companion", systemImage: "bubble.left")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.white.opacity(0.85))
            VStack(alignment: .leading, spacing: Theme.Spacing.tight) {
                Text("Here to listen")
                    .font(.serif(.title))
                    .tracking(-0.6)
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                Text("A place to talk, whenever you feel like it.")
                    .font(.subheadline)
                    .foregroundStyle(Color.white.opacity(0.88))
                    .frame(maxWidth: 220, alignment: .leading)
            }
            Button(action: talk) {
                Label("Talk it through", systemImage: "bubble.left")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, Theme.Spacing.large)
                    .padding(.vertical, Theme.Spacing.small + 2)
                    .foregroundStyle(Color(.userBubbleText))
                    .background(Color(.userBubble), in: .capsule)
            }
            .buttonStyle(.pressable)
            .padding(.top, Theme.Spacing.tight)
        }
        .padding(Theme.Spacing.section)
        .frame(maxWidth: .infinity, minHeight: 180, alignment: .topLeading)
        .background(alignment: .bottomTrailing) {
            ChatDoodle()
                .frame(width: 84, height: 74)
                .padding(Theme.Spacing.section)
        }
        .background(Color(.brand), in: .rect(cornerRadius: Theme.Radius.hero))
    }
}

/// A speech bubble with three dots, leaning on a periwinkle pebble.
private struct ChatDoodle: View {
    private let bubble = UnevenRoundedRectangle(topLeadingRadius: 28, bottomLeadingRadius: 6,
                                                bottomTrailingRadius: 26, topTrailingRadius: 28)

    var body: some View {
        ZStack(alignment: .topLeading) {
            PebbleMark(pebble: .person)
                .frame(width: 50)
                .rotationEffect(.degrees(14))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            bubble
                .fill(Color(.userBubble))
                .overlay { bubble.strokeBorder(Color(.brand), lineWidth: 3) }
                .frame(width: 64, height: 46)
                .overlay {
                    HStack(spacing: 5) {
                        ForEach(0..<3, id: \.self) { _ in
                            Circle().frame(width: 5, height: 5)
                        }
                    }
                    .foregroundStyle(Color(.brand))
                }
                .rotationEffect(.degrees(-6))
        }
        .rotationEffect(.degrees(-8))
        .accessibilityHidden(true)
    }
}

/// "Your journal": the latest entry as a preview, or an invitation to write the first one.
struct JournalPreviewCard: View {
    let latest: JournalEntry?
    let viewAll: () -> Void
    let write: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            HStack(alignment: .firstTextBaseline) {
                Text("Your journal")
                    .font(.serif(.title2))
                    .foregroundStyle(Color(.ink))
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button("View all", action: viewAll)
                    .font(.subheadline.weight(.semibold))
            }

            if let latest {
                NavigationLink(value: latest.id) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.tight) {
                        Label {
                            Text("\(journalDay(latest.date)) · \(latest.kind == .checkIn ? String(localized: "Check-in") : String(localized: "Reflection"))")
                        } icon: {
                            Image(systemName: latest.kind == .checkIn ? "face.smiling" : "pencil.line")
                        }
                        .font(.footnote)
                        .foregroundStyle(Color(.muted))
                        Text(latest.displayTitle)
                            .font(.serif(.title3))
                            .foregroundStyle(Color(.ink))
                        if !latest.body.isEmpty {
                            Text(latest.body)
                                .font(.subheadline)
                                .foregroundStyle(Color(.muted))
                                .lineLimit(2)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, Theme.Spacing.medium)
                    .overlay(alignment: .top) {
                        Line()
                            .stroke(Color(.line), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                            .frame(height: 1)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.pressable)
            } else {
                Text("What's on your mind today?")
                    .foregroundStyle(Color(.muted))
                Button("Write your first entry", action: write)
                    .font(.subheadline.weight(.semibold))
            }
        }
        .padding(Theme.Spacing.section)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [Color(.surface), Color(.surface), Color(.soft)],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: .rect(cornerRadius: Theme.Radius.hero)
        )
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.hero)
                .strokeBorder(Color(.line), lineWidth: 1)
        }
    }
}

/// A horizontal hairline, for dashed separators.
private struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
    }
}

#Preview {
    NavigationStack {
        VStack(spacing: 16) {
            ChatPromoCard {}
            JournalPreviewCard(latest: JournalSamples.entries()[0], viewAll: {}, write: {})
            JournalPreviewCard(latest: nil, viewAll: {}, write: {})
        }
        .padding()
        .background(AppBackground())
    }
}
