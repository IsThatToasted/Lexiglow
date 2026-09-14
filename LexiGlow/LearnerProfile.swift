import Foundation

enum SupportLanguage: String, Codable, CaseIterable, Identifiable {
    case spanish
    case english
    case other

    var id: String { rawValue }
    var title: String {
        switch self {
        case .spanish: return "Español"
        case .english: return "English"
        case .other: return "Other"
        }
    }
    var subtitle: String {
        switch self {
        case .spanish: return "English lessons with Spanish help when useful"
        case .english: return "English-first explanations"
        case .other: return "English-first with simple explanations"
        }
    }
    var bilingual: Bool { self == .spanish }
}

enum LearnerAgeRange: String, Codable, CaseIterable, Identifiable {
    case child = "9–12"
    case teen = "13–17"
    case youngAdult = "18–24"
    case adult = "25–39"
    case establishedAdult = "40–59"
    case senior = "60+"

    var id: String { rawValue }
    var title: String { rawValue }
    var subtitle: String {
        switch self {
        case .child: return "Games, school, family, hobbies"
        case .teen: return "School, friends, media, independence"
        case .youngAdult: return "College, work, travel, social life"
        case .adult: return "Work, family, errands, travel"
        case .establishedAdult: return "Work, community, travel, everyday life"
        case .senior: return "Travel, family, community, practical conversation"
        }
    }
    var contentTone: String {
        switch self {
        case .child: return "playful and concrete"
        case .teen: return "modern, social, and practical"
        case .youngAdult: return "natural, contemporary, and independent"
        case .adult: return "practical, efficient, and real-world"
        case .establishedAdult: return "clear, useful, and real-world"
        case .senior: return "clear, patient, and practical"
        }
    }
}

enum CEFRLevel: String, Codable, CaseIterable, Identifiable, Comparable {
    case preA1 = "Pre-A1"
    case a1 = "A1"
    case a2 = "A2"
    case b1 = "B1"
    case b2 = "B2"
    case c1 = "C1"

    var id: String { rawValue }
    var rank: Int {
        switch self { case .preA1: return 0; case .a1: return 1; case .a2: return 2; case .b1: return 3; case .b2: return 4; case .c1: return 5 }
    }
    static func < (lhs: CEFRLevel, rhs: CEFRLevel) -> Bool { lhs.rank < rhs.rank }
    var name: String {
        switch self {
        case .preA1: return "Starting English"
        case .a1: return "Beginner"
        case .a2: return "Elementary"
        case .b1: return "Intermediate"
        case .b2: return "Upper intermediate"
        case .c1: return "Advanced"
        }
    }
    var spanishName: String {
        switch self {
        case .preA1: return "Empezando inglés"
        case .a1: return "Principiante"
        case .a2: return "Elemental"
        case .b1: return "Intermedio"
        case .b2: return "Intermedio alto"
        case .c1: return "Avanzado"
        }
    }
}

enum LearningGoal: String, Codable, CaseIterable, Identifiable, Hashable {
    case conversation, work, school, travel, pronunciation, vocabulary, reading, confidence
    var id: String { rawValue }
    var title: String {
        switch self {
        case .conversation: return "Everyday conversation"
        case .work: return "English for work"
        case .school: return "School & studying"
        case .travel: return "Travel & getting around"
        case .pronunciation: return "Pronunciation"
        case .vocabulary: return "Bigger vocabulary"
        case .reading: return "Reading & comprehension"
        case .confidence: return "Speak with confidence"
        }
    }
    var spanish: String {
        switch self {
        case .conversation: return "Conversaciones diarias"
        case .work: return "Inglés para el trabajo"
        case .school: return "Escuela y estudios"
        case .travel: return "Viajes y transporte"
        case .pronunciation: return "Pronunciación"
        case .vocabulary: return "Más vocabulario"
        case .reading: return "Lectura y comprensión"
        case .confidence: return "Hablar con confianza"
        }
    }
    var icon: String {
        switch self {
        case .conversation: return "bubble.left.and.bubble.right.fill"
        case .work: return "briefcase.fill"
        case .school: return "graduationcap.fill"
        case .travel: return "airplane"
        case .pronunciation: return "waveform"
        case .vocabulary: return "text.book.closed.fill"
        case .reading: return "book.pages.fill"
        case .confidence: return "figure.wave"
        }
    }
}

enum LearnerInterest: String, Codable, CaseIterable, Identifiable, Hashable {
    case food, family, travel, work, school, gaming, technology, music, movies, sports, shopping, community
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .family: return "figure.2.and.child.holdinghands"
        case .travel: return "map.fill"
        case .work: return "briefcase.fill"
        case .school: return "backpack.fill"
        case .gaming: return "gamecontroller.fill"
        case .technology: return "laptopcomputer"
        case .music: return "music.note"
        case .movies: return "film.fill"
        case .sports: return "sportscourt.fill"
        case .shopping: return "bag.fill"
        case .community: return "person.3.fill"
        }
    }
}

enum ConversationStyle: String, Codable, CaseIterable, Identifiable {
    case guided, balanced, immersion
    var id: String { rawValue }
    var title: String {
        switch self { case .guided: return "Guided"; case .balanced: return "Balanced"; case .immersion: return "Immersion" }
    }
    var subtitle: String {
        switch self {
        case .guided: return "More hints, translations and suggested replies"
        case .balanced: return "Hints when you need them, more English over time"
        case .immersion: return "Mostly English with minimal translation"
        }
    }
}

struct LearnerProfile: Codable, Equatable {
    var supportLanguage: SupportLanguage = .spanish
    var ageRange: LearnerAgeRange = .adult
    var startingLevel: CEFRLevel = .a1
    var selfReportedLevel: CEFRLevel = .a1
    var goals: Set<LearningGoal> = [.conversation, .vocabulary]
    var interests: Set<LearnerInterest> = [.food, .travel, .family]
    var conversationStyle: ConversationStyle = .balanced
    var conversationPracticeEnabled = true
    var voicePracticeEnabled = true
    var spanishHintsEnabled = true
    var studyMinutesPerDay = 10
    var studyDaysPerWeek = 6
    var preferredName = ""
    var placementScore = 0
    var createdAt = Date()

    static let starter = LearnerProfile()

    var greetingName: String { preferredName.trimmingCharacters(in: .whitespacesAndNewlines) }
    var isSpanishSupported: Bool { supportLanguage == .spanish && spanishHintsEnabled }
    var dailySessionLabel: String { "\(studyMinutesPerDay) min · \(studyDaysPerWeek) days/week" }
}
