import SwiftUI

@main
struct CompanionApp: App {
    @State private var model = AppModel()
    @State private var journal = JournalStore(url: JournalStore.defaultURL)

    var body: some Scene {
        WindowGroup {
            RootView<AppModel>()
                .environment(model)
                .environment(journal)
                .task { await model.load() }
        }
    }
}
