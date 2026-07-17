import SwiftUI

struct GradientBackground: View {
    var body: some View {
        LinearGradient(colors: [.indigo.opacity(0.18), .purple.opacity(0.08), .clear], startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
    }
}

struct WordCard: View {
    let word: Word
    @ObservedObject private var speech = SpeechManager.shared
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(word.term).font(.system(size: 38, weight: .bold, design: .rounded))
                    Text("\(word.phonetic)  ·  \(word.partOfSpeech)").foregroundStyle(.secondary)
                }
                Spacer()
                Button { speech.speak(word.term) } label: {
                    Image(systemName: "speaker.wave.2.fill").font(.title2).padding(12).background(.thinMaterial, in: Circle())
                }
            }
            Text(word.definition).font(.title3.weight(.semibold))
            Text("“\(word.example)”").font(.body.italic()).foregroundStyle(.secondary)
            if !word.synonyms.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack { ForEach(word.synonyms, id: \.self) { Text($0).padding(.horizontal, 11).padding(.vertical, 7).background(.indigo.opacity(0.1), in: Capsule()) } }
                }
            }
            Label(word.mnemonic, systemImage: "lightbulb.fill").font(.subheadline).foregroundStyle(.purple)
        }
        .padding(22).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 18, y: 8)
    }
}

struct StatTile: View {
    let title: String; let value: String; let icon: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon).font(.title2).foregroundStyle(.indigo)
            Text(value).font(.title2.bold())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading).padding().background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}
