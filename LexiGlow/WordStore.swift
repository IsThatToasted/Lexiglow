import Foundation
import SwiftUI

@MainActor
final class WordStore: ObservableObject {
    static let currentOnboardingVersion = 3

    @Published var words: [Word] = [] { didSet { saveWords() } }
    @Published var selectedTab = 0
    @Published var presentedWord: Word?
    @Published var xp = 0 { didSet { saveSettings() } }
    @Published var longestStreak = 1 { didSet { saveSettings() } }
    @Published var reminderCount = 4 { didSet { saveSettings() } }
    @Published var reminderStartHour = 9 { didSet { saveSettings() } }
    @Published var reminderEndHour = 20 { didSet { saveSettings() } }
    @Published var streak = 1
    @Published var dailyGoal = 5 { didSet { saveSettings() } }
    @Published var reviewedToday = 0
    @Published var hasCompletedOnboarding = false { didSet { saveSettings() } }
    @Published var learningPlan: LearningPlan = .starter { didSet { saveSettings() } }
    @Published var learnerProfile: LearnerProfile = .starter { didSet { saveProfile() } }
    @Published var completedLessonIDs: Set<String> = [] { didSet { saveCompletions() } }

    private let wordsKey = "lexiglow.words.v1"
    private let settingsKey = "lexiglow.settings.v2"
    private let profileKey = "lexiglow.learnerProfile.v3"
    private let completionKey = "lexiglow.completedLessons.v3"
    private let onboardingVersionKey = "lexiglow.onboardingVersion"
    private var isLoading = true

    init() {
        load()
        isLoading = false
    }

    var currentWord: Word { dueWords.first ?? words.first ?? Word.starter[0] }
    var dueWords: [Word] { words.filter { $0.nextReview <= .now }.sorted { $0.nextReview < $1.nextReview } }
    var masteredCount: Int { words.filter { $0.intervalDays >= 21 }.count }
    var weeklyProgress: Int { min(learningPlan.wordsPerWeek, reviewedToday) }
    var pathProgress: Double {
        let total = LearningPathBuilder.build(for: learnerProfile).reduce(0) { $0 + $1.lessons.count }
        guard total > 0 else { return 0 }
        let relevantIDs = Set(LearningPathBuilder.build(for: learnerProfile).flatMap { $0.lessons.map(\.id) })
        let completed = completedLessonIDs.intersection(relevantIDs).count
        return min(1, Double(completed) / Double(total))
    }

    func completeOnboarding(with plan: LearningPlan, profile: LearnerProfile) {
        learningPlan = plan
        learnerProfile = profile
        reminderCount = plan.remindersPerDay
        reminderStartHour = plan.startHour
        reminderEndHour = plan.endHour
        dailyGoal = max(plan.reviewGoal, profile.studyMinutesPerDay / 2)
        UserDefaults.standard.set(Self.currentOnboardingVersion, forKey: onboardingVersionKey)
        hasCompletedOnboarding = true
        saveSettings()
        saveProfile()
    }

    // Compatibility with older call sites.
    func completeOnboarding(with plan: LearningPlan) {
        completeOnboarding(with: plan, profile: learnerProfile)
    }

    func restartOnboarding() {
        UserDefaults.standard.set(0, forKey: onboardingVersionKey)
        hasCompletedOnboarding = false
    }

    func recordLessonCompletion(id: String, xp reward: Int) {
        guard !completedLessonIDs.contains(id) else { return }
        completedLessonIDs.insert(id)
        xp += reward
        Haptics.success()
    }

    func grade(_ word: Word, quality: Int) {
        guard let index = words.firstIndex(where: { $0.id == word.id }) else { return }
        var item = words[index]
        let q = max(0, min(5, quality))
        if q < 3 {
            item.intervalDays = 1
        } else if item.reviewCount == 0 {
            item.intervalDays = 1
        } else if item.reviewCount == 1 {
            item.intervalDays = 6
        } else {
            item.intervalDays = max(1, Int((Double(item.intervalDays) * item.easeFactor).rounded()))
        }
        item.easeFactor = max(1.3, item.easeFactor + (0.1 - Double(5-q) * (0.08 + Double(5-q) * 0.02)))
        item.reviewCount += 1
        item.nextReview = Calendar.current.date(byAdding: .day, value: item.intervalDays, to: .now) ?? .now
        words[index] = item
        reviewedToday += 1
        xp += max(5, quality * 2)
        Haptics.success()
    }

    func toggleFavorite(_ word: Word) {
        guard let index = words.firstIndex(where: { $0.id == word.id }) else { return }
        words[index].isFavorite.toggle()
    }

    func addWord(term: String, definition: String, example: String) {
        guard !words.contains(where: { $0.term.caseInsensitiveCompare(term) == .orderedSame }) else { return }
        words.append(Word(term: term, phonetic: "", partOfSpeech: "custom", definition: definition, example: example, synonyms: [], mnemonic: "Your own saved word."))
    }

    func addLookup(_ result: DictionaryLookupResult, difficulty: Int = 2) {
        guard !words.contains(where: { $0.term.caseInsensitiveCompare(result.term) == .orderedSame }) else { return }
        words.append(Word(term: result.term, phonetic: result.phonetic, partOfSpeech: result.partOfSpeech,
                          definition: result.definition, example: result.example, synonyms: result.synonyms,
                          mnemonic: "Connect this word to a real moment in your life.", difficulty: difficulty))
    }

    func contains(_ term: String) -> Bool {
        words.contains { $0.term.caseInsensitiveCompare(term) == .orderedSame }
    }

    func openWord(term: String) {
        if let match = words.first(where: { $0.term.caseInsensitiveCompare(term) == .orderedSame }) { presentedWord = match }
        else { Task { if let result = try? await DictionaryService.shared.lookup(term) { addLookup(result); presentedWord = words.first { $0.term.caseInsensitiveCompare(term) == .orderedSame } } } }
    }

    func handle(url: URL) {
        if url.host == "review" { selectedTab = 2 }
        if url.host == "reader" { selectedTab = 3 }
        if url.host == "conversation" { selectedTab = 2 }
        if url.host == "word", let term = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "term" })?.value { openWord(term: term) }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: wordsKey), let decoded = try? JSONDecoder().decode([Word].self, from: data) {
            words = decoded
        } else {
            words = Word.starter
        }
        if let data = UserDefaults.standard.data(forKey: settingsKey), let settings = try? JSONDecoder().decode(Settings.self, from: data) {
            reminderCount = settings.count
            reminderStartHour = settings.start
            reminderEndHour = settings.end
            dailyGoal = settings.goal
            learningPlan = settings.learningPlan
            xp = settings.xp
            longestStreak = settings.longestStreak
            let version = UserDefaults.standard.integer(forKey: onboardingVersionKey)
            hasCompletedOnboarding = settings.hasCompletedOnboarding && version >= Self.currentOnboardingVersion
        }
        if let data = UserDefaults.standard.data(forKey: profileKey), let decoded = try? JSONDecoder().decode(LearnerProfile.self, from: data) {
            learnerProfile = decoded
        }
        if let values = UserDefaults.standard.array(forKey: completionKey) as? [String] {
            completedLessonIDs = Set(values)
        }
    }

    private func saveWords() {
        guard !isLoading else { return }
        if let data = try? JSONEncoder().encode(words) { UserDefaults.standard.set(data, forKey: wordsKey) }
    }

    private func saveProfile() {
        guard !isLoading else { return }
        if let data = try? JSONEncoder().encode(learnerProfile) { UserDefaults.standard.set(data, forKey: profileKey) }
    }

    private func saveCompletions() {
        guard !isLoading else { return }
        UserDefaults.standard.set(Array(completedLessonIDs), forKey: completionKey)
    }

    private func saveSettings() {
        guard !isLoading else { return }
        let settings = Settings(
            count: reminderCount,
            start: reminderStartHour,
            end: reminderEndHour,
            goal: dailyGoal,
            hasCompletedOnboarding: hasCompletedOnboarding,
            learningPlan: learningPlan,
            xp: xp,
            longestStreak: longestStreak
        )
        if let data = try? JSONEncoder().encode(settings) { UserDefaults.standard.set(data, forKey: settingsKey) }
    }

    private struct Settings: Codable {
        let count: Int
        let start: Int
        let end: Int
        let goal: Int
        let hasCompletedOnboarding: Bool
        let learningPlan: LearningPlan
        var xp: Int = 0
        var longestStreak: Int = 1
    }
}

enum Haptics {
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}
