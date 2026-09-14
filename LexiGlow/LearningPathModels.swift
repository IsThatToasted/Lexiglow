import Foundation

enum PathSkill: String, Codable, CaseIterable, Identifiable {
    case conversation, vocabulary, grammar, listening, pronunciation, reading, writing
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .conversation: return "bubble.left.and.bubble.right.fill"
        case .vocabulary: return "text.book.closed.fill"
        case .grammar: return "character.book.closed.fill"
        case .listening: return "ear.fill"
        case .pronunciation: return "waveform"
        case .reading: return "book.fill"
        case .writing: return "pencil.line"
        }
    }
}

struct PathLesson: Identifiable {
    let id: String
    let title: String
    let spanishTitle: String
    let subtitle: String
    let spanishSubtitle: String
    let skill: PathSkill
    let minutes: Int
    let level: CEFRLevel
    let scenario: String
}

struct PathUnit: Identifiable {
    let id: String
    let title: String
    let spanishTitle: String
    let level: CEFRLevel
    let description: String
    let spanishDescription: String
    let lessons: [PathLesson]
}

enum LearningPathBuilder {
    static func build(for profile: LearnerProfile) -> [PathUnit] {
        let base = max(0, profile.startingLevel.rank)
        let levels = CEFRLevel.allCases.filter { $0.rank >= base }.prefix(4)
        return levels.enumerated().map { index, level in
            unit(level: level, index: index, profile: profile)
        }
    }

    private static func unit(level: CEFRLevel, index: Int, profile: LearnerProfile) -> PathUnit {
        let interest = profile.interests.first?.title.lowercased() ?? "everyday life"
        let goal = profile.goals.first?.title.lowercased() ?? "conversation"
        let ageTone = profile.ageRange.contentTone
        let specs: [(PathSkill, String, String, String, String)] = [
            (.conversation, "Real conversation", "Conversación real", "Practice a useful dialogue for \(interest).", "Practica un diálogo útil sobre \(interest)."),
            (.vocabulary, "Words you can use", "Palabras que puedes usar", "Learn high-frequency words connected to \(goal).", "Aprende palabras frecuentes relacionadas con tu meta."),
            (.listening, "Hear it naturally", "Escúchalo de forma natural", "Train your ear with short, natural phrases.", "Entrena tu oído con frases cortas y naturales."),
            (.pronunciation, "Sound clearer", "Pronuncia con claridad", "Practice stress, rhythm and a common Spanish-to-English sound contrast.", "Practica acento, ritmo y un sonido difícil para hispanohablantes."),
            (.grammar, "Build the pattern", "Construye el patrón", "Learn one grammar pattern through examples instead of rules alone.", "Aprende una estructura con ejemplos, no solo reglas."),
            (.reading, "Read for meaning", "Lee para comprender", "Use context to understand a short \(ageTone) passage.", "Usa el contexto para entender una lectura corta."),
            (.writing, "Make it yours", "Hazlo tuyo", "Write a short response using this unit's language.", "Escribe una respuesta corta usando el lenguaje de esta unidad.")
        ]
        let lessons = specs.enumerated().map { lessonIndex, spec in
            PathLesson(
                id: "\(level.rawValue)-\(lessonIndex)",
                title: spec.1,
                spanishTitle: spec.2,
                subtitle: spec.3,
                spanishSubtitle: spec.4,
                skill: spec.0,
                minutes: max(3, min(12, profile.studyMinutesPerDay / 2 + (lessonIndex % 3))),
                level: level,
                scenario: scenario(for: profile, skill: spec.0, unitIndex: index)
            )
        }
        return PathUnit(
            id: level.rawValue,
            title: "\(level.rawValue) · \(level.name)",
            spanishTitle: "\(level.rawValue) · \(level.spanishName)",
            level: level,
            description: unitDescription(level: level, interest: interest),
            spanishDescription: "Avanza con situaciones reales, vocabulario útil y práctica guiada.",
            lessons: lessons
        )
    }

    private static func unitDescription(level: CEFRLevel, interest: String) -> String {
        switch level {
        case .preA1: return "Build survival phrases and recognize essential words for \(interest)."
        case .a1: return "Handle introductions, simple needs and predictable everyday situations."
        case .a2: return "Connect sentences and manage common conversations with more independence."
        case .b1: return "Explain experiences, opinions and plans with useful detail."
        case .b2: return "Speak more naturally, understand nuance and handle unfamiliar situations."
        case .c1: return "Refine precision, register, idioms and confident spontaneous expression."
        }
    }

    private static func scenario(for profile: LearnerProfile, skill: PathSkill, unitIndex: Int) -> String {
        let interest = profile.interests.first?.title ?? "everyday life"
        switch skill {
        case .conversation: return "A short role-play about \(interest.lowercased()) where you choose or say your reply."
        case .pronunciation: return profile.supportLanguage == .spanish ? "Focus on a Spanish-speaker challenge such as /ɪ/ vs /iː/, final consonants, or English stress." : "Focus on stress, rhythm and clear vowel contrasts."
        default: return "Personalized for \(profile.ageRange.title), \(interest.lowercased()), and \(profile.goals.first?.title.lowercased() ?? "your goal")."
        }
    }
}
