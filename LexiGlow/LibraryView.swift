import SwiftUI

struct LibraryView: View {
    @EnvironmentObject var store: WordStore
    @State private var search = ""
    @State private var adding = false
    @State private var mode = 0
    @State private var level: CatalogLevel = .intermediate
    @State private var loadingWord: String?
    @State private var errorMessage: String?

    var filtered: [Word] {
        search.isEmpty ? store.words : store.words.filter { $0.term.localizedCaseInsensitiveContains(search) || $0.definition.localizedCaseInsensitiveContains(search) }
    }
    var catalog: [CatalogWord] {
        WordCatalog.all.filter { item in
            item.level == level && (search.isEmpty || item.term.localizedCaseInsensitiveContains(search))
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Picker("Library mode", selection: $mode) {
                Text("My Words (\(store.words.count))").tag(0)
                Text("Discover").tag(1)
            }
            .pickerStyle(.segmented).padding()

            if mode == 0 { savedList } else { discoveryList }
        }
        .searchable(text: $search, prompt: mode == 0 ? "Search your vocabulary" : "Search the discovery catalog")
        .navigationTitle("Word Library")
        .toolbar { Button { adding = true } label: { Image(systemName: "plus") } }
        .sheet(isPresented: $adding) { AddWordView() }
        .alert("Dictionary lookup", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: { Text(errorMessage ?? "") }
    }

    private var savedList: some View {
        List(filtered) { word in
            NavigationLink { WordDetailView(word: word) } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(word.term).font(.headline)
                    Text(word.definition).lineLimit(2).font(.subheadline).foregroundStyle(.secondary)
                }
            }
        }.listStyle(.plain)
    }

    private var discoveryList: some View {
        List {
            Section {
                Picker("Level", selection: $level) {
                    ForEach(CatalogLevel.allCases) { Text($0.rawValue).tag($0) }
                }.pickerStyle(.segmented)
                Text("Tap Add to pull a current definition, pronunciation, examples, and synonyms from the free open dictionary. No API key is required.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("\(catalog.count) words") {
                ForEach(catalog) { item in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(item.term).font(.headline)
                            Text(item.level.rawValue).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if store.contains(item.term) {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                        } else if loadingWord == item.term {
                            ProgressView()
                        } else {
                            Button("Add") { Task { await importWord(item) } }.buttonStyle(.bordered)
                        }
                    }
                }
            }
        }.listStyle(.insetGrouped)
    }

    private func importWord(_ item: CatalogWord) async {
        loadingWord = item.term
        defer { loadingWord = nil }
        do {
            let result = try await DictionaryService.shared.lookup(item.term)
            store.addLookup(result, difficulty: item.level == .foundation ? 1 : item.level == .intermediate ? 2 : 3)
            Haptics.success()
        } catch { errorMessage = error.localizedDescription }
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
    @State private var loading = false; @State private var errorText: String?
    var body: some View {
        NavigationStack {
            Form {
                Section("Look up automatically") {
                    TextField("Word", text: $term).textInputAutocapitalization(.never).autocorrectionDisabled()
                    Button { Task { await lookup() } } label: { Label(loading ? "Looking up…" : "Fill from open dictionary", systemImage: "wand.and.stars") }.disabled(term.isEmpty || loading)
                }
                Section("Word details") {
                    TextField("Definition", text: $definition, axis: .vertical)
                    TextField("Example sentence", text: $example, axis: .vertical)
                }
                if let errorText { Text(errorText).foregroundStyle(.red).font(.caption) }
            }
            .navigationTitle("Add a word")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { store.addWord(term: term.capitalized, definition: definition, example: example); dismiss() }.disabled(term.isEmpty || definition.isEmpty) }
            }
        }
    }
    private func lookup() async {
        loading = true; defer { loading = false }
        do {
            let result = try await DictionaryService.shared.lookup(term)
            term = result.term; definition = result.definition; example = result.example
        } catch { errorText = error.localizedDescription }
    }
}
