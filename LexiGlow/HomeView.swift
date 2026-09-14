import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: WordStore

    var body: some View {
        ZStack {
            GradientBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(greeting).font(.subheadline).foregroundStyle(.secondary)
                            Text(store.learnerProfile.greetingName.isEmpty ? "Ready for English?" : "Ready, \(store.learnerProfile.greetingName)?").font(.largeTitle.bold())
                            if store.learnerProfile.isSpanishSupported { Text("Un poco cada día suma mucho.").font(.subheadline).foregroundStyle(.secondary) }
                        }
                        Spacer()
                        ZStack { Circle().fill(.orange.opacity(0.18)); Text("🔥\(store.streak)").font(.headline) }.frame(width: 58, height: 58)
                    }

                    pathCard
                    todaySessionCard
                    WordCard(word: store.currentWord)

                    HStack(spacing: 12) {
                        Button { store.selectedTab = 1 } label: {
                            Label("Continue path", systemImage: "arrow.right.circle.fill").frame(maxWidth: .infinity).padding(.vertical, 12).font(.headline)
                        }.buttonStyle(.borderedProminent).buttonBorderShape(.roundedRectangle(radius: 18))
                        Button { store.selectedTab = 2 } label: {
                            Image(systemName: "bubble.left.and.bubble.right.fill").frame(width: 44, height: 44)
                        }.buttonStyle(.bordered).buttonBorderShape(.roundedRectangle(radius: 16))
                    }

                    HStack {
                        StatTile(title: "Reviewed today", value: "\(store.reviewedToday)/\(store.dailyGoal)", icon: "checkmark.circle")
                        StatTile(title: "Lessons", value: "\(store.completedLessonIDs.count)", icon: "graduationcap")
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Built around you").font(.title2.bold())
                        Label("\(store.learnerProfile.ageRange.title) content style", systemImage: "person.fill")
                        Label(store.learnerProfile.goals.prefix(2).map(\.title).joined(separator: " · "), systemImage: "scope")
                        Label(store.learnerProfile.interests.prefix(3).map(\.title).joined(separator: " · "), systemImage: "heart.fill")
                    }.font(.subheadline).padding().background(.teal.opacity(0.08), in: RoundedRectangle(cornerRadius: 20))
                }.padding()
            }
        }.navigationTitle("LexiGlow").navigationBarTitleDisplayMode(.inline).toolbar { NavigationLink { SettingsView() } label: { Image(systemName: "gearshape.fill") } }
    }

    private var pathCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("YOUR ENGLISH PATH", systemImage: "point.3.connected.trianglepath.dotted").font(.caption.bold()).tracking(1).foregroundStyle(.indigo)
                Spacer()
                Text(store.learnerProfile.startingLevel.rawValue).font(.caption.bold()).padding(.horizontal, 10).padding(.vertical, 6).background(.white.opacity(0.7), in: Capsule())
            }
            Text(store.learnerProfile.isSpanishSupported ? "De \(store.learnerProfile.startingLevel.spanishName) hacia conversaciones reales" : "From \(store.learnerProfile.startingLevel.name) toward real conversation").font(.title3.bold())
            ProgressView(value: store.pathProgress).tint(.teal)
            HStack { Text("\(Int(store.pathProgress * 100))% path complete"); Spacer(); Text(store.learnerProfile.dailySessionLabel) }.font(.caption.bold()).foregroundStyle(.secondary)
        }.padding(20).background(LinearGradient(colors: [.teal.opacity(0.17), .indigo.opacity(0.10)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 25))
    }

    private var todaySessionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack { Text("Today's session").font(.title2.bold()); Spacer(); Text("~\(store.learnerProfile.studyMinutesPerDay) min").font(.caption.bold()).foregroundStyle(.secondary) }
            sessionRow("bubble.left.and.bubble.right.fill", "Conversation", store.learnerProfile.conversationPracticeEnabled ? "1 real-life dialogue" : "Optional")
            sessionRow("ear.fill", "Listening + pronunciation", "Short sound practice")
            sessionRow("text.book.closed.fill", "Vocabulary", "\(store.learningPlan.dailyNewWords) new + smart review")
        }.padding().background(.background, in: RoundedRectangle(cornerRadius: 22)).shadow(color: .black.opacity(0.05), radius: 10, y: 4)
    }

    private func sessionRow(_ icon: String, _ title: String, _ detail: String) -> some View {
        HStack(spacing: 12) { Image(systemName: icon).foregroundStyle(.indigo).frame(width: 28); Text(title).font(.subheadline.bold()); Spacer(); Text(detail).font(.caption).foregroundStyle(.secondary) }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        if store.learnerProfile.isSpanishSupported {
            if hour < 12 { return "Good morning · Buenos días" }
            if hour < 18 { return "Good afternoon · Buenas tardes" }
            return "Good evening · Buenas noches"
        }
        if hour < 12 { return "Good morning" }
        if hour < 18 { return "Good afternoon" }
        return "Good evening"
    }
}
