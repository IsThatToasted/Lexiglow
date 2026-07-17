import SwiftUI
import UserNotifications

struct OnboardingView: View {
    @EnvironmentObject private var store: WordStore
    @StateObject private var notifications = NotificationManager()
    @State private var step = 0
    @State private var knownWords: Set<String> = []
    @State private var weeklyGoal = 25
    @State private var rhythm: ReminderRhythm = .balanced
    @State private var customReminderCount = 4
    @State private var startHour = 9
    @State private var endHour = 20
    @State private var permissionMessage = ""
    @State private var isFinishing = false

    private let totalSteps = 7

    var body: some View {
        ZStack {
            onboardingBackground
            VStack(spacing: 0) {
                header
                TabView(selection: $step) {
                    welcome.tag(0)
                    quizPage(title: "Start with the familiar", subtitle: "Select every word you already know.", words: QuizWord.easy, color: .mint).tag(1)
                    quizPage(title: "Now stretch a little", subtitle: "There is no penalty for leaving a word unselected.", words: QuizWord.intermediate, color: .indigo).tag(2)
                    quizPage(title: "Advanced word check", subtitle: "Only select words you could confidently explain.", words: QuizWord.advanced, color: .purple).tag(3)
                    goalPage.tag(4)
                    reminderPage.tag(5)
                    planPage.tag(6)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.45, dampingFraction: 0.9), value: step)
                footer
            }
        }
        .preferredColorScheme(.light)
    }

    private var onboardingBackground: some View {
        ZStack {
            LinearGradient(colors: [Color.indigo.opacity(0.18), Color.purple.opacity(0.12), Color.white], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            Circle().fill(.purple.opacity(0.12)).frame(width: 280).blur(radius: 2).offset(x: 150, y: -300)
            Circle().fill(.mint.opacity(0.16)).frame(width: 240).blur(radius: 3).offset(x: -160, y: 310)
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            HStack {
                if step > 0 {
                    Button { withAnimation { step -= 1 } } label: {
                        Image(systemName: "chevron.left").font(.headline).frame(width: 42, height: 42).background(.white.opacity(0.75), in: Circle())
                    }
                } else { Color.clear.frame(width: 42, height: 42) }
                Spacer()
                Text("LEXIGLOW").font(.caption.bold()).tracking(2.2).foregroundStyle(.indigo)
                Spacer()
                Color.clear.frame(width: 42, height: 42)
            }
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(.black.opacity(0.07))
                    Capsule().fill(LinearGradient(colors: [.indigo, .purple], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geometry.size.width * CGFloat(step + 1) / CGFloat(totalSteps))
                }
            }.frame(height: 7)
        }.padding(.horizontal, 22).padding(.top, 10)
    }

    private var welcome: some View {
        VStack(spacing: 24) {
            Spacer()
            ZStack {
                Circle().fill(.white.opacity(0.72)).frame(width: 180, height: 180).shadow(color: .indigo.opacity(0.16), radius: 30, y: 14)
                Image(systemName: "text.book.closed.fill").font(.system(size: 72)).foregroundStyle(LinearGradient(colors: [.indigo, .purple], startPoint: .top, endPoint: .bottom))
                Image(systemName: "sparkle").font(.title).foregroundStyle(.purple).offset(x: 68, y: -62)
            }
            VStack(spacing: 12) {
                Text("Words that meet you\nwhere you are")
                    .font(.system(size: 38, weight: .bold, design: .rounded)).multilineTextAlignment(.center)
                Text("A two-minute vocabulary check helps LexiGlow create a learning rhythm that feels effortless—not overwhelming.")
                    .font(.title3).foregroundStyle(.secondary).multilineTextAlignment(.center).padding(.horizontal, 10)
            }
            HStack(spacing: 10) {
                featurePill("brain.head.profile", "Adaptive")
                featurePill("bell.badge.fill", "Timely")
                featurePill("waveform", "Spoken")
            }
            Spacer()
        }.padding(24)
    }

    private func featurePill(_ icon: String, _ text: String) -> some View {
        Label(text, systemImage: icon).font(.caption.bold()).padding(.horizontal, 12).padding(.vertical, 9).background(.white.opacity(0.72), in: Capsule())
    }

    private func quizPage(title: String, subtitle: String, words: [QuizWord], color: Color) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(title).font(.system(size: 32, weight: .bold, design: .rounded))
                    Text(subtitle).font(.body).foregroundStyle(.secondary)
                }
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 13) {
                    ForEach(words) { item in
                        let selected = knownWords.contains(item.word)
                        Button {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                if selected { knownWords.remove(item.word) } else { knownWords.insert(item.word) }
                            }
                        } label: {
                            HStack {
                                Text(item.word.capitalized).font(.headline).lineLimit(1).minimumScaleFactor(0.75)
                                Spacer(minLength: 4)
                                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                            }
                            .foregroundStyle(selected ? .white : .primary)
                            .padding(.horizontal, 14).frame(height: 58)
                            .background(selected ? color : .white.opacity(0.72), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .shadow(color: selected ? color.opacity(0.22) : .clear, radius: 10, y: 5)
                        }.buttonStyle(.plain)
                    }
                }
                Text("Selected: \(words.filter { knownWords.contains($0.word) }.count) of \(words.count)")
                    .font(.caption.bold()).foregroundStyle(.secondary).frame(maxWidth: .infinity)
            }.padding(24)
        }
    }

    private var goalPage: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "calendar.badge.clock").font(.system(size: 60)).foregroundStyle(.indigo)
            VStack(spacing: 8) {
                Text("What feels achievable?").font(.system(size: 32, weight: .bold, design: .rounded)).multilineTextAlignment(.center)
                Text("You can change this anytime. We will mix new words with smart reviews.").foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
            VStack(spacing: 16) {
                Text("\(weeklyGoal)").font(.system(size: 68, weight: .bold, design: .rounded)).contentTransition(.numericText())
                Text("words per week").font(.title3.bold()).foregroundStyle(.secondary)
                Slider(value: Binding(get: { Double(weeklyGoal) }, set: { weeklyGoal = Int($0.rounded()) }), in: 7...70, step: 7).tint(.indigo)
                HStack { Text("Relaxed"); Spacer(); Text("Ambitious") }.font(.caption).foregroundStyle(.secondary)
            }.padding(22).background(.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 28))
            Text("About \(max(1, Int(ceil(Double(weeklyGoal) / 7.0)))) new words each day")
                .font(.headline).padding(.horizontal, 16).padding(.vertical, 10).background(.indigo.opacity(0.1), in: Capsule())
            Spacer()
        }.padding(24)
    }

    private var reminderPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Choose your rhythm").font(.system(size: 32, weight: .bold, design: .rounded))
                    Text("LexiGlow will space reminders between your preferred hours and prioritize words that need attention.").foregroundStyle(.secondary)
                }
                ForEach(ReminderRhythm.allCases) { option in
                    Button {
                        rhythm = option
                        if option != .custom { customReminderCount = option.suggestedCount }
                    } label: {
                        HStack(spacing: 15) {
                            Image(systemName: rhythm == option ? "checkmark.circle.fill" : "circle")
                                .font(.title2).foregroundStyle(rhythm == option ? .indigo : .secondary)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(option.title).font(.headline)
                                Text(option.subtitle).font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }.padding(17).background(.white.opacity(rhythm == option ? 0.92 : 0.65), in: RoundedRectangle(cornerRadius: 22))
                    }.buttonStyle(.plain)
                }
                if rhythm == .custom {
                    Stepper("\(customReminderCount) reminders per day", value: $customReminderCount, in: 1...8)
                        .padding().background(.white.opacity(0.7), in: RoundedRectangle(cornerRadius: 18))
                }
                VStack(spacing: 4) {
                    Picker("From", selection: $startHour) { ForEach(6..<16) { Text(hour($0)).tag($0) } }
                    Divider()
                    Picker("Until", selection: $endHour) { ForEach(16..<24) { Text(hour($0)).tag($0) } }
                }.padding(.horizontal).background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 22))
            }.padding(24)
        }
    }

    private var planPage: some View {
        ScrollView {
            VStack(spacing: 22) {
                ZStack {
                    Circle().fill(.indigo.opacity(0.12)).frame(width: 118, height: 118)
                    Image(systemName: assessedLevel.symbol).font(.system(size: 48)).foregroundStyle(.indigo)
                }
                VStack(spacing: 8) {
                    Text("Your smart plan is ready").font(.system(size: 32, weight: .bold, design: .rounded)).multilineTextAlignment(.center)
                    Text("Starting level: \(assessedLevel.shortName)").font(.headline).foregroundStyle(.indigo)
                }
                VStack(spacing: 0) {
                    planRow("calendar", "\(weeklyGoal) words each week", "A steady mix of new and review words")
                    Divider().padding(.leading, 58)
                    planRow("bell.badge", "\(customReminderCount) reminders daily", "Quietly spaced from \(hour(startHour)) to \(hour(endHour))")
                    Divider().padding(.leading, 58)
                    planRow("brain", "Adaptive reviews", "Difficult words return sooner; mastered words appear less")
                    Divider().padding(.leading, 58)
                    planRow("clock", "About \(estimatedMinutes) minutes a day", "Designed to fit into natural phone moments")
                }.background(.white.opacity(0.78), in: RoundedRectangle(cornerRadius: 26))
                VStack(spacing: 10) {
                    Label("Notification permission", systemImage: notifications.authorized ? "checkmark.circle.fill" : "bell.badge.fill")
                        .font(.headline).foregroundStyle(notifications.authorized ? .green : .primary)
                    Text(permissionMessage.isEmpty ? "On the next tap, iOS may ask permission to show your vocabulary reminders." : permissionMessage)
                        .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }.padding(.horizontal)
            }.padding(24)
        }
    }

    private func planRow(_ icon: String, _ title: String, _ subtitle: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.title3).foregroundStyle(.indigo).frame(width: 32)
            VStack(alignment: .leading, spacing: 3) { Text(title).font(.headline); Text(subtitle).font(.caption).foregroundStyle(.secondary) }
            Spacer()
        }.padding(17)
    }

    private var footer: some View {
        VStack(spacing: 10) {
            Button {
                if step < totalSteps - 1 { withAnimation { step += 1 } }
                else { finishOnboarding() }
            } label: {
                HStack {
                    Text(step == totalSteps - 1 ? (isFinishing ? "Building your plan…" : "Enable reminders & begin") : (step == 0 ? "Personalize my plan" : "Continue"))
                    if !isFinishing { Image(systemName: "arrow.right") }
                }
                .frame(maxWidth: .infinity).padding(.vertical, 16).font(.headline)
            }
            .buttonStyle(.borderedProminent).buttonBorderShape(.roundedRectangle(radius: 20)).tint(.indigo).disabled(isFinishing)
            if step == totalSteps - 1 {
                Button("Continue without notifications") { complete(scheduleNotifications: false) }
                    .font(.subheadline.bold()).foregroundStyle(.secondary)
            }
        }.padding(.horizontal, 24).padding(.bottom, 14).background(.ultraThinMaterial)
    }

    private var assessedLevel: VocabularyLevel {
        let easy = QuizWord.easy.filter { knownWords.contains($0.word) }.count
        let intermediate = QuizWord.intermediate.filter { knownWords.contains($0.word) }.count
        let advanced = QuizWord.advanced.filter { knownWords.contains($0.word) }.count
        if advanced >= 6 || (intermediate >= 8 && advanced >= 3) { return .advanced }
        if intermediate >= 5 || easy >= 8 { return .intermediate }
        return .easy
    }

    private var estimatedMinutes: Int { max(2, min(15, Int(ceil(Double(weeklyGoal) / 7.0)) * 2 + customReminderCount / 2)) }

    private func finishOnboarding() {
        isFinishing = true
        Task {
            let plan = makePlan()
            let granted = await notifications.requestAuthorization()
            if granted {
                await notifications.schedule(words: store.words, count: plan.remindersPerDay, startHour: plan.startHour, endHour: plan.endHour)
                permissionMessage = "Reminders are enabled and your first week is scheduled."
            } else {
                permissionMessage = "Notifications were not enabled. You can turn them on later in Settings."
            }
            complete(scheduleNotifications: false)
        }
    }

    private func complete(scheduleNotifications: Bool) {
        store.completeOnboarding(with: makePlan())
        isFinishing = false
    }

    private func makePlan() -> LearningPlan {
        LearningPlan(
            assessedLevel: assessedLevel,
            wordsPerWeek: weeklyGoal,
            remindersPerDay: customReminderCount,
            startHour: startHour,
            endHour: endHour,
            rhythm: rhythm,
            knownEasy: QuizWord.easy.filter { knownWords.contains($0.word) }.count,
            knownIntermediate: QuizWord.intermediate.filter { knownWords.contains($0.word) }.count,
            knownAdvanced: QuizWord.advanced.filter { knownWords.contains($0.word) }.count,
            createdAt: .now
        )
    }

    private func hour(_ value: Int) -> String {
        let formatter = DateFormatter(); formatter.dateFormat = "h a"
        return formatter.string(from: Calendar.current.date(bySettingHour: value, minute: 0, second: 0, of: .now) ?? .now)
    }
}
