import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: WordStore
    var body: some View {
        Group {
            if store.hasCompletedOnboarding { mainTabs.transition(.opacity.combined(with: .scale(scale: 0.98))) }
            else { OnboardingView().transition(.opacity) }
        }
        .animation(.easeInOut(duration: 0.35), value: store.hasCompletedOnboarding)
        .onReceive(NotificationCenter.default.publisher(for: .openLexiGlowWord)) { note in
            if let term = note.object as? String { store.openWord(term: term) }
        }
        .sheet(item: $store.presentedWord) { word in NavigationStack { WordDetailView(word: word) } }
    }

    private var mainTabs: some View {
        TabView(selection: $store.selectedTab) {
            NavigationStack { HomeView() }.tabItem { Label("Today", systemImage: "sparkles") }.tag(0)
            NavigationStack { LearningPathView() }.tabItem { Label("Path", systemImage: "point.3.connected.trianglepath.dotted") }.tag(1)
            NavigationStack { PracticeHubView() }.tabItem { Label("Practice", systemImage: "bubble.left.and.bubble.right.fill") }.tag(2)
            NavigationStack { ReaderView() }.tabItem { Label("Reader", systemImage: "waveform") }.tag(3)
            NavigationStack { LibraryView() }.tabItem { Label("Words", systemImage: "books.vertical") }.tag(4)
        }
    }
}
