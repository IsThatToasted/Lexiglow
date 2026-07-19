import SwiftUI

struct WordDetailView: View {
    @EnvironmentObject var store: WordStore
    let word: Word
    @ObservedObject private var speech = SpeechManager.shared
    var body: some View {
        ScrollView { VStack(alignment: .leading, spacing: 18) {
            HStack { VStack(alignment: .leading) { Text(word.term).font(.largeTitle.bold()); Text(word.phonetic).foregroundStyle(.secondary) }; Spacer(); Button { speech.speak(word.term, slower: true) } label: { Image(systemName: "speaker.wave.2.fill").font(.title2) } }
            Label(word.partOfSpeech.capitalized, systemImage: "textformat")
            GroupBox("Definition") { Text(word.definition).frame(maxWidth: .infinity, alignment: .leading) }
            GroupBox("In a sentence") { Text(word.example).italic().frame(maxWidth: .infinity, alignment: .leading) }
            if !word.synonyms.isEmpty { GroupBox("Synonyms") { FlowWords(words: word.synonyms) } }
            GroupBox("Memory hook") { Text(word.mnemonic).frame(maxWidth: .infinity, alignment: .leading) }
            HStack { Button("Again") { store.grade(word, quality: 1) }.buttonStyle(.bordered); Button("Hard") { store.grade(word, quality: 3) }.buttonStyle(.bordered); Button("Got it") { store.grade(word, quality: 5) }.buttonStyle(.borderedProminent) }
        }.padding() }.navigationTitle("Word").navigationBarTitleDisplayMode(.inline)
    }
}
struct FlowWords: View { let words:[String]; var body: some View { ScrollView(.horizontal, showsIndicators:false) { HStack { ForEach(words, id:\.self) { Text($0).padding(.horizontal,10).padding(.vertical,6).background(.indigo.opacity(0.12), in: Capsule()) } } } } }
