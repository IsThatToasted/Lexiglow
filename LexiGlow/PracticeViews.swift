import SwiftUI

struct PracticeHubView: View {
    @EnvironmentObject var store: WordStore
    var body: some View {
        List {
            Section("Speak & understand") {
                if store.learnerProfile.conversationPracticeEnabled { NavigationLink("Conversation coach") { ConversationPracticeView() } }
                NavigationLink("Listening practice") { ListeningView() }
                NavigationLink("Spelling from sound") { SpellingView() }
                if store.learnerProfile.isSpanishSupported { NavigationLink("Spanish → English bridge") { SpanishBridgeView() } }
            }
            Section("Build vocabulary") {
                NavigationLink("Flashcard sprint") { ReviewView() }
                NavigationLink("Multiple-choice meanings") { MultipleChoiceView() }
                NavigationLink("Fill in the blank") { ClozeView() }
                NavigationLink("Synonym matching") { SynonymMatchView() }
            }
            Section("Produce English") {
                NavigationLink("Daily writing prompt") { WritingPromptView() }
            }
            Section("Measure progress") {
                NavigationLink("Placement check") { PlacementQuizView() }
                NavigationLink("Progress & achievements") { ProgressViewScreen() }
            }
        }.navigationTitle("Practice")
    }
}

struct MultipleChoiceView: View {
    @EnvironmentObject var store: WordStore
    @State private var word = Word.starter[0]
    @State private var message = ""
    var options: [String] {
        ([word.definition] + store.words.filter { $0.id != word.id }.shuffled().prefix(3).map { $0.definition }).shuffled()
    }
    var body: some View {
        VStack(spacing: 16) {
            Text(word.term).font(.largeTitle.bold())
            ForEach(options, id: \.self) { option in
                Button(option) { message = option == word.definition ? "Correct!" : "Try again" }
                    .buttonStyle(.bordered).frame(maxWidth: .infinity)
            }
            Text(message).font(.headline)
            Button("Next") { word = store.words.randomElement() ?? word; message = "" }
        }.padding().navigationTitle("Meaning quiz")
    }
}

struct ClozeView: View {
    @EnvironmentObject var store: WordStore
    @State private var answer = ""
    var word: Word { store.currentWord }
    var body: some View {
        Form {
            Section("Complete the sentence") {
                Text(word.example.replacingOccurrences(of: word.term, with: "_____", options: .caseInsensitive))
                TextField("Word", text: $answer).textInputAutocapitalization(.never)
            }
            Section { Text(answer.caseInsensitiveCompare(word.term) == .orderedSame ? "Correct" : "Type the missing word") }
        }.navigationTitle("Fill in the blank")
    }
}

struct SpellingView: View {
    @EnvironmentObject var store: WordStore
    @ObservedObject private var speech = SpeechManager.shared
    @State private var answer = ""
    var body: some View {
        VStack(spacing: 20) {
            Button("Hear word") { speech.speak(store.currentWord.term, slower: true) }.buttonStyle(.borderedProminent)
            TextField("Spell what you heard", text: $answer).textFieldStyle(.roundedBorder)
            Text(answer.caseInsensitiveCompare(store.currentWord.term) == .orderedSame ? "Perfect spelling" : "")
        }.padding().navigationTitle("Spelling")
    }
}

struct ListeningView: View { var body: some View { SpellingView().navigationTitle("Listening") } }

struct SynonymMatchView: View {
    @EnvironmentObject var store: WordStore
    var body: some View {
        List(store.words.filter { !$0.synonyms.isEmpty }.prefix(15)) { word in
            VStack(alignment: .leading) { Text(word.term).bold(); Text(word.synonyms.joined(separator: ", ")).foregroundStyle(.secondary) }
        }.navigationTitle("Synonym match")
    }
}

struct WritingPromptView: View {
    @EnvironmentObject var store: WordStore
    @State private var text = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Write two sentences using “\(store.currentWord.term)”.").font(.title2.bold())
            TextEditor(text: $text).frame(minHeight: 220).padding(8).background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
            Text("\(text.split(separator: " ").count) words • target: 20+").foregroundStyle(.secondary)
        }.padding().navigationTitle("Writing")
    }
}

struct PlacementQuizView: View {
    @EnvironmentObject var store: WordStore
    @State private var known: Set<String> = []
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Tap every word you know well").font(.title2.bold())
                ForEach(Word.starter) { word in
                    Button {
                        if known.contains(word.term) { known.remove(word.term) } else { known.insert(word.term) }
                    } label: {
                        HStack { Text(word.term); Spacer(); Image(systemName: known.contains(word.term) ? "checkmark.circle.fill" : "circle") }
                            .padding().background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                    }
                }
                Text("Estimated confidence: \(Int(Double(known.count) / Double(Word.starter.count) * 100))%")
            }.padding()
        }.navigationTitle("Placement check")
    }
}

struct LessonPlayerView: View {
    @EnvironmentObject var store: WordStore
    let lesson: MiniLesson
    @State private var complete = false
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Image(systemName: lesson.kind.icon).font(.system(size: 54)).foregroundStyle(.indigo)
                Text(lesson.title).font(.largeTitle.bold())
                Text(lesson.subtitle).font(.title3).foregroundStyle(.secondary)
                GroupBox("Key idea") { Text(content).frame(maxWidth: .infinity, alignment: .leading) }
                GroupBox("Try it") { Text("Use the idea with today’s word: \(store.currentWord.term). Explain it aloud or write one sentence.").frame(maxWidth: .infinity, alignment: .leading) }
                Button(complete ? "Completed +20 XP" : "Complete lesson") {
                    if !complete { store.xp += 20 }
                    complete = true
                }.buttonStyle(.borderedProminent).frame(maxWidth: .infinity)
            }.padding()
        }.navigationTitle("Lesson")
    }
    var content: String {
        switch lesson.kind {
        case .grammar: return "Grammar is a pattern system. Focus on one contrast, notice it in examples, then produce your own sentence."
        case .listening: return "Listen for stressed syllables and surrounding context instead of trying to decode every sound."
        case .writing: return "Strong writing uses specific nouns and verbs, varied sentence rhythm, and clear transitions."
        case .pronunciation: return "Speak slowly, identify the stressed syllable, then repeat at normal speed."
        case .reading: return "Use nearby definitions, examples, contrasts and tone to infer an unfamiliar word."
        case .vocabulary: return "Learn meaning, sound, context and a personal memory hook together."
        }
    }
}

struct ProgressViewScreen: View {
    @EnvironmentObject var store: WordStore
    var body: some View {
        List {
            Section("Overview") {
                LabeledContent("XP", value: "\(store.xp)")
                LabeledContent("Mastered", value: "\(store.masteredCount)")
                LabeledContent("Due now", value: "\(store.dueWords.count)")
                LabeledContent("Library", value: "\(store.words.count)")
            }
            Section("Achievements") {
                Label("First steps", systemImage: "star.fill")
                Label("Word collector", systemImage: store.words.count >= 25 ? "checkmark.seal.fill" : "lock.fill")
                Label("Century scholar", systemImage: store.words.count >= 100 ? "checkmark.seal.fill" : "lock.fill")
                Label("Review champion", systemImage: store.xp >= 500 ? "checkmark.seal.fill" : "lock.fill")
            }
        }.navigationTitle("Progress")
    }
}
