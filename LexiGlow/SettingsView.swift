import SwiftUI
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject var store: WordStore
    @Environment(\.openURL) private var openURL
    @StateObject private var notifications = NotificationManager()
    @State private var status = "Checking permission…"

    var body: some View {
        Form {
            Section("Your smart plan") {
                LabeledContent("Starting level", value: store.learningPlan.assessedLevel.shortName)
                Stepper("Weekly goal: \(store.learningPlan.wordsPerWeek) words", value: weeklyGoalBinding, in: 7...70, step: 7)
                LabeledContent("Estimated time", value: "~\(store.learningPlan.estimatedMinutesPerDay) min/day")
                Button("Retake vocabulary assessment") { store.restartOnboarding() }
            }

            Section("Reminders") {
                Stepper("Notifications: \(store.reminderCount) per day", value: $store.reminderCount, in: 1...8)
                Picker("Start", selection: $store.reminderStartHour) { ForEach(6..<16) { Text(hour($0)).tag($0) } }
                Picker("End", selection: $store.reminderEndHour) { ForEach(16..<24) { Text(hour($0)).tag($0) } }
                Button {
                    Task {
                        await notifications.requestAndSchedule(words: store.words, count: store.reminderCount, startHour: store.reminderStartHour, endHour: store.reminderEndHour)
                        await updateStatusText()
                    }
                } label: {
                    Label("Enable or reschedule reminders", systemImage: "bell.badge.fill")
                }
                if notifications.status == .denied {
                    Button("Open iPhone notification settings") {
                        if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                    }
                }
                Text(status).font(.caption).foregroundStyle(.secondary)
            }

            Section("Daily review") {
                Stepper("Review goal: \(store.dailyGoal) words", value: $store.dailyGoal, in: 1...30)
            }

            Section("Reader voice") {
                Picker("Accent", selection: Binding(get: { SpeechManager.shared.voiceCode }, set: { SpeechManager.shared.voiceCode = $0 })) {
                    Text("American").tag("en-US")
                    Text("British").tag("en-GB")
                    Text("Australian").tag("en-AU")
                }
            }

            Section("Widgets") {
                Text("After installing, long-press the Home Screen or Lock Screen, choose Add Widget, and select LexiGlow.")
            }

            Section("Prototype") {
                Text("Your assessment and learning plan are stored locally on this iPhone. No account or server is required.")
            }
        }
        .navigationTitle("Settings")
        .task { await updateStatusText() }
    }

    private var weeklyGoalBinding: Binding<Int> {
        Binding(
            get: { store.learningPlan.wordsPerWeek },
            set: { value in
                var plan = store.learningPlan
                plan.wordsPerWeek = value
                store.learningPlan = plan
                store.dailyGoal = plan.reviewGoal
            }
        )
    }

    private func updateStatusText() async {
        await notifications.refreshStatus()
        switch notifications.status {
        case .authorized, .provisional, .ephemeral: status = "Notifications are enabled. Tap above after changing the schedule."
        case .denied: status = "Notifications are blocked in iPhone Settings."
        case .notDetermined: status = "Notification permission has not been requested yet."
        @unknown default: status = "Notification status is unavailable."
        }
    }

    private func hour(_ value: Int) -> String {
        let formatter = DateFormatter(); formatter.dateFormat = "h a"
        return formatter.string(from: Calendar.current.date(bySettingHour: value, minute: 0, second: 0, of: .now) ?? .now)
    }
}
