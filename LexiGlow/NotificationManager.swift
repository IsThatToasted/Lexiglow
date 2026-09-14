import Foundation
import Combine
import UserNotifications

@MainActor
final class NotificationManager: ObservableObject {
    @Published var authorized = false
    @Published var status: UNAuthorizationStatus = .notDetermined

    func refreshStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        status = settings.authorizationStatus
        authorized = status == .authorized || status == .provisional || status == .ephemeral
    }

    func requestAuthorization() async -> Bool {
        do {
            authorized = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
            await refreshStatus()
            return authorized
        } catch {
            authorized = false
            return false
        }
    }

    func requestAndSchedule(words: [Word], count: Int, startHour: Int, endHour: Int) async {
        let granted = await requestAuthorization()
        guard granted else { return }
        await schedule(words: words, count: count, startHour: startHour, endHour: endHour)
    }

    func schedule(words: [Word], count: Int, startHour: Int, endHour: Int) async {
        guard !words.isEmpty else { return }
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        let safeCount = max(1, min(8, count))
        let span = max(1, endHour - startHour)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        for day in 0..<7 {
            guard let baseDate = calendar.date(byAdding: .day, value: day, to: today) else { continue }
            for slot in 0..<safeCount {
                let word = words[(day * safeCount + slot) % words.count]
                let content = UNMutableNotificationContent()
                content.title = "\(word.term)  •  \(word.phonetic)"
                content.body = "\(word.definition)\n“\(word.example)”"
                content.sound = .default
                content.categoryIdentifier = "WORD_REVIEW"
                content.userInfo = ["word": word.term, "deepLink": "lexiglow://word?term=\(word.term.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? word.term)"]

                let fraction = Double(slot) / Double(max(1, safeCount - 1))
                let hour = startHour + Int((fraction * Double(span)).rounded())
                let minute = (slot * 11 + day * 3) % 45
                guard let fireDate = calendar.date(bySettingHour: min(hour, endHour), minute: minute, second: 0, of: baseDate), fireDate > .now else { continue }
                let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                try? await center.add(UNNotificationRequest(identifier: "word-\(word.id.uuidString)-\(day)-\(slot)", content: content, trigger: trigger))
            }
        }
    }
}
