import SwiftUI

/// Home's main card: "How are you feeling?" over still water and the pebbles, then the five moods. Once today has a
/// check-in, the moods give way to what was saved, with Edit. A rough day gets a gentle line offering the chat and
/// Support; it isn't an alarm.
struct MoodHeroCard: View {
    let today: JournalEntry?
    let checkIn: (Mood) -> Void
    let edit: (JournalEntry) -> Void
    let talk: () -> Void
    let openSupport: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            hero
            Divider().overlay(Color(.line))
            band
                .padding(Theme.Spacing.medium)
                .background(Color(.surface))
        }
        .clipShape(.rect(cornerRadius: Theme.Radius.hero))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.hero)
                .strokeBorder(Color(.line), lineWidth: 1)
        }
        .animation(Theme.spring, value: today)
    }

    private var hero: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [Color(.canvasTint).opacity(0.55), Color(.canvasTint)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)

            GeometryReader { proxy in
                ZStack(alignment: .bottom) {
                    StillWater()
                    PebblePair()
                        .frame(width: proxy.size.width * 0.34)
                        .padding(.bottom, proxy.size.height * 0.24)
                }
                .frame(width: proxy.size.width * 0.5, height: proxy.size.height * 0.86)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                Text("How are\nyou feeling?")
                    .font(.serif(.largeTitle))
                    .tracking(-1)
                    .foregroundStyle(Color(.ink))
                    .accessibilityAddTraits(.isHeader)
                Text("There's room for any answer.")
                    .font(.subheadline)
                    .foregroundStyle(Color(.muted))
            }
            .frame(maxWidth: 230, alignment: .leading)
            .padding(Theme.Spacing.section)
        }
        .frame(minHeight: 200)
    }

    @ViewBuilder
    private var band: some View {
        if let today, let mood = today.mood {
            VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
                HStack(spacing: Theme.Spacing.medium) {
                    MoodFace(mood: mood)
                        .frame(width: 40, height: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(mood.name)
                            .font(.headline)
                            .foregroundStyle(Color(.ink))
                        Text("Checked in today · \(today.date.formatted(date: .omitted, time: .shortened))")
                            .font(.footnote)
                            .foregroundStyle(Color(.muted))
                    }
                    Spacer(minLength: 0)
                    Button("Edit") { edit(today) }
                        .buttonStyle(.glass)
                }
                if mood == .rough {
                    RoughDayNote(talk: talk, openSupport: openSupport)
                        .transition(.opacity)
                }
            }
            .transition(.opacity.combined(with: .scale(scale: 0.97)))
        } else {
            MoodPicker(selection: nil, pick: checkIn)
                .transition(.opacity)
        }
    }
}

/// Under a rough check-in: two easy ways forward, in the app's calm colors.
private struct RoughDayNote: View {
    let talk: () -> Void
    let openSupport: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.small) {
            Text("Rough days happen. If you'd like to talk it through, I'm here, and support is always one tap away.")
                .font(.subheadline)
                .foregroundStyle(Color(.muted))
            HStack(spacing: Theme.Spacing.small) {
                Button("Talk it through", systemImage: "bubble.left", action: talk)
                    .buttonStyle(.glassProminent)
                SupportButton(action: openSupport)
                    .buttonStyle(.glass)
            }
            .controlSize(.small)
        }
        .padding(Theme.Spacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.soft), in: .rect(cornerRadius: Theme.Radius.tile))
    }
}

#Preview("Not checked in") {
    MoodHeroCard(today: nil, checkIn: { _ in }, edit: { _ in }, talk: {}, openSupport: {})
        .padding()
        .background(AppBackground())
}

#Preview("Rough day") {
    MoodHeroCard(today: JournalEntry(kind: .checkIn, mood: .rough), checkIn: { _ in }, edit: { _ in },
                 talk: {}, openSupport: {})
        .padding()
        .background(AppBackground())
}
