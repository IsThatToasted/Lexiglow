import SwiftUI

struct SpanishBridgeView: View {
    private let falseFriends: [(String,String,String)] = [
        ("actually", "en realidad", "Not actualmente — that's currently."),
        ("embarrassed", "avergonzado/a", "Not embarazada — that's pregnant."),
        ("library", "biblioteca", "Not librería — that's bookstore."),
        ("assist", "ayudar", "Usually not asistir — that's attend."),
        ("sensible", "sensato/a", "Not sensible in Spanish — that's sensitive."),
        ("exit", "salida", "Not éxito — that's success.")
    ]
    private let soundBridges: [(String,String)] = [
        ("ship / sheep", "Keep /ɪ/ short in ship; stretch /iː/ in sheep."),
        ("live / leave", "The vowel length changes the word. Don't let both become Spanish i."),
        ("very / berry", "English v uses your top teeth and lower lip; b closes both lips."),
        ("think / sink", "For th, let the tongue lightly touch between the teeth."),
        ("worked", "Keep the final consonant. English endings often carry grammar information."),
        ("comfortable", "Natural English often reduces unstressed syllables: COMF-ter-bul.")
    ]

    var body: some View {
        List {
            Section {
                Text("Use Spanish as a shortcut—not a crutch. These lessons focus on differences that commonly slow Spanish speakers down.").foregroundStyle(.secondary)
            }
            Section("False friends · Falsos amigos") {
                ForEach(falseFriends, id: \.0) { item in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.0).font(.headline)
                        Text(item.1).foregroundStyle(.indigo)
                        Text(item.2).font(.caption).foregroundStyle(.secondary)
                    }.padding(.vertical, 4)
                }
            }
            Section("Pronunciation bridge") {
                ForEach(soundBridges, id: \.0) { item in
                    VStack(alignment: .leading, spacing: 4) { Text(item.0).font(.headline); Text(item.1).font(.caption).foregroundStyle(.secondary) }.padding(.vertical, 4)
                }
            }
            Section("Grammar bridge") {
                BridgeRow(title: "I am 30 years old", spanish: "Tengo 30 años", note: "English uses be for age, not have.")
                BridgeRow(title: "I like coffee", spanish: "Me gusta el café", note: "English keeps I as the subject; Spanish gustar works differently.")
                BridgeRow(title: "I have lived here for two years", spanish: "He vivido aquí por dos años", note: "English tense choice often depends on whether the time period is still connected to now.")
                BridgeRow(title: "Do you work here?", spanish: "¿Trabajas aquí?", note: "English simple-present questions usually need do/does.")
            }
        }.navigationTitle("Spanish → English")
    }
}

private struct BridgeRow: View {
    let title: String
    let spanish: String
    let note: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) { Text(title).font(.headline); Text(spanish).foregroundStyle(.indigo); Text(note).font(.caption).foregroundStyle(.secondary) }.padding(.vertical, 4)
    }
}
