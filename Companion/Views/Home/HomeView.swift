import SwiftUI

/// Home: a greeting, the mood check-in, the way into the chat, and the latest journal entry.
struct HomeView<Model: ChatModel & MemoryProviding>: View {
    let openTab: (AppTab) -> Void

    @Environment(Model.self) private var model
    @Environment(JournalStore.self) private var journal
    @AppStorage(StorageKey.displayName) private var name = ""
    @State private var editor: JournalEditor?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.large) {
                    greeting

                    MoodHeroCard(
                        today: journal.todayCheckIn,
                        checkIn: checkIn,
                        edit: edit,
                        talk: talk,
                        openSupport: openSupport
                    )

                    ChatPromoCard(talk: talk)

                    JournalPreviewCard(latest: journal.entries.first, viewAll: viewJournal, write: write)
                }
                .padding(.horizontal, Theme.Spacing.large)
                .padding(.bottom, Theme.Spacing.section)
                .frame(maxWidth: Theme.readableWidth)
                .frame(maxWidth: .infinity)
            }
            .background(AppBackground())
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Wordmark()
                }
                .sharedBackgroundVisibility(.hidden)
                ToolbarItem(placement: .primaryAction) {
                    SupportButton(action: openSupport)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: UUID.self) { id in
                EntryDetailView(id: id)
            }
            .journalEditor($editor)
        }
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(name.isEmpty ? String(localized: "Welcome to Stillroom.") : String(localized: "Welcome back, \(name)."))
                .font(.body.weight(.medium))
                .foregroundStyle(Color(.ink))
            Label {
                Text(Date.now, format: .dateTime.weekday(.wide).month(.wide).day())
            } icon: {
                Image(systemName: "calendar")
            }
            .font(.subheadline)
            .foregroundStyle(Color(.muted))
        }
        .padding(.top, Theme.Spacing.small)
    }

    private func checkIn(_ mood: Mood) {
        editor = .checkIn(mood, editing: nil)
    }

    private func edit(_ entry: JournalEntry) {
        editor = .checkIn(entry.mood ?? .okay, editing: entry.id)
    }

    private func write() {
        editor = .reflection(editing: nil)
    }

    private func talk() {
        openTab(.chat)
    }

    private func viewJournal() {
        openTab(.journal)
    }

    private func openSupport() {
        model.showCrisis = true
    }
}

#Preview {
    HomeView<PreviewChatModel>(openTab: { _ in })
        .environment(PreviewChatModel())
        .environment(JournalStore.preview())
}
