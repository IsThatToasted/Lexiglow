import SwiftUI
import UserNotifications
import AVFoundation

struct SettingsView: View {
    @EnvironmentObject var store: WordStore
    @Environment(\.openURL) private var openURL
    @StateObject private var notifications = NotificationManager()
    @StateObject private var speechRecognition = SpeechRecognitionManager()
    @State private var status = "Checking permission…"
    @State private var voiceStatus = ""

    var body: some View {
        Form {
            Section("Learner profile") {
                Picker("Support language", selection: profileBinding(\.supportLanguage)) {
                    ForEach(SupportLanguage.allCases) { Text($0.title).tag($0) }
                }
                Picker("Age range", selection: profileBinding(\.ageRange)) {
                    ForEach(LearnerAgeRange.allCases) { Text($0.title).tag($0) }
                }
                LabeledContent("English level", value: "\(store.learnerProfile.startingLevel.rawValue) · \(store.learnerProfile.startingLevel.name)")
                Picker("Conversation style", selection: profileBinding(\.conversationStyle)) {
                    ForEach(ConversationStyle.allCases) { Text($0.title).tag($0) }
                }
                Toggle("Conversation practice", isOn: profileBinding(\.conversationPracticeEnabled))
                Toggle("Voice replies", isOn: profileBinding(\.voicePracticeEnabled))
                if store.learnerProfile.supportLanguage == .spanish { Toggle("Spanish hints", isOn: profileBinding(\.spanishHintsEnabled)) }
                Stepper("Study time: \(store.learnerProfile.studyMinutesPerDay) min/day", value: profileBinding(\.studyMinutesPerDay), in: 5...30, step: 5)
                Stepper("Study days: \(store.learnerProfile.studyDaysPerWeek)/week", value: profileBinding(\.studyDaysPerWeek), in: 3...7)
                Button("Rebuild profile & placement") { store.restartOnboarding() }
            }

            Section("Your learning path") {
                LabeledContent("Path progress", value: "\(Int(store.pathProgress * 100))%")
                LabeledContent("Lessons completed", value: "\(store.completedLessonIDs.count)")
                LabeledContent("XP", value: "\(store.xp)")
                Stepper("Weekly vocabulary: \(store.learningPlan.wordsPerWeek)", value: weeklyGoalBinding, in: 7...70, step: 7)
            }

            Section("Voice practice") {
                Button {
                    Task { let ok = await speechRecognition.requestPermissions(); voiceStatus = ok ? "Microphone and speech recognition are ready." : "Voice permissions are not enabled." }
                } label: { Label("Check voice permissions", systemImage: "mic.fill") }
                if !voiceStatus.isEmpty { Text(voiceStatus).font(.caption).foregroundStyle(.secondary) }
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
                } label: { Label("Enable or reschedule reminders", systemImage: "bell.badge.fill") }
                if notifications.status == .denied {
                    Button("Open iPhone notification settings") { if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) } }
                }
                Text(status).font(.caption).foregroundStyle(.secondary)
            }

            Section("Daily review") { Stepper("Review goal: \(store.dailyGoal) words", value: $store.dailyGoal, in: 1...30) }

            Section("Reader voice") {
                Picker("Accent", selection: Binding(get: { SpeechManager.shared.voiceCode }, set: { value in SpeechManager.shared.voiceCode = value; SpeechManager.shared.chooseBestVoice() })) {
                    Text("American").tag("en-US"); Text("British").tag("en-GB"); Text("Australian").tag("en-AU")
                }
                Picker("Installed voice", selection: Binding(get: { SpeechManager.shared.selectedVoiceIdentifier }, set: { SpeechManager.shared.selectedVoiceIdentifier = $0 })) {
                    ForEach(SpeechManager.shared.availableVoices.filter { $0.language == SpeechManager.shared.voiceCode }, id: \.identifier) { voice in
                        Text("\(voice.name) · \(qualityName(voice.quality))").tag(voice.identifier)
                    }
                }
                LabeledContent("Using", value: SpeechManager.shared.activeVoiceName)
                Text("For the most natural sound, install an Enhanced or Premium English voice in iPhone Settings → Accessibility → Spoken Content → Voices.").font(.caption).foregroundStyle(.secondary)
            }

            Section("Widgets") {
                Label("Widget extension included", systemImage: "rectangle.3.group.fill")
                Text("Launch LexiGlow once after reinstalling, then long-press the Home Screen → Edit → Add Widget and search for LexiGlow.")
                Text("In Sideloadly, keep Remove app extensions OFF so the widget extension is signed and installed.").font(.caption).foregroundStyle(.secondary)
            }

            Section("Privacy") {
                Text("Your learner profile, progress and assessment stay on this iPhone in this prototype. Voice transcription uses Apple's Speech framework when you choose to speak.")
            }
        }.navigationTitle("Settings").task { await updateStatusText() }
    }

    private func profileBinding<Value>(_ keyPath: WritableKeyPath<LearnerProfile, Value>) -> Binding<Value> {
        Binding(get: { store.learnerProfile[keyPath: keyPath] }, set: { newValue in var profile = store.learnerProfile; profile[keyPath: keyPath] = newValue; store.learnerProfile = profile })
    }

    private var weeklyGoalBinding: Binding<Int> {
        Binding(get: { store.learningPlan.wordsPerWeek }, set: { value in var plan = store.learningPlan; plan.wordsPerWeek = value; store.learningPlan = plan; store.dailyGoal = plan.reviewGoal })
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

    private func qualityName(_ quality: AVSpeechSynthesisVoiceQuality) -> String {
        switch quality { case .premium: return "Premium"; case .enhanced: return "Enhanced"; default: return "Standard" }
    }

    private func hour(_ value: Int) -> String {
        let formatter = DateFormatter(); formatter.dateFormat = "h a"
        return formatter.string(from: Calendar.current.date(bySettingHour: value, minute: 0, second: 0, of: .now) ?? .now)
    }
}
