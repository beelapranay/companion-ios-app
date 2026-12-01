import SwiftUI

/// The four places in Stillroom.
enum AppTab: Hashable {
    case home, chat, journal, account
}

/// The app once it's ready: Home, Chat, Journal and Account in the system's glass tab bar. Every tab's toolbar has
/// the Support button, and the crisis screen is presented here, above all tabs, whenever the model asks for it
/// (a crisis-rated message, "I'm not safe") or Support is tapped anywhere.
struct MainTabs<Model: ChatModel & MemoryProviding>: View {
    @Environment(Model.self) private var model
    @State private var tab = AppTab.home

    var body: some View {
        @Bindable var model = model
        TabView(selection: $tab) {
            Tab("Home", systemImage: "house", value: AppTab.home) {
                HomeView<Model>(openTab: open)
            }
            Tab("Chat", systemImage: "bubble.left.and.bubble.right", value: AppTab.chat) {
                ChatView<Model>()
            }
            Tab("Journal", systemImage: "book.closed", value: AppTab.journal) {
                JournalView<Model>()
            }
            Tab("Account", systemImage: "person.crop.circle", value: AppTab.account) {
                AccountView<Model>()
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .sheet(isPresented: $model.showCrisis) { CrisisView() }
    }

    private func open(_ tab: AppTab) {
        self.tab = tab
    }
}

/// The always-there Support button, spelled out with its icon so it's never a guess.
struct SupportButton: View {
    let action: () -> Void

    var body: some View {
        Button("Support", systemImage: "heart.text.square", action: action)
            .labelStyle(.titleAndIcon)
            .accessibilityLabel("Crisis support")
    }
}

#Preview {
    MainTabs<PreviewChatModel>()
        .environment(PreviewChatModel.demo("conversation"))
        .environment(JournalStore.preview())
}
