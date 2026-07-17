import SwiftUI

struct ReviewView: View {
    @EnvironmentObject var store: WordStore
    @State private var index = 0
    @State private var reveal = false
    var queue: [Word] { store.dueWords.isEmpty ? store.words : store.dueWords }

    var body: some View {
        ZStack {
            GradientBackground()
            VStack(spacing: 20) {
                if !queue.isEmpty {
                    let word = queue[index % queue.count]
                    Text("\(index + 1) of \(queue.count)").font(.caption).foregroundStyle(.secondary)
                    Spacer()
                    VStack(spacing: 18) {
                        Text(word.term).font(.system(size: 44, weight: .bold, design: .rounded))
                        Text(word.phonetic).foregroundStyle(.secondary)
                        Button { SpeechManager.shared.speak(word.term, slower: true) } label: { Label("Hear slowly", systemImage: "speaker.wave.2") }
                        if reveal {
                            Divider()
                            Text(word.definition).font(.title3.bold()).multilineTextAlignment(.center)
                            Text(word.example).italic().foregroundStyle(.secondary).multilineTextAlignment(.center)
                            Text(word.mnemonic).font(.footnote).foregroundStyle(.purple).multilineTextAlignment(.center)
                        }
                    }.padding(30).frame(maxWidth: .infinity).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 30)).padding()
                    Spacer()
                    if !reveal {
                        Button("Reveal meaning") { withAnimation(.spring) { reveal = true } }.buttonStyle(.borderedProminent).controlSize(.large)
                    } else {
                        HStack {
                            gradeButton("Again", icon: "arrow.counterclockwise", quality: 1, word: word)
                            gradeButton("Hard", icon: "tortoise", quality: 3, word: word)
                            gradeButton("Got it", icon: "checkmark", quality: 5, word: word)
                        }.padding(.horizontal)
                    }
                }
            }
        }.navigationTitle("Smart Review")
    }

    private func gradeButton(_ title: String, icon: String, quality: Int, word: Word) -> some View {
        Button { store.grade(word, quality: quality); index += 1; reveal = false } label: {
            VStack { Image(systemName: icon); Text(title).font(.caption.bold()) }.frame(maxWidth: .infinity).padding(.vertical, 12)
        }.buttonStyle(.bordered)
    }
}
