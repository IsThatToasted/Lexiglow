import SwiftUI
import UserNotifications

@main
struct LexiGlowApp: App {
    @StateObject private var store = WordStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(.indigo)
                .onOpenURL { url in store.handle(url: url) }
        }
    }
}
