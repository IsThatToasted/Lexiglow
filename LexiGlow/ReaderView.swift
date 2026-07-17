import SwiftUI
import NaturalLanguage

struct ReaderView: View {
    @StateObject private var speech = SpeechManager.shared
    @State private var text = "Paste an article, email, story, or notes here. LexiGlow can read it aloud and help you notice unfamiliar vocabulary."
    @State private var selected: SelectedWord?
    @State private var lookup: DictionaryLookupResult?
    @State private var lookupError: String?

    var detectedWords: [String] {
        let tokenizer = NLTokenizer(unit: .word); tokenizer.string = text
        var values: [String] = []
        tokenizer.enumerateTokens(in: text.startIndex..<text.endIndex) { range, _ in
            let w = String(text[range]).lowercased()
            if w.count >= 8 && !values.contains(w) { values.append(w) }
            return values.count < 18
        }
        return values
    }

    var body: some View {
        ZStack {
            GradientBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Natural Reader").font(.title2.bold())
                        Text("Uses the highest-quality English voice installed on this iPhone.").font(.caption).foregroundStyle(.secondary)
                        TextEditor(text: $text).frame(minHeight: 260).padding(10).scrollContentBackground(.hidden).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))
                    }
                    HStack {
                        Button { speech.toggle(text) } label: { Label(speech.isSpeaking ? "Stop" : "Read aloud", systemImage: speech.isSpeaking ? "stop.fill" : "play.fill") }.buttonStyle(.borderedProminent)
                        Menu {
                            Button("American") { speech.voiceCode = "en-US"; speech.chooseBestVoice() }
                            Button("British") { speech.voiceCode = "en-GB"; speech.chooseBestVoice() }
                            Button("Australian") { speech.voiceCode = "en-AU"; speech.chooseBestVoice() }
                        } label: { Label(speech.activeVoiceName, systemImage: "waveform") }
                        Spacer()
                    }
                    Text("Words to explore").font(.title3.bold())
                    FlowLayout(items: detectedWords) { word in
                        Button(word) { selected = SelectedWord(value: word); Task { await find(word) } }.buttonStyle(.bordered)
                    }
                }.padding()
            }
        }
        .navigationTitle("Live Reader")
        .sheet(item: $selected) { word in
            NavigationStack {
                VStack(spacing: 18) {
                    Text(word.value.capitalized).font(.largeTitle.bold())
                    if let lookup {
                        if !lookup.phonetic.isEmpty { Text(lookup.phonetic).foregroundStyle(.secondary) }
                        Text(lookup.definition).font(.title3).multilineTextAlignment(.center)
                        if !lookup.example.isEmpty { Text("“\(lookup.example)”").italic().foregroundStyle(.secondary) }
                    } else if let lookupError { Text(lookupError).foregroundStyle(.secondary) } else { ProgressView("Looking up definition…") }
                    Button { speech.speak(word.value, slower: true) } label: { Label("Pronounce", systemImage: "speaker.wave.2.fill") }.buttonStyle(.borderedProminent)
                    Spacer()
                }.padding().navigationTitle("Explore word").navigationBarTitleDisplayMode(.inline)
            }.presentationDetents([.medium, .large])
        }
    }

    private func find(_ word: String) async {
        lookup = nil; lookupError = nil
        do { lookup = try await DictionaryService.shared.lookup(word) }
        catch { lookupError = error.localizedDescription }
    }
}

private struct SelectedWord: Identifiable { let id = UUID(); let value: String }
struct FlowLayout<Item: Hashable, Content: View>: View {
    let items: [Item]; let content: (Item) -> Content
    var body: some View { LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))]) { ForEach(items, id: \.self, content: content) } }
}
