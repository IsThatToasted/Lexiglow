import Foundation

struct DictionaryLookupResult: Sendable {
    let term: String
    let phonetic: String
    let partOfSpeech: String
    let definition: String
    let example: String
    let synonyms: [String]
}

enum DictionaryError: LocalizedError {
    case invalidWord, notFound, invalidResponse
    var errorDescription: String? {
        switch self {
        case .invalidWord: return "Enter a valid word."
        case .notFound: return "That word was not found in the open dictionary."
        case .invalidResponse: return "The dictionary returned an unreadable response."
        }
    }
}

actor DictionaryService {
    static let shared = DictionaryService()

    func lookup(_ rawWord: String) async throws -> DictionaryLookupResult {
        let word = rawWord.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !word.isEmpty, let encoded = word.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "https://api.dictionaryapi.dev/api/v2/entries/en/\(encoded)") else { throw DictionaryError.invalidWord }
        var request = URLRequest(url: url)
        request.timeoutInterval = 12
        request.setValue("LexiGlow/1.1", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw DictionaryError.invalidResponse }
        guard http.statusCode == 200 else { throw DictionaryError.notFound }
        let entries = try JSONDecoder().decode([APIEntry].self, from: data)
        guard let entry = entries.first,
              let meaning = entry.meanings.first,
              let definition = meaning.definitions.first else { throw DictionaryError.invalidResponse }
        let phonetic = entry.phonetic ?? entry.phonetics.compactMap(\.text).first ?? ""
        let synonyms = Array((definition.synonyms + meaning.synonyms).prefix(6))
        return DictionaryLookupResult(term: entry.word.capitalized, phonetic: phonetic, partOfSpeech: meaning.partOfSpeech,
                                      definition: definition.definition, example: definition.example ?? "",
                                      synonyms: synonyms)
    }
}

private struct APIEntry: Decodable {
    let word: String
    let phonetic: String?
    let phonetics: [APIPhonetic]
    let meanings: [APIMeaning]
}
private struct APIPhonetic: Decodable { let text: String? }
private struct APIMeaning: Decodable {
    let partOfSpeech: String
    let definitions: [APIDefinition]
    let synonyms: [String]
    enum CodingKeys: String, CodingKey { case partOfSpeech, definitions, synonyms }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        partOfSpeech = try c.decodeIfPresent(String.self, forKey: .partOfSpeech) ?? "word"
        definitions = try c.decodeIfPresent([APIDefinition].self, forKey: .definitions) ?? []
        synonyms = try c.decodeIfPresent([String].self, forKey: .synonyms) ?? []
    }
}
private struct APIDefinition: Decodable {
    let definition: String
    let example: String?
    let synonyms: [String]
    enum CodingKeys: String, CodingKey { case definition, example, synonyms }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        definition = try c.decode(String.self, forKey: .definition)
        example = try c.decodeIfPresent(String.self, forKey: .example)
        synonyms = try c.decodeIfPresent([String].self, forKey: .synonyms) ?? []
    }
}
