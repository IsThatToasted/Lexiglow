import Foundation

enum VocabularyLevel: String, Codable, CaseIterable, Identifiable {
    case easy = "Building foundations"
    case intermediate = "Expanding vocabulary"
    case advanced = "Advanced vocabulary"

    var id: String { rawValue }
    var shortName: String {
        switch self {
        case .easy: return "Foundation"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        }
    }
    var symbol: String {
        switch self {
        case .easy: return "leaf.fill"
        case .intermediate: return "sparkles"
        case .advanced: return "crown.fill"
        }
    }
}

enum ReminderRhythm: String, Codable, CaseIterable, Identifiable {
    case gentle
    case balanced
    case focused
    case custom

    var id: String { rawValue }
    var title: String {
        switch self {
        case .gentle: return "Gentle"
        case .balanced: return "Balanced"
        case .focused: return "Focused"
        case .custom: return "Custom"
        }
    }
    var subtitle: String {
        switch self {
        case .gentle: return "1–2 helpful nudges per day"
        case .balanced: return "3–4 reminders across your day"
        case .focused: return "5–6 short learning moments"
        case .custom: return "Choose your own pace"
        }
    }
    var suggestedCount: Int {
        switch self {
        case .gentle: return 2
        case .balanced: return 4
        case .focused: return 6
        case .custom: return 3
        }
    }
}

struct LearningPlan: Codable, Equatable {
    var assessedLevel: VocabularyLevel
    var wordsPerWeek: Int
    var remindersPerDay: Int
    var startHour: Int
    var endHour: Int
    var rhythm: ReminderRhythm
    var knownEasy: Int
    var knownIntermediate: Int
    var knownAdvanced: Int
    var createdAt: Date

    var dailyNewWords: Int { max(1, Int(ceil(Double(wordsPerWeek) / 7.0))) }
    var reviewGoal: Int { max(dailyNewWords + 2, Int(ceil(Double(wordsPerWeek) / 4.0))) }
    var estimatedMinutesPerDay: Int { max(2, min(15, dailyNewWords * 2 + remindersPerDay / 2)) }

    static let starter = LearningPlan(
        assessedLevel: .intermediate,
        wordsPerWeek: 25,
        remindersPerDay: 4,
        startHour: 9,
        endHour: 20,
        rhythm: .balanced,
        knownEasy: 0,
        knownIntermediate: 0,
        knownAdvanced: 0,
        createdAt: .now
    )
}

struct QuizWord: Identifiable, Hashable {
    let word: String
    let level: VocabularyLevel
    var id: String { "\(level.rawValue)-\(word)" }
}

extension QuizWord {
    static let easy: [QuizWord] = [
        "abundant", "cautious", "drowsy", "eager", "fragile", "generous", "hostile", "ordinary", "reluctant", "vivid"
    ].map { QuizWord(word: $0, level: .easy) }

    static let intermediate: [QuizWord] = [
        "ambiguous", "coherent", "diligent", "eloquent", "frivolous", "impartial", "meticulous", "pragmatic", "resilient", "subtle"
    ].map { QuizWord(word: $0, level: .intermediate) }

    static let advanced: [QuizWord] = [
        "antediluvian", "circumlocution", "deleterious", "equivocate", "intransigent", "lachrymose", "perspicacious", "recalcitrant", "sesquipedalian", "vicissitude"
    ].map { QuizWord(word: $0, level: .advanced) }
}
