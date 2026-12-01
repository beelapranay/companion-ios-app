import SwiftUI

/// The Journal tab: "things you've told me" (the memory timeline) at the top, then every check-in and reflection,
/// newest first, grouped by day.
struct JournalView<Model: ChatModel & MemoryProviding>: View {
    @Environment(Model.self) private var model
    @Environment(JournalStore.self) private var journal
    @State private var editor: JournalEditor?
    @State private var showMemory = false

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: Theme.Spacing.medium) {
                    MemoryCard(facts: model.memoryFacts.count, people: peopleCount,
                               isTakingNotes: model.isTakingNotes, open: openMemory)
                        .padding(.bottom, Theme.Spacing.small)

                    if journal.entries.isEmpty {
                        JournalEmptyState(write: writeReflection)
                    } else {
                        ForEach(days) { group in
                            Text(group.day)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color(.muted))
                                .padding(.top, Theme.Spacing.medium)
                                .accessibilityAddTraits(.isHeader)
                            ForEach(group.entries) { entry in
                                NavigationLink(value: entry.id) {
                                    EntryRow(entry: entry)
                                }
                                .buttonStyle(.pressable)
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.large)
                .padding(.bottom, Theme.Spacing.section)
                .frame(maxWidth: Theme.readableWidth)
                .frame(maxWidth: .infinity)
            }
            .background(AppBackground())
            .navigationTitle("Journal")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu("New entry", systemImage: "plus") {
                        Button("Write a reflection", systemImage: "pencil.line", action: writeReflection)
                        Button("Check in", systemImage: "face.smiling", action: checkIn)
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    SupportButton(action: openSupport)
                }
            }
            .navigationDestination(for: UUID.self) { id in
                EntryDetailView(id: id)
            }
            .journalEditor($editor)
            .sheet(isPresented: $showMemory) { MemoryView<Model>() }
        }
    }

    /// how many different people the notes mention (private notes don't count)
    private var peopleCount: Int {
        let people = model.memoryFacts.filter { $0.type == "person" && !$0.sensitive }
        return Set(people.compactMap { PersonName.of($0.text) }).count
    }

    private struct DayGroup: Identifiable {
        let day: String
        var entries: [JournalEntry]
        var id: String { day }
    }

    /// Entries grouped by their day label, keeping newest-first order.
    private var days: [DayGroup] {
        var groups: [DayGroup] = []
        for entry in journal.entries {
            let day = journalDay(entry.date)
            if groups.last?.day == day {
                groups[groups.count - 1].entries.append(entry)
            } else {
                groups.append(DayGroup(day: day, entries: [entry]))
            }
        }
        return groups
    }

    private func writeReflection() {
        editor = .reflection(editing: nil)
    }

    private func checkIn() {
        editor = .checkIn(journal.todayCheckIn?.mood ?? .okay, editing: nil)
    }

    private func openMemory() {
        showMemory = true
    }

    private func openSupport() {
        model.showCrisis = true
    }
}

/// The way into "things you've told me": a navy-edged card with the pebble pair and a plain count.
private struct MemoryCard: View {
    let facts: Int
    let people: Int
    let isTakingNotes: Bool
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            HStack(spacing: Theme.Spacing.large) {
                PebblePair()
                    .frame(width: 58)
                VStack(alignment: .leading, spacing: Theme.Spacing.tight) {
                    Text("Things you've told me")
                        .font(.serif(.title3))
                        .foregroundStyle(Color(.ink))
                    Text(summary)
                        .font(.subheadline)
                        .foregroundStyle(Color(.muted))
                        .contentTransition(.opacity)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(.muted))
                    .accessibilityHidden(true)
            }
            .padding(Theme.Spacing.large)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(colors: [Color(.canvasTint), Color(.surface)], startPoint: .leading,
                               endPoint: .trailing),
                in: .rect(cornerRadius: Theme.Radius.hero)
            )
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.hero)
                    .strokeBorder(Color(.line), lineWidth: 1)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.hero))
        }
        .buttonStyle(.pressable)
        .accessibilityHint("Opens the timeline of people, plans and things on your mind")
    }

    private var summary: String {
        if isTakingNotes { return String(localized: "Noting down your last chat…") }
        if facts == 0 { return String(localized: "Fills in as you talk. Only on this phone.") }
        let notes = facts == 1 ? String(localized: "1 note") : String(localized: "\(facts) notes")
        let names = people == 1 ? String(localized: "1 person") : String(localized: "\(people) people")
        return people > 0
            ? String(localized: "\(notes), \(names) · only on this phone")
            : String(localized: "\(notes) · only on this phone")
    }
}

/// Before the first entry.
private struct JournalEmptyState: View {
    let write: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.large) {
            Image(systemName: "book.closed")
                .font(.largeTitle)
                .foregroundStyle(.tint)
            Text("What's on your mind today?")
                .displayTitle(.title2)
                .multilineTextAlignment(.center)
            Text("Check-ins and reflections you write stay on this phone.")
                .font(.subheadline)
                .foregroundStyle(Color(.muted))
                .multilineTextAlignment(.center)
            Button("Write your first entry", action: write)
                .buttonStyle(.glassProminent)
                .controlSize(.large)
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.section, radius: Theme.Radius.hero)
    }
}

#Preview("Journal") {
    JournalView<PreviewChatModel>()
        .environment(PreviewChatModel())
        .environment(JournalStore.preview())
}

#Preview("Empty") {
    JournalView<PreviewChatModel>()
        .environment(PreviewChatModel(memoryFacts: [], memoryDays: []))
        .environment(JournalStore.preview(empty: true))
}
