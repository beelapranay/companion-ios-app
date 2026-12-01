import SwiftUI

/// "Where my data lives": a plain account of what is stored and where.
struct PrivacyView: View {
    @Environment(\.dismiss) private var dismiss

    private let points: [(String, LocalizedStringResource)] = [
        ("iphone", "Stillroom's chat runs entirely on this iPhone. Your messages never go to a server."),
        ("lock", "Your journal, check-ins and memory notes are stored only on this phone, and encrypted whenever it's locked."),
        ("square.and.arrow.up", "Nothing leaves the phone unless you export or share it yourself."),
        ("trash", "You can delete any entry or note, or everything at once in Account. Deleting the app deletes it all."),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.large) {
                    ForEach(points.indices, id: \.self) { index in
                        Label {
                            Text(points[index].1)
                                .foregroundStyle(Color(.ink))
                        } icon: {
                            Image(systemName: points[index].0)
                                .foregroundStyle(.tint)
                        }
                    }
                }
                .card(padding: Theme.Spacing.section, radius: Theme.Radius.hero)
                .padding(Theme.Spacing.large)
                .frame(maxWidth: Theme.readableWidth)
                .frame(maxWidth: .infinity)
            }
            .background(AppBackground())
            .navigationTitle("Where my data lives")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", role: .close) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// "Help with Stillroom": short answers to the common questions.
struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    private let questions: [(LocalizedStringResource, LocalizedStringResource)] = [
        ("How do I edit a check-in?",
         "Tap Edit on Home for today's mood. For an earlier one, open it in Journal and choose Edit entry."),
        ("How does the chat work?",
         "A small language model runs on this iPhone and replies as a supportive friend. It can make mistakes and isn't a therapist. If you're ever not safe, tap Support."),
        ("What are \"things you've told me\"?",
         "After a chat, Stillroom notes people, plans and what's on your mind so it can keep up. Private topics stay hidden until you tap to show them. You can edit or delete any note, or turn Remember things off in Account."),
        ("Can I take my entries with me?",
         "Choose Export my entries in Account to save your journal and check-ins as a file."),
    ]

    var body: some View {
        NavigationStack {
            List {
                ForEach(questions.indices, id: \.self) { index in
                    DisclosureGroup {
                        Text(questions[index].1)
                            .foregroundStyle(Color(.muted))
                    } label: {
                        Text(questions[index].0)
                            .font(.headline)
                            .foregroundStyle(Color(.ink))
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppBackground())
            .navigationTitle("Help with Stillroom")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", role: .close) { dismiss() }
                }
            }
        }
    }
}

#Preview("Privacy") {
    PrivacyView()
}

#Preview("Help") {
    HelpView()
}
