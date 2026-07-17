import SwiftUI
import NaturalLanguage

struct ReaderView: View {
    @StateObject private var speech = SpeechManager.shared
    @State private var text = "Paste an article, email, story, or notes here. LexiGlow can read it aloud and help you notice unfamiliar vocabulary."
    @State private var selected: SelectedWord?

    var detectedWords: [String] {
        let tokenizer = NLTokenizer(unit: .word); tokenizer.string = text
        var values: [String] = []
        tokenizer.enumerateTokens(in: text.startIndex..<text.endIndex) { range, _ in
            let w = String(text[range]).lowercased()
            if w.count >= 9 && !values.contains(w) { values.append(w) }
            return values.count < 12
        }
        return values
    }

    var body: some View {
        ZStack {
            GradientBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    TextEditor(text: $text).frame(minHeight: 260).padding(10).scrollContentBackground(.hidden).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))
                    HStack {
                        Button { speech.toggle(text) } label: { Label(speech.isSpeaking ? "Stop" : "Read aloud", systemImage: speech.isSpeaking ? "stop.fill" : "play.fill") }.buttonStyle(.borderedProminent)
                        Menu("Voice") {
                            Button("US English") { speech.voiceCode = "en-US" }
                            Button("UK English") { speech.voiceCode = "en-GB" }
                            Button("Australian") { speech.voiceCode = "en-AU" }
                        }
                        Spacer()
                    }
                    Text("Words to explore").font(.title3.bold())
                    FlowLayout(items: detectedWords) { word in
                        Button(word) { selected = SelectedWord(value: word); speech.speak(word) }.buttonStyle(.bordered)
                    }
                }.padding()
            }
        }.navigationTitle("Live Reader").sheet(item: $selected) { word in
            VStack(spacing: 20) { Text(word.value.capitalized).font(.largeTitle.bold()); Text("Tap the speaker to hear this word clearly."); Button { speech.speak(word.value) } label: { Label("Pronounce", systemImage: "speaker.wave.2.fill") }.buttonStyle(.borderedProminent) }.padding().presentationDetents([.medium])
        }
    }
}

private struct SelectedWord: Identifiable { let id = UUID(); let value: String }

struct FlowLayout<Item: Hashable, Content: View>: View {
    let items: [Item]; let content: (Item) -> Content
    var body: some View { LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))]) { ForEach(items, id: \.self, content: content) } }
}
