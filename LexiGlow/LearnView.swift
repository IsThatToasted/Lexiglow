import SwiftUI

struct LearnView: View {
    @EnvironmentObject var store: WordStore
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("English that fits your life").font(.largeTitle.bold())
                    Text(store.learnerProfile.isSpanishSupported ? "Tu nivel, edad, metas e intereses cambian lo que practicas." : "Your level, age, goals and interests shape what you practice.").foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading)
                NavigationLink { LearningPathView() } label: { FeatureCard(title: "Your learning path", subtitle: "A structured route from \(store.learnerProfile.startingLevel.rawValue) upward", icon: "point.3.connected.trianglepath.dotted") }
                if store.learnerProfile.conversationPracticeEnabled {
                    NavigationLink { ConversationPracticeView() } label: { FeatureCard(title: "Conversation coach", subtitle: "Guided real-life dialogues with speaking practice", icon: "bubble.left.and.bubble.right.fill") }
                }
                NavigationLink { PracticeHubView() } label: { FeatureCard(title: "Skill practice", subtitle: "Vocabulary, listening, grammar, spelling and writing", icon: "brain") }
                NavigationLink { PlacementQuizView() } label: { FeatureCard(title: "Placement check", subtitle: "Recheck your current English level anytime", icon: "scope") }
                NavigationLink { ProgressViewScreen() } label: { FeatureCard(title: "Progress & achievements", subtitle: "XP, mastery, completed lessons and path progress", icon: "chart.line.uptrend.xyaxis") }
            }.padding()
        }.navigationTitle("Learn")
    }
}

struct FeatureCard: View {
    let title: String
    let subtitle: String
    let icon: String
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.title2).frame(width: 44, height: 44).background(.indigo.opacity(0.12), in: Circle())
            VStack(alignment: .leading, spacing: 4) { Text(title).font(.headline); Text(subtitle).font(.subheadline).foregroundStyle(.secondary) }
            Spacer(); Image(systemName: "chevron.right").foregroundStyle(.tertiary)
        }.padding().background(.background, in: RoundedRectangle(cornerRadius: 19)).shadow(color: .black.opacity(0.06), radius: 10, y: 4)
    }
}
