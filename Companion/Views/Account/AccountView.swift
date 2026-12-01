import SwiftUI
import UIKit

/// Account: the person's name, a daily check-in reminder, appearance, memory, privacy and data, and support.
/// Everything here is stored on this phone.
struct AccountView<Model: ChatModel & MemoryProviding>: View {
    @Environment(Model.self) private var model
    @Environment(JournalStore.self) private var journal
    @AppStorage(StorageKey.displayName) private var name = ""
    @AppStorage(StorageKey.appearance) private var appearance = Appearance.system
    @AppStorage(StorageKey.reminders) private var reminders = false
    @AppStorage(StorageKey.reminderMinutes) private var reminderMinutes = 19 * 60

    @State private var editingName = false
    @State private var draftName = ""
    @State private var notificationsOff = false
    @State private var confirmDelete = false
    @State private var sheet: AccountSheet?

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            List {
                Section("Profile") {
                    Button(action: editName) {
                        HStack(spacing: Theme.Spacing.medium) {
                            PebbleMark(pebble: .person)
                                .frame(width: 30, height: 30)
                                .padding(Theme.Spacing.small)
                                .background(Color(.soft), in: .circle)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(name.isEmpty ? String(localized: "Your name") : name)
                                    .font(.headline)
                                    .foregroundStyle(Color(.ink))
                                Text("What Stillroom calls you")
                                    .font(.footnote)
                                    .foregroundStyle(Color(.muted))
                            }
                            Spacer()
                            Text("Edit")
                                .foregroundStyle(.tint)
                        }
                    }
                }

                Section {
                    Toggle(isOn: remindersBinding) {
                        Label("Check-in reminders", systemImage: "bell")
                    }
                    if reminders {
                        DatePicker(selection: reminderTime, displayedComponents: .hourAndMinute) {
                            Label("Preferred time", systemImage: "clock")
                        }
                    }
                } header: {
                    Text("Reminders")
                } footer: {
                    Text("One quiet notification a day, if you'd like it. No streaks, no badges.")
                }

                Section("Appearance") {
                    Picker(selection: $appearance) {
                        ForEach(Appearance.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    } label: {
                        Label("Color theme", systemImage: "moon")
                    }
                }

                Section {
                    Toggle(isOn: $model.rememberEnabled) {
                        Label("Remember things", systemImage: "point.3.connected.trianglepath.dotted")
                    }
                    row("Things you've told me", systemImage: "calendar.day.timeline.left") { sheet = .memory }
                } header: {
                    Text("Memory")
                } footer: {
                    Text("After a chat, Stillroom notes people, plans and what's on your mind, so it can keep up. You can edit or delete any note.")
                }

                Section("Privacy and data") {
                    row("Where my data lives", systemImage: "lock") { sheet = .privacy }
                    ShareLink(item: JournalExport(entries: journal.entries, date: .now),
                              preview: SharePreview("Stillroom entries")) {
                        Label("Export my entries", systemImage: "square.and.arrow.up")
                    }
                    .disabled(journal.entries.isEmpty)
                    Button(role: .destructive) {
                        confirmDelete = true
                    } label: {
                        Label("Delete all my data", systemImage: "trash")
                    }
                }

                Section("Support") {
                    row("Crisis support", systemImage: "heart.text.square", action: openSupport)
                    row("Help with Stillroom", systemImage: "questionmark.circle") { sheet = .help }
                    row("About Stillroom", systemImage: "info.circle") { sheet = .about }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppBackground())
            .navigationTitle("Account")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    SupportButton(action: openSupport)
                }
            }
            .alert("Your name", isPresented: $editingName) {
                TextField("Name", text: $draftName)
                    .textContentType(.givenName)
                Button("Cancel", role: .cancel) {}
                Button("Save", action: saveName)
            } message: {
                Text("Only used for your greeting on Home.")
            }
            .alert("Notifications are off", isPresented: $notificationsOff) {
                Button("Open Settings", action: openSettings)
                Button("Not now", role: .cancel) {}
            } message: {
                Text("To get a check-in reminder, allow notifications for Stillroom in Settings.")
            }
            .confirmationDialog("Delete all your data?", isPresented: $confirmDelete, titleVisibility: .visible) {
                Button("Delete all my data", role: .destructive, action: deleteEverything)
            } message: {
                Text("This permanently removes your journal, check-ins, memory notes and preferences from this phone. You can export your entries first.")
            }
            .sheet(item: $sheet) { sheet in
                switch sheet {
                case .memory: MemoryView<Model>()
                case .privacy: PrivacyView()
                case .help: HelpView()
                case .about: AboutView()
                }
            }
        }
    }

    private func row(_ title: LocalizedStringResource, systemImage: String,
                     action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Label {
                    Text(title).foregroundStyle(Color(.ink))
                } icon: {
                    Image(systemName: systemImage)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
        }
    }

    // MARK: reminders

    private var remindersBinding: Binding<Bool> {
        Binding {
            reminders
        } set: { on in
            reminders = on
            if on {
                Task { await schedule() }
            } else {
                CheckInReminder.disable()
            }
        }
    }

    private var reminderTime: Binding<Date> {
        Binding {
            Date.today(atMinutes: reminderMinutes)
        } set: { date in
            reminderMinutes = date.minutesAfterMidnight
            Task { await schedule() }
        }
    }

    private func schedule() async {
        guard reminders else { return }
        let scheduled = await CheckInReminder.enable(atMinutes: reminderMinutes)
        if !scheduled {
            reminders = false
            notificationsOff = true
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    // MARK: actions

    private func editName() {
        draftName = name
        editingName = true
    }

    private func saveName() {
        name = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func openSupport() {
        model.showCrisis = true
    }

    private func deleteEverything() {
        journal.wipe()
        model.wipeMemory()
        name = ""
        reminders = false
        CheckInReminder.disable()
        appearance = .system
    }
}

private enum AccountSheet: Identifiable {
    case memory, privacy, help, about
    var id: Self { self }
}

#Preview {
    AccountView<PreviewChatModel>()
        .environment(PreviewChatModel())
        .environment(JournalStore.preview())
}
