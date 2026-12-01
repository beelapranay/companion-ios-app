import SwiftUI

/// One journal entry in full, with Edit and Delete. Pushed from Home's journal card or the Journal list.
struct EntryDetailView: View {
    let id: UUID

    @Environment(JournalStore.self) private var journal
    @Environment(\.dismiss) private var dismiss
    @State private var editor: JournalEditor?
    @State private var confirmDelete = false

    var body: some View {
        Group {
            if let entry = journal.entry(id) {
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Spacing.large) {
                        HStack(spacing: Theme.Spacing.medium) {
                            EntryMark(entry: entry)
                            Text("\(journalDay(entry.date)) · \(entry.date.formatted(date: .omitted, time: .shortened))")
                                .font(.subheadline)
                                .foregroundStyle(Color(.muted))
                        }
                        Text(entry.displayTitle)
                            .displayTitle()
                            .accessibilityAddTraits(.isHeader)
                        Text(entry.body.isEmpty && entry.kind == .checkIn
                             ? String(localized: "Mood saved without a note.") : entry.body)
                            .font(.body)
                            .lineSpacing(4)
                            .foregroundStyle(entry.body.isEmpty ? Color(.muted) : Color(.ink))
                            .textSelection(.enabled)

                        Button("Edit entry", systemImage: "pencil") { edit(entry) }
                            .buttonStyle(.glass)
                            .padding(.top, Theme.Spacing.small)
                    }
                    .card(padding: Theme.Spacing.section, radius: Theme.Radius.hero)
                    .padding(Theme.Spacing.large)
                    .frame(maxWidth: Theme.readableWidth)
                    .frame(maxWidth: .infinity)
                }
            } else {
                ContentUnavailableView("Entry deleted", systemImage: "checkmark.circle")
            }
        }
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Delete entry", systemImage: "trash", role: .destructive) { confirmDelete = true }
                    .disabled(journal.entry(id) == nil)
            }
        }
        .confirmationDialog("Delete this entry?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete entry", role: .destructive, action: delete)
        } message: {
            Text("It's removed from this phone straight away.")
        }
        .journalEditor($editor)
    }

    private func edit(_ entry: JournalEntry) {
        editor = entry.kind == .checkIn
            ? .checkIn(entry.mood ?? .okay, editing: entry.id)
            : .reflection(editing: entry.id)
    }

    private func delete() {
        journal.delete(id)
        dismiss()
    }
}

#Preview {
    let journal = JournalStore.preview()
    NavigationStack {
        EntryDetailView(id: journal.entries[0].id)
    }
    .environment(journal)
}
