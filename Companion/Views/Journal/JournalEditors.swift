import SwiftUI

/// Which journal editor is open, if any. Home and Journal both present editors through `journalEditor(_:)`.
enum JournalEditor: Identifiable, Hashable {
    /// a check-in starting at `mood`; `editing` updates that entry instead of today's
    case checkIn(Mood, editing: UUID?)
    /// a new reflection, or `editing` an existing one
    case reflection(editing: UUID?)

    var id: Self { self }
}

extension View {
    /// Presents the check-in or reflection editor for `editor` as a sheet.
    func journalEditor(_ editor: Binding<JournalEditor?>) -> some View {
        sheet(item: editor) { editor in
            switch editor {
            case .checkIn(let mood, let id):
                CheckInEditor(initialMood: mood, editing: id)
            case .reflection(let id):
                ReflectionEditor(editing: id)
            }
        }
    }
}

/// "Mood check-in": the five faces and an optional note. Saving updates today's check-in if there is one, so a
/// day has one mood unless the person edits an older entry.
struct CheckInEditor: View {
    let initialMood: Mood
    let editing: UUID?

    @Environment(JournalStore.self) private var journal
    @Environment(\.dismiss) private var dismiss
    @State private var mood: Mood = .okay
    @State private var note = ""
    @State private var loaded = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.tight) {
                        Text("How are you feeling?")
                            .displayTitle(.title)
                            .accessibilityAddTraits(.isHeader)
                        Text("There's room for any answer.")
                            .foregroundStyle(Color(.muted))
                    }

                    VStack(alignment: .leading, spacing: Theme.Spacing.large) {
                        MoodPicker(selection: mood) { mood = $0 }

                        VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                            Text("Want to say more? \(Text("(optional)").foregroundStyle(Color(.muted)))")
                                .font(.subheadline.weight(.medium))
                            TextField("A few words, if you like.", text: $note, axis: .vertical)
                                .lineLimit(4...10)
                                .padding(Theme.Spacing.medium)
                                .background(Color(.canvas), in: .rect(cornerRadius: Theme.Radius.tile))
                        }
                    }
                    .card()
                }
                .padding(Theme.Spacing.large)
                .frame(maxWidth: Theme.readableWidth)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(AppBackground())
            .navigationTitle("Mood check-in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel, action: close)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark", action: save)
                        .labelStyle(.titleOnly)
                }
            }
        }
        .onAppear(perform: load)
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        mood = initialMood
        let existing = editing.flatMap { journal.entry($0) } ?? (editing == nil ? journal.todayCheckIn : nil)
        note = existing?.body ?? ""
    }

    private func save() {
        journal.saveCheckIn(id: editing, mood: mood, note: note)
        dismiss()
    }

    private func close() {
        dismiss()
    }
}

/// A written reflection: an optional title and the text. Save waits for a few words.
struct ReflectionEditor: View {
    let editing: UUID?

    @Environment(JournalStore.self) private var journal
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var text = ""
    @State private var loaded = false
    @FocusState private var focus: Field?

    private enum Field { case title, text }

    private var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.large) {
                    TextField("Give this moment a name", text: $title)
                        .font(.serif(.title2))
                        .focused($focus, equals: .title)
                        .submitLabel(.next)
                        .onSubmit { focus = .text }

                    Divider().overlay(Color(.line))

                    TextField("What's on your mind today?", text: $text, axis: .vertical)
                        .lineLimit(12...)
                        .focused($focus, equals: .text)
                }
                .card()
                .padding(Theme.Spacing.large)
                .frame(maxWidth: Theme.readableWidth)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(AppBackground())
            .navigationTitle(editing == nil ? "New reflection" : "Edit reflection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel, action: close)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark", action: save)
                        .labelStyle(.titleOnly)
                        .disabled(!canSave)
                }
            }
        }
        .onAppear(perform: load)
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        if let editing, let entry = journal.entry(editing) {
            title = entry.title
            text = entry.body
        }
        focus = editing == nil ? .text : nil
    }

    private func save() {
        guard canSave else { return }
        journal.saveReflection(id: editing, title: title, body: text)
        dismiss()
    }

    private func close() {
        dismiss()
    }
}

#Preview("Check-in") {
    CheckInEditor(initialMood: .good, editing: nil)
        .environment(JournalStore.preview())
}

#Preview("Reflection") {
    ReflectionEditor(editing: nil)
        .environment(JournalStore.preview())
}
