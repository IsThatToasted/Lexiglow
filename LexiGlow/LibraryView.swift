import SwiftUI

struct LibraryView: View {
    @EnvironmentObject var store: WordStore
    @State private var search = ""
    @State private var adding = false
    var filtered: [Word] { search.isEmpty ? store.words : store.words.filter { $0.term.localizedCaseInsensitiveContains(search) || $0.definition.localizedCaseInsensitiveContains(search) } }
    var body: some View {
        List(filtered) { word in
            NavigationLink {
                WordDetailView(word: word)
            } label: {
                VStack(alignment: .leading, spacing: 4) { Text(word.term).font(.headline); Text(word.definition).lineLimit(2).font(.subheadline).foregroundStyle(.secondary) }
            }
        }.searchable(text: $search).navigationTitle("Word Library").toolbar { Button { adding = true } label: { Image(systemName: "plus") } }.sheet(isPresented: $adding) { AddWordView() }
    }
}

struct WordDetailView: View {
    @EnvironmentObject var store: WordStore
    let word: Word
    var body: some View {
        ScrollView { VStack(spacing: 20) { WordCard(word: word); Button { store.toggleFavorite(word) } label: { Label(word.isFavorite ? "Remove favorite" : "Add favorite", systemImage: word.isFavorite ? "heart.slash" : "heart.fill") }.buttonStyle(.borderedProminent) }.padding() }.navigationTitle(word.term)
    }
}

struct AddWordView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var store: WordStore
    @State private var term = ""; @State private var definition = ""; @State private var example = ""
    var body: some View {
        NavigationStack { Form { TextField("Word", text: $term); TextField("Definition", text: $definition, axis: .vertical); TextField("Example sentence", text: $example, axis: .vertical) }.navigationTitle("Add a word").toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }; ToolbarItem(placement: .confirmationAction) { Button("Save") { store.addWord(term: term, definition: definition, example: example); dismiss() }.disabled(term.isEmpty || definition.isEmpty) } } }
    }
}
