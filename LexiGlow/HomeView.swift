import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: WordStore

    var body: some View {
        ZStack {
            GradientBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(greeting).font(.subheadline).foregroundStyle(.secondary)
                            Text("Your daily glow").font(.largeTitle.bold())
                        }
                        Spacer()
                        ZStack { Circle().fill(.orange.opacity(0.18)); Text("🔥\(store.streak)").font(.headline) }.frame(width: 58, height: 58)
                    }

                    smartPlanCard
                    WordCard(word: store.currentWord)

                    Button { store.selectedTab = 2 } label: {
                        Label("Start quick review", systemImage: "bolt.fill").frame(maxWidth: .infinity).padding().font(.headline)
                    }.buttonStyle(.borderedProminent).buttonBorderShape(.roundedRectangle(radius: 18))

                    HStack {
                        StatTile(title: "Reviewed today", value: "\(store.reviewedToday)/\(store.dailyGoal)", icon: "checkmark.circle")
                        StatTile(title: "Mastered", value: "\(store.masteredCount)", icon: "graduationcap")
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("How your plan adapts").font(.title2.bold())
                        Text("Words you miss return sooner. Words you know well gradually move farther apart, while your weekly goal controls how many new words enter the rotation.")
                            .foregroundStyle(.secondary)
                    }.padding().background(.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 20))
                }.padding()
            }
        }.navigationTitle("LexiGlow").navigationBarTitleDisplayMode(.inline).toolbar { NavigationLink { SettingsView() } label: { Image(systemName: "gearshape.fill") } }
    }

    private var smartPlanCard: some View {
        let plan = store.learningPlan
        return VStack(alignment: .leading, spacing: 15) {
            HStack {
                Label("SMART PLAN", systemImage: "wand.and.stars").font(.caption.bold()).tracking(1.2).foregroundStyle(.indigo)
                Spacer()
                Text(plan.assessedLevel.shortName).font(.caption.bold()).padding(.horizontal, 10).padding(.vertical, 6).background(.white.opacity(0.65), in: Capsule())
            }
            HStack(alignment: .lastTextBaseline, spacing: 5) {
                Text("\(plan.wordsPerWeek)").font(.system(size: 38, weight: .bold, design: .rounded))
                Text("words this week").font(.headline).foregroundStyle(.secondary)
            }
            ProgressView(value: Double(store.weeklyProgress), total: Double(max(1, plan.wordsPerWeek))).tint(.indigo)
            HStack {
                Label("\(plan.dailyNewWords) new/day", systemImage: "plus.circle")
                Spacer()
                Label("~\(plan.estimatedMinutesPerDay) min/day", systemImage: "clock")
            }.font(.caption.bold()).foregroundStyle(.secondary)
        }
        .padding(20)
        .background(LinearGradient(colors: [.indigo.opacity(0.16), .purple.opacity(0.09)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 25, style: .continuous))
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        if hour < 12 { return "Good morning" }
        if hour < 18 { return "Good afternoon" }
        return "Good evening"
    }
}
