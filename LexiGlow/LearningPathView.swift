import SwiftUI

struct LearningPathView: View {
    @EnvironmentObject var store: WordStore
    private var units: [PathUnit] { LearningPathBuilder.build(for: store.learnerProfile) }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 22) {
                header
                ForEach(units.indices, id: \.self) { index in
                    unitCard(units[index], index: index)
                }
            }.padding()
        }.navigationTitle("Your Path")
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(store.learnerProfile.startingLevel.rawValue) → confident English").font(.title2.bold())
                    Text(store.learnerProfile.isSpanishSupported ? "Una ruta personalizada para ti" : "A personalized path built for you").foregroundStyle(.secondary)
                }
                Spacer()
                ZStack { Circle().fill(.teal.opacity(0.14)); Text("\(Int(store.pathProgress * 100))%").font(.headline) }.frame(width: 62, height: 62)
            }
            ProgressView(value: store.pathProgress).tint(.teal)
            HStack {
                Label(store.learnerProfile.dailySessionLabel, systemImage: "clock.fill")
                Spacer()
                Label("\(store.completedLessonIDs.count) done", systemImage: "checkmark.circle.fill")
            }.font(.caption.bold()).foregroundStyle(.secondary)
        }.padding(20).background(LinearGradient(colors: [.teal.opacity(0.16), .indigo.opacity(0.09)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 26))
    }

    private func unitCard(_ unit: PathUnit, index: Int) -> some View {
        let bilingual = store.learnerProfile.isSpanishSupported
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(bilingual ? unit.spanishTitle : unit.title).font(.title3.bold())
                    Text(bilingual ? unit.spanishDescription : unit.description).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                Text("UNIT \(index + 1)").font(.caption2.bold()).foregroundStyle(.indigo).padding(.horizontal, 9).padding(.vertical, 6).background(.indigo.opacity(0.1), in: Capsule())
            }
            ForEach(unit.lessons) { lesson in
                NavigationLink { PathLessonView(lesson: lesson) } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(store.completedLessonIDs.contains(lesson.id) ? .green.opacity(0.16) : .secondary.opacity(0.08)).frame(width: 42, height: 42)
                            Image(systemName: store.completedLessonIDs.contains(lesson.id) ? "checkmark" : lesson.skill.icon).foregroundStyle(store.completedLessonIDs.contains(lesson.id) ? .green : .indigo)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(bilingual ? lesson.spanishTitle : lesson.title).font(.headline)
                            Text("\(lesson.skill.title) · \(lesson.minutes) min").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer(); Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.tertiary)
                    }.padding(.vertical, 3)
                }.buttonStyle(.plain)
            }
        }.padding(20).background(.background, in: RoundedRectangle(cornerRadius: 24)).shadow(color: .black.opacity(0.05), radius: 12, y: 5)
    }
}

struct PathLessonView: View {
    @EnvironmentObject var store: WordStore
    @ObservedObject private var speech = SpeechManager.shared
    let lesson: PathLesson
    @State private var response = ""
    @State private var showSpanish = false
    @State private var complete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Image(systemName: lesson.skill.icon).font(.system(size: 48)).foregroundStyle(.indigo)
                Text(store.learnerProfile.isSpanishSupported ? lesson.spanishTitle : lesson.title).font(.largeTitle.bold())
                Text(store.learnerProfile.isSpanishSupported ? lesson.spanishSubtitle : lesson.subtitle).font(.title3).foregroundStyle(.secondary)
                GroupBox("Today's focus") { Text(lesson.scenario).frame(maxWidth: .infinity, alignment: .leading) }
                sampleContent
                if store.learnerProfile.isSpanishSupported {
                    Button(showSpanish ? "Hide Spanish help" : "Mostrar ayuda en español") { withAnimation { showSpanish.toggle() } }.buttonStyle(.bordered)
                    if showSpanish { Text(spanishHelp).padding().frame(maxWidth: .infinity, alignment: .leading).background(.orange.opacity(0.09), in: RoundedRectangle(cornerRadius: 16)) }
                }
                if lesson.skill == .conversation {
                    NavigationLink("Open conversation practice") { ConversationPracticeView() }.buttonStyle(.borderedProminent)
                } else {
                    TextField("Try one sentence in English", text: $response, axis: .vertical).textFieldStyle(.roundedBorder).lineLimit(2...5)
                    Button("Hear model phrase") { speech.speak(modelPhrase, slower: true) }.buttonStyle(.bordered)
                }
                Button(complete ? "Completed" : "Complete lesson · +25 XP") {
                    if !complete { store.recordLessonCompletion(id: lesson.id, xp: 25) }
                    complete = true
                }.buttonStyle(.borderedProminent).frame(maxWidth: .infinity)
            }.padding()
        }.navigationTitle(lesson.skill.title).navigationBarTitleDisplayMode(.inline)
    }

    private var sampleContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Model English").font(.headline)
            Text(modelPhrase).font(.title3)
            Text("Notice the whole phrase, not just each word. Say it once slowly, then once naturally.").font(.subheadline).foregroundStyle(.secondary)
        }.padding().frame(maxWidth: .infinity, alignment: .leading).background(.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
    }

    private var modelPhrase: String {
        switch lesson.skill {
        case .conversation: return "Hi! Could you help me with this?"
        case .vocabulary: return "I usually take the bus, but today I'm walking."
        case .grammar: return "I work on weekdays, but I'm off today."
        case .listening: return "Could you say that one more time, please?"
        case .pronunciation: return "I live here, but I leave early for work."
        case .reading: return "The store was crowded, so we decided to come back later."
        case .writing: return "Today I learned something useful and I want to practice it again."
        }
    }
    private var spanishHelp: String {
        switch lesson.skill {
        case .pronunciation: return "Consejo: en inglés, el ritmo y la sílaba tónica importan mucho. No intentes pronunciar cada letra como en español."
        case .grammar: return "Busca el patrón en la oración completa. Primero imítalo; después aprende la regla."
        case .listening: return "No necesitas entender cada palabra. Escucha las palabras con más énfasis y usa el contexto."
        default: return "Usa el español como apoyo, pero intenta producir tu respuesta final en inglés."
        }
    }
}
