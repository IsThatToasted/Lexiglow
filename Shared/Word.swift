import Foundation

struct Word: Identifiable, Codable, Hashable {
    let id: UUID
    var term: String
    var phonetic: String
    var partOfSpeech: String
    var definition: String
    var example: String
    var synonyms: [String]
    var mnemonic: String
    var difficulty: Int
    var intervalDays: Int
    var easeFactor: Double
    var nextReview: Date
    var reviewCount: Int
    var isFavorite: Bool

    init(term: String, phonetic: String, partOfSpeech: String, definition: String, example: String, synonyms: [String], mnemonic: String, difficulty: Int = 2) {
        self.id = UUID()
        self.term = term
        self.phonetic = phonetic
        self.partOfSpeech = partOfSpeech
        self.definition = definition
        self.example = example
        self.synonyms = synonyms
        self.mnemonic = mnemonic
        self.difficulty = difficulty
        self.intervalDays = 0
        self.easeFactor = 2.5
        self.nextReview = .now
        self.reviewCount = 0
        self.isFavorite = false
    }
}

extension Word {
    static let starter: [Word] = [
        Word(term: "Ephemeral", phonetic: "ih-FEM-er-uhl", partOfSpeech: "adjective", definition: "Lasting for a very short time.", example: "The sunset's beauty was ephemeral, but unforgettable.", synonyms: ["fleeting", "brief", "transient"], mnemonic: "Think: a photo that disappears after one view."),
        Word(term: "Sonder", phonetic: "SON-der", partOfSpeech: "noun", definition: "The realization that every passerby has a life as vivid and complex as your own.", example: "Watching the crowded station filled her with sonder.", synonyms: ["awareness", "empathy"], mnemonic: "See every stranger as the star of another story."),
        Word(term: "Ubiquitous", phonetic: "yoo-BIK-wih-tus", partOfSpeech: "adjective", definition: "Present, appearing, or found everywhere.", example: "Smartphones have become ubiquitous in daily life.", synonyms: ["omnipresent", "pervasive", "universal"], mnemonic: "You be quick—it's everywhere you look."),
        Word(term: "Eloquent", phonetic: "EL-oh-kwent", partOfSpeech: "adjective", definition: "Fluent or persuasive in speaking or writing.", example: "Her eloquent speech moved the entire room.", synonyms: ["expressive", "articulate", "persuasive"], mnemonic: "Elegant language sounds eloquent."),
        Word(term: "Pragmatic", phonetic: "prag-MAT-ik", partOfSpeech: "adjective", definition: "Dealing with problems in a practical rather than theoretical way.", example: "They chose the most pragmatic solution available.", synonyms: ["practical", "realistic", "sensible"], mnemonic: "A pragmatic person asks: what actually works?"),
        Word(term: "Mellifluous", phonetic: "meh-LIF-loo-us", partOfSpeech: "adjective", definition: "Pleasantly smooth and musical to hear.", example: "The narrator's mellifluous voice made the story calming.", synonyms: ["melodious", "dulcet", "harmonious"], mnemonic: "Melody flows smoothly."),
        Word(term: "Resilient", phonetic: "rih-ZIL-yent", partOfSpeech: "adjective", definition: "Able to recover quickly from difficulty.", example: "The small business proved resilient during a difficult year.", synonyms: ["tough", "adaptable", "strong"], mnemonic: "Like a spring that returns to shape."),
        Word(term: "Nuance", phonetic: "NOO-ahns", partOfSpeech: "noun", definition: "A subtle distinction or variation.", example: "The actor captured every nuance of the character.", synonyms: ["subtlety", "shade", "distinction"], mnemonic: "A tiny shade of meaning."),
        Word(term: "Serendipity", phonetic: "ser-en-DIP-ih-tee", partOfSpeech: "noun", definition: "A fortunate discovery made by chance.", example: "Meeting her future collaborator was pure serendipity.", synonyms: ["chance", "fortune", "coincidence"], mnemonic: "A happy accident that finds you."),
        Word(term: "Ambivalent", phonetic: "am-BIV-uh-lent", partOfSpeech: "adjective", definition: "Having mixed or contradictory feelings about something.", example: "He felt ambivalent about accepting the promotion.", synonyms: ["conflicted", "uncertain", "torn"], mnemonic: "Both feelings are valid at once."),
        Word(term: "Meticulous", phonetic: "meh-TIK-yuh-lus", partOfSpeech: "adjective", definition: "Showing great attention to detail.", example: "Her meticulous notes made the project easy to continue.", synonyms: ["careful", "precise", "thorough"], mnemonic: "Every tiny detail matters."),
        Word(term: "Catalyst", phonetic: "KAT-uh-list", partOfSpeech: "noun", definition: "A person or event that causes significant change or action.", example: "The conversation became a catalyst for a new business idea.", synonyms: ["trigger", "stimulus", "spark"], mnemonic: "The spark that starts the reaction.")
    ]
}
