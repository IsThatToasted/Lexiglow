import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: WordStore

    var body: some View {
        Group {
            if store.hasCompletedOnboarding {
                mainTabs
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                OnboardingView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: store.hasCompletedOnboarding)
    }

    private var mainTabs: some View {
        TabView(selection: $store.selectedTab) {
            NavigationStack { HomeView() }.tabItem { Label("Today", systemImage: "sparkles") }.tag(0)
            NavigationStack { ReviewView() }.tabItem { Label("Review", systemImage: "brain.head.profile") }.tag(1)
            NavigationStack { ReaderView() }.tabItem { Label("Reader", systemImage: "waveform") }.tag(2)
            NavigationStack { LibraryView() }.tabItem { Label("Library", systemImage: "books.vertical") }.tag(3)
            NavigationStack { SettingsView() }.tabItem { Label("Settings", systemImage: "gearshape") }.tag(4)
        }
    }
}
