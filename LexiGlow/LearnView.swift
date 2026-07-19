import SwiftUI

struct LearnView: View {
    @EnvironmentObject var store: WordStore
    private let lessons = [
        MiniLesson(title:"Context Clues", subtitle:"Infer meaning without a dictionary", kind:.reading, minutes:5),
        MiniLesson(title:"Powerful Verbs", subtitle:"Replace weak, generic verbs", kind:.vocabulary, minutes:6),
        MiniLesson(title:"Articles: a, an, the", subtitle:"Choose articles naturally", kind:.grammar, minutes:7),
        MiniLesson(title:"Minimal Pairs", subtitle:"Train commonly confused sounds", kind:.pronunciation, minutes:5),
        MiniLesson(title:"Listen & Choose", subtitle:"Identify words from speech", kind:.listening, minutes:4),
        MiniLesson(title:"Sentence Builder", subtitle:"Write with a new word", kind:.writing, minutes:6)
    ]
    var body: some View { ScrollView { LazyVStack(spacing:16) {
        hero
        NavigationLink { PlacementQuizView() } label: { FeatureCard(title:"Adaptive placement check", subtitle:"Update your level with a quick assessment", icon:"scope") }
        NavigationLink { PracticeHubView() } label: { FeatureCard(title:"Practice laboratory", subtitle:"Flashcards, matching, cloze, spelling and listening", icon:"brain") }
        ForEach(LessonKind.allCases) { kind in
            VStack(alignment:.leading, spacing:10) { Text(kind.rawValue.capitalized).font(.title3.bold())
                ForEach(lessons.filter{$0.kind == kind}) { lesson in NavigationLink { LessonPlayerView(lesson:lesson) } label: { LessonRow(lesson:lesson) } }
            }
        }
        NavigationLink { ProgressViewScreen() } label: { FeatureCard(title:"Progress & achievements", subtitle:"XP, mastery, streaks and skill balance", icon:"chart.line.uptrend.xyaxis") }
    }.padding() }.navigationTitle("Learn") }
    private var hero: some View { VStack(alignment:.leading,spacing:8){ Text("Your English path").font(.title.bold()); Text("A balanced plan across vocabulary, grammar, listening, pronunciation, reading and writing.").foregroundStyle(.secondary); HStack { Label("\(store.xp) XP", systemImage:"bolt.fill"); Spacer(); Label("\(store.masteredCount) mastered", systemImage:"checkmark.seal.fill") }.font(.subheadline.bold()) }.padding().background(.indigo.opacity(0.12),in:RoundedRectangle(cornerRadius:24)) }
}
struct FeatureCard: View { let title:String; let subtitle:String; let icon:String; var body: some View { HStack(spacing:14){ Image(systemName:icon).font(.title2).frame(width:42,height:42).background(.indigo.opacity(0.12),in:Circle()); VStack(alignment:.leading){Text(title).font(.headline);Text(subtitle).font(.subheadline).foregroundStyle(.secondary)};Spacer();Image(systemName:"chevron.right").foregroundStyle(.tertiary)}.padding().background(.background,in:RoundedRectangle(cornerRadius:18)).shadow(color:.black.opacity(0.06),radius:10,y:4) } }
struct LessonRow: View { let lesson:MiniLesson; var body: some View { HStack { Image(systemName:lesson.kind.icon).frame(width:34); VStack(alignment:.leading){Text(lesson.title).font(.headline);Text(lesson.subtitle).font(.caption).foregroundStyle(.secondary)};Spacer();Text("\(lesson.minutes)m").font(.caption.bold()) }.padding().background(.secondary.opacity(0.08),in:RoundedRectangle(cornerRadius:16)) } }
