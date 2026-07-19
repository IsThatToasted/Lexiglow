import SwiftUI

@main
struct LexiGlowApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var store = WordStore()
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(store).tint(.indigo)
                .onOpenURL { store.handle(url: $0) }
        }
    }
}
