import SwiftUI
import UserNotifications

struct OnboardingView: View {
    @EnvironmentObject private var store: WordStore
    @StateObject private var notifications = NotificationManager()
    @StateObject private var speechRecognition = SpeechRecognitionManager()

    @State private var step = 0
    @State private var profile = LearnerProfile.starter
    @State private var knownWords: Set<String> = []
    @State private var weeklyGoal = 35
    @State private var rhythm: ReminderRhythm = .balanced
    @State private var customReminderCount = 4
    @State private var startHour = 8
    @State private var endHour = 20
    @State private var permissionMessage = ""
    @State private var voicePermissionMessage = ""
    @State private var isFinishing = false

    private let totalSteps = 12

    var body: some View {
        ZStack {
            background
            VStack(spacing: 0) {
                header
                TabView(selection: $step) {
                    welcome.tag(0)
                    languagePage.tag(1)
                    agePage.tag(2)
                    goalsPage.tag(3)
                    levelPage.tag(4)
                    placementPage(title: "First, the basics", spanish: "Primero, lo básico", words: EnglishPlacementWord.foundation, accent: .teal).tag(5)
                    placementPage(title: "Everyday English", spanish: "Inglés cotidiano", words: EnglishPlacementWord.everyday, accent: .indigo).tag(6)
                    placementPage(title: "Stretch your English", spanish: "Sube el nivel", words: EnglishPlacementWord.stretch, accent: .purple).tag(7)
                    interestsPage.tag(8)
                    conversationPage.tag(9)
                    schedulePage.tag(10)
                    planRevealPage.tag(11)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.42, dampingFraction: 0.9), value: step)
                footer
            }
        }
        .preferredColorScheme(.light)
        .task { await notifications.refreshStatus() }
    }

    private var bilingual: Bool { profile.supportLanguage == .spanish }

    private var background: some View {
        ZStack {
            LinearGradient(colors: [Color.teal.opacity(0.15), Color.indigo.opacity(0.13), Color.white], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            Circle().fill(.purple.opacity(0.09)).frame(width: 300).blur(radius: 2).offset(x: 170, y: -320)
            Circle().fill(.mint.opacity(0.14)).frame(width: 250).blur(radius: 3).offset(x: -180, y: 330)
        }
    }

    private var header: some View {
        VStack(spacing: 11) {
            HStack {
                if step > 0 {
                    Button { withAnimation { step -= 1 } } label: {
                        Image(systemName: "chevron.left").font(.headline).frame(width: 42, height: 42).background(.white.opacity(0.8), in: Circle())
                    }
                } else { Color.clear.frame(width: 42, height: 42) }
                Spacer()
                Text("LEXIGLOW ENGLISH").font(.caption.bold()).tracking(1.8).foregroundStyle(.indigo)
                Spacer()
                Text("\(step + 1)/\(totalSteps)").font(.caption.bold()).foregroundStyle(.secondary).frame(width: 42)
            }
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(.black.opacity(0.06))
                    Capsule().fill(LinearGradient(colors: [.teal, .indigo, .purple], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geometry.size.width * CGFloat(step + 1) / CGFloat(totalSteps))
                }
            }.frame(height: 7)
        }.padding(.horizontal, 22).padding(.top, 10)
    }

    private var welcome: some View {
        VStack(spacing: 24) {
            Spacer()
            ZStack {
                Circle().fill(.white.opacity(0.78)).frame(width: 180, height: 180).shadow(color: .indigo.opacity(0.16), radius: 30, y: 14)
                Image(systemName: "bubble.left.and.bubble.right.fill").font(.system(size: 68)).foregroundStyle(LinearGradient(colors: [.teal, .indigo], startPoint: .top, endPoint: .bottom))
                Image(systemName: "sparkles").font(.title2).foregroundStyle(.purple).offset(x: 67, y: -60)
            }
            VStack(spacing: 12) {
                Text("Learn English for\nyour real life").font(.system(size: 40, weight: .bold, design: .rounded)).multilineTextAlignment(.center)
                Text("Conversation, vocabulary, listening, pronunciation, grammar and reading—built around your age, goals and daily life.")
                    .font(.title3).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
            HStack(spacing: 9) {
                pill("person.fill", "Personal")
                pill("bubble.left.fill", "Conversational")
                pill("chart.line.uptrend.xyaxis", "Adaptive")
            }
            Spacer()
        }.padding(24)
    }

    private var languagePage: some View {
        choicePageHeader(icon: "globe.americas.fill", title: "What language should help you?", spanish: "¿Qué idioma quieres usar como apoyo?", subtitle: "We'll teach in English, but can explain difficult ideas in a language you already know.") {
            VStack(spacing: 12) {
                ForEach(SupportLanguage.allCases) { language in
                    choiceButton(selected: profile.supportLanguage == language, icon: language == .spanish ? "character.bubble.fill" : "text.bubble.fill", title: language.title, subtitle: language.subtitle) {
                        profile.supportLanguage = language
                        profile.spanishHintsEnabled = language == .spanish
                    }
                }
                if profile.supportLanguage == .spanish {
                    infoCard("Perfecto", "Verás inglés primero y ayuda en español cuando sea útil. La meta es depender menos del español a medida que avanzas.", icon: "sparkles")
                }
            }
        }
    }

    private var agePage: some View {
        choicePageHeader(icon: "person.crop.circle.badge.questionmark", title: "Which age range fits you?", spanish: "¿Qué rango de edad te corresponde?", subtitle: "This changes examples, topics, tone and the situations we practice.") {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(LearnerAgeRange.allCases) { age in
                    Button {
                        profile.ageRange = age
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack { Text(age.title).font(.title3.bold()); Spacer(); Image(systemName: profile.ageRange == age ? "checkmark.circle.fill" : "circle") }
                            Text(age.subtitle).font(.caption).foregroundStyle(profile.ageRange == age ? .white.opacity(0.88) : .secondary).multilineTextAlignment(.leading)
                        }.frame(maxWidth: .infinity, minHeight: 95, alignment: .topLeading).padding(14)
                            .background(profile.ageRange == age ? .indigo : .white.opacity(0.75), in: RoundedRectangle(cornerRadius: 19))
                            .foregroundStyle(profile.ageRange == age ? .white : .primary)
                    }.buttonStyle(.plain)
                }
            }
        }
    }

    private var goalsPage: some View {
        choicePageHeader(icon: "scope", title: "Why do you want English?", spanish: "¿Para qué quieres aprender inglés?", subtitle: "Choose as many as you want. Your path will emphasize these skills.") {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(LearningGoal.allCases) { goal in
                    let selected = profile.goals.contains(goal)
                    Button {
                        if selected { if profile.goals.count > 1 { profile.goals.remove(goal) } } else { profile.goals.insert(goal) }
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            Image(systemName: goal.icon).font(.title2)
                            Text(bilingual ? goal.spanish : goal.title).font(.headline).multilineTextAlignment(.leading)
                        }.frame(maxWidth: .infinity, minHeight: 100, alignment: .topLeading).padding(15)
                            .background(selected ? .teal.opacity(0.18) : .white.opacity(0.75), in: RoundedRectangle(cornerRadius: 19))
                            .overlay(RoundedRectangle(cornerRadius: 19).stroke(selected ? .teal : .clear, lineWidth: 2))
                    }.buttonStyle(.plain)
                }
            }
        }
    }

    private var levelPage: some View {
        choicePageHeader(icon: "gauge.with.dots.needle.50percent", title: "How does English feel today?", spanish: "¿Cómo sientes tu inglés hoy?", subtitle: "Don't worry about being exact—we'll adjust after the quick placement check.") {
            VStack(spacing: 11) {
                ForEach(CEFRLevel.allCases) { level in
                    choiceButton(selected: profile.selfReportedLevel == level, icon: level.rank < 2 ? "leaf.fill" : (level.rank < 4 ? "sparkles" : "crown.fill"), title: "\(level.rawValue) · \(bilingual ? level.spanishName : level.name)", subtitle: levelDescription(level)) {
                        profile.selfReportedLevel = level
                    }
                }
            }
        }
    }

    private func placementPage(title: String, spanish: String, words: [EnglishPlacementWord], accent: Color) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(bilingual ? spanish : title).font(.system(size: 31, weight: .bold, design: .rounded))
                    Text(bilingual ? "Toca solo las palabras que entiendes sin traducirlas." : "Tap only the words you understand without needing to translate them.").foregroundStyle(.secondary)
                }
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(words) { item in
                        let selected = knownWords.contains(item.word)
                        Button {
                            if selected { knownWords.remove(item.word) } else { knownWords.insert(item.word) }
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                HStack { Text(item.word).font(.headline); Spacer(); Image(systemName: selected ? "checkmark.circle.fill" : "circle") }
                                Text(item.example).font(.caption2).foregroundStyle(selected ? .white.opacity(0.85) : .secondary).lineLimit(2)
                            }.frame(maxWidth: .infinity, minHeight: 76, alignment: .topLeading).padding(13)
                                .background(selected ? accent : .white.opacity(0.75), in: RoundedRectangle(cornerRadius: 17)).foregroundStyle(selected ? .white : .primary)
                        }.buttonStyle(.plain)
                    }
                }
                Text(bilingual ? "No es un examen. Esto solo nos ayuda a comenzar en el lugar correcto." : "This isn't a test. It only helps us start you in the right place.")
                    .font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity).multilineTextAlignment(.center).padding(.top, 4)
            }.padding(24)
        }
    }

    private var interestsPage: some View {
        choicePageHeader(icon: "heart.text.square.fill", title: "Make English about your world", spanish: "Haz que el inglés sea parte de tu mundo", subtitle: "We'll use these topics in examples, stories, vocabulary and conversations.") {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 11) {
                ForEach(LearnerInterest.allCases) { interest in
                    let selected = profile.interests.contains(interest)
                    Button {
                        if selected { if profile.interests.count > 1 { profile.interests.remove(interest) } } else { profile.interests.insert(interest) }
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: interest.icon).font(.title2)
                            Text(interest.title).font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.75)
                        }.frame(maxWidth: .infinity, minHeight: 82).background(selected ? .purple.opacity(0.18) : .white.opacity(0.75), in: RoundedRectangle(cornerRadius: 18))
                            .overlay(RoundedRectangle(cornerRadius: 18).stroke(selected ? .purple : .clear, lineWidth: 2))
                    }.buttonStyle(.plain)
                }
            }
        }
    }

    private var conversationPage: some View {
        choicePageHeader(icon: "bubble.left.and.bubble.right.fill", title: "How conversational should learning feel?", spanish: "¿Qué tan conversacional quieres aprender?", subtitle: "You can practice by choosing replies, typing freely, or speaking out loud.") {
            VStack(spacing: 12) {
                ForEach(ConversationStyle.allCases) { style in
                    choiceButton(selected: profile.conversationStyle == style, icon: style == .guided ? "lifepreserver.fill" : (style == .balanced ? "slider.horizontal.3" : "message.fill"), title: style.title, subtitle: style.subtitle) { profile.conversationStyle = style }
                }
                Toggle(isOn: $profile.conversationPracticeEnabled) { Label("Conversation practice", systemImage: "bubble.left.and.bubble.right") }.padding().background(.white.opacity(0.74), in: RoundedRectangle(cornerRadius: 18))
                Toggle(isOn: $profile.voicePracticeEnabled) { Label("Speak replies out loud", systemImage: "mic.fill") }.padding().background(.white.opacity(0.74), in: RoundedRectangle(cornerRadius: 18))
                if bilingual {
                    Toggle(isOn: $profile.spanishHintsEnabled) { Label("Spanish hints when needed", systemImage: "character.bubble") }.padding().background(.white.opacity(0.74), in: RoundedRectangle(cornerRadius: 18))
                }
            }
        }
    }

    private var schedulePage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(bilingual ? "Construyamos una rutina que puedas mantener" : "Let's build a routine you can keep").font(.system(size: 31, weight: .bold, design: .rounded))
                VStack(spacing: 16) {
                    metricSlider(title: bilingual ? "Minutos por día" : "Minutes per day", value: $profile.studyMinutesPerDay, range: 5...30, step: 5, suffix: "min")
                    metricSlider(title: bilingual ? "Días por semana" : "Days per week", value: $profile.studyDaysPerWeek, range: 3...7, step: 1, suffix: "days")
                    metricSlider(title: bilingual ? "Palabras por semana" : "Words per week", value: $weeklyGoal, range: 14...70, step: 7, suffix: "words")
                }.padding(20).background(.white.opacity(0.76), in: RoundedRectangle(cornerRadius: 24))
                Text(bilingual ? "Recordatorios" : "Reminders").font(.title3.bold())
                Picker("Rhythm", selection: $rhythm) {
                    ForEach(ReminderRhythm.allCases) { Text($0.title).tag($0) }
                }.pickerStyle(.segmented).onChange(of: rhythm) { _, newValue in if newValue != .custom { customReminderCount = newValue.suggestedCount } }
                if rhythm == .custom { Stepper("\(customReminderCount) reminders/day", value: $customReminderCount, in: 1...8) }
                HStack {
                    Stepper("Start \(hourLabel(startHour))", value: $startHour, in: 6...14)
                    Stepper("End \(hourLabel(endHour))", value: $endHour, in: 16...23)
                }.font(.caption.bold())
            }.padding(24)
        }
    }

    private var planRevealPage: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "point.3.connected.trianglepath.dotted").font(.system(size: 58)).foregroundStyle(.indigo)
                VStack(spacing: 7) {
                    Text(bilingual ? "Tu ruta está lista" : "Your learning path is ready").font(.system(size: 33, weight: .bold, design: .rounded)).multilineTextAlignment(.center)
                    Text("\(assessedLevel.rawValue) · \(bilingual ? assessedLevel.spanishName : assessedLevel.name)").font(.headline).foregroundStyle(.indigo)
                }
                VStack(spacing: 0) {
                    planRow("bubble.left.and.bubble.right.fill", bilingual ? "Conversación real" : "Real conversation", profile.conversationStyle.subtitle)
                    Divider().padding(.leading, 62)
                    planRow("calendar", "\(profile.studyMinutesPerDay) min · \(profile.studyDaysPerWeek) days/week", bilingual ? "Sesiones cortas que se adaptan a tu ritmo" : "Short sessions that adapt to your pace")
                    Divider().padding(.leading, 62)
                    planRow("text.book.closed.fill", "\(weeklyGoal) words/week", bilingual ? "Vocabulario conectado a tus metas" : "Vocabulary connected to your goals")
                    Divider().padding(.leading, 62)
                    planRow("person.fill", profile.ageRange.title, bilingual ? "Ejemplos y temas apropiados para tu edad" : "Age-relevant examples and topics")
                    Divider().padding(.leading, 62)
                    planRow("heart.fill", profile.interests.prefix(3).map(\.title).joined(separator: " · "), bilingual ? "Temas que te interesan" : "Topics you care about")
                }.background(.white.opacity(0.78), in: RoundedRectangle(cornerRadius: 24))

                permissionCard(icon: "bell.badge.fill", title: bilingual ? "Recordatorios de aprendizaje" : "Learning reminders", status: notifications.authorized ? (bilingual ? "Listos" : "Ready") : (permissionMessage.isEmpty ? (bilingual ? "Te pediremos permiso al comenzar" : "We'll ask permission when you begin") : permissionMessage), granted: notifications.authorized)
                if profile.voicePracticeEnabled {
                    permissionCard(icon: "mic.fill", title: bilingual ? "Práctica de voz" : "Voice practice", status: voicePermissionMessage.isEmpty ? (bilingual ? "Micrófono y reconocimiento de voz" : "Microphone + speech recognition") : voicePermissionMessage, granted: false)
                }
                Text(bilingual ? "Puedes cambiar cualquier opción después en Configuración." : "You can change any of these choices later in Settings.").font(.caption).foregroundStyle(.secondary)
            }.padding(24)
        }
    }

    private func choicePageHeader<Content: View>(icon: String, title: String, spanish: String, subtitle: String, @ViewBuilder content: () -> Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 19) {
                Image(systemName: icon).font(.system(size: 42)).foregroundStyle(.indigo)
                VStack(alignment: .leading, spacing: 7) {
                    Text(bilingual ? spanish : title).font(.system(size: 31, weight: .bold, design: .rounded))
                    Text(subtitle).foregroundStyle(.secondary)
                }
                content()
            }.padding(24)
        }
    }

    private func pill(_ icon: String, _ text: String) -> some View { Label(text, systemImage: icon).font(.caption.bold()).padding(.horizontal, 11).padding(.vertical, 9).background(.white.opacity(0.74), in: Capsule()) }

    private func choiceButton(selected: Bool, icon: String, title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon).font(.title2).frame(width: 38).foregroundStyle(selected ? .white : .indigo)
                VStack(alignment: .leading, spacing: 3) { Text(title).font(.headline); Text(subtitle).font(.caption).foregroundStyle(selected ? .white.opacity(0.82) : .secondary) }
                Spacer(); Image(systemName: selected ? "checkmark.circle.fill" : "circle")
            }.padding(16).background(selected ? .indigo : .white.opacity(0.75), in: RoundedRectangle(cornerRadius: 20)).foregroundStyle(selected ? .white : .primary)
        }.buttonStyle(.plain)
    }

    private func infoCard(_ title: String, _ text: String, icon: String) -> some View {
        HStack(alignment: .top, spacing: 12) { Image(systemName: icon).foregroundStyle(.orange); VStack(alignment: .leading, spacing: 4) { Text(title).bold(); Text(text).font(.subheadline).foregroundStyle(.secondary) } }.padding().background(.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
    }

    private func metricSlider(title: String, value: Binding<Int>, range: ClosedRange<Int>, step: Int, suffix: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack { Text(title).font(.headline); Spacer(); Text("\(value.wrappedValue) \(suffix)").font(.headline).foregroundStyle(.indigo) }
            Slider(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = Int($0.rounded()) }), in: Double(range.lowerBound)...Double(range.upperBound), step: Double(step)).tint(.indigo)
        }
    }

    private func planRow(_ icon: String, _ title: String, _ subtitle: String) -> some View {
        HStack(spacing: 14) { Image(systemName: icon).font(.title3).foregroundStyle(.indigo).frame(width: 34); VStack(alignment: .leading, spacing: 3) { Text(title).font(.headline); Text(subtitle).font(.caption).foregroundStyle(.secondary) }; Spacer() }.padding(17)
    }

    private func permissionCard(icon: String, title: String, status: String, granted: Bool) -> some View {
        HStack(spacing: 13) { Image(systemName: granted ? "checkmark.circle.fill" : icon).font(.title2).foregroundStyle(granted ? .green : .indigo); VStack(alignment: .leading, spacing: 3) { Text(title).font(.headline); Text(status).font(.caption).foregroundStyle(.secondary) }; Spacer() }.padding(16).background(.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 19))
    }

    private var footer: some View {
        VStack(spacing: 8) {
            Button {
                if step < totalSteps - 1 { withAnimation { step += 1 } }
                else { finishOnboarding() }
            } label: {
                HStack { Text(step == totalSteps - 1 ? (isFinishing ? (bilingual ? "Preparando tu ruta…" : "Building your path…") : (bilingual ? "Comenzar mi ruta" : "Start my path")) : (step == 0 ? "Build my English plan" : (bilingual ? "Continuar" : "Continue"))); if !isFinishing { Image(systemName: "arrow.right") } }
                    .frame(maxWidth: .infinity).padding(.vertical, 15).font(.headline)
            }.buttonStyle(.borderedProminent).buttonBorderShape(.roundedRectangle(radius: 19)).tint(.indigo).disabled(isFinishing)
            if step == totalSteps - 1 { Button(bilingual ? "Empezar sin permisos" : "Start without permissions") { complete(scheduleNotifications: false) }.font(.caption.bold()).foregroundStyle(.secondary) }
        }.padding(.horizontal, 24).padding(.bottom, 12).padding(.top, 9).background(.ultraThinMaterial)
    }

    private var assessedLevel: CEFRLevel {
        let foundation = EnglishPlacementWord.foundation.filter { knownWords.contains($0.word) }.count
        let everyday = EnglishPlacementWord.everyday.filter { knownWords.contains($0.word) }.count
        let stretch = EnglishPlacementWord.stretch.filter { knownWords.contains($0.word) }.count
        let score = foundation + everyday * 2 + stretch * 3
        let quizLevel: CEFRLevel
        switch score {
        case 0...4: quizLevel = .preA1
        case 5...10: quizLevel = .a1
        case 11...17: quizLevel = .a2
        case 18...25: quizLevel = .b1
        case 26...32: quizLevel = .b2
        default: quizLevel = .c1
        }
        let blendedRank = Int(round((Double(quizLevel.rank) * 0.72) + (Double(profile.selfReportedLevel.rank) * 0.28)))
        return CEFRLevel.allCases.first(where: { $0.rank == blendedRank }) ?? quizLevel
    }

    private var placementScore: Int { EnglishPlacementWord.all.filter { knownWords.contains($0.word) }.count }

    private func levelDescription(_ level: CEFRLevel) -> String {
        switch level {
        case .preA1: return bilingual ? "Conozco algunas palabras y frases." : "I know a few words and phrases."
        case .a1: return bilingual ? "Puedo presentarme y pedir cosas básicas." : "I can introduce myself and ask for basic things."
        case .a2: return bilingual ? "Puedo manejar conversaciones cortas y conocidas." : "I can handle short, familiar conversations."
        case .b1: return bilingual ? "Puedo hablar de trabajo, planes y experiencias." : "I can discuss work, plans and experiences."
        case .b2: return bilingual ? "Puedo conversar con bastante naturalidad." : "I can converse fairly naturally."
        case .c1: return bilingual ? "Quiero más precisión, fluidez y vocabulario avanzado." : "I want more precision, fluency and advanced vocabulary."
        }
    }

    private func hourLabel(_ hour: Int) -> String { let normalized = hour % 12 == 0 ? 12 : hour % 12; return "\(normalized) \(hour < 12 ? "AM" : "PM")" }

    private func finishOnboarding() {
        isFinishing = true
        Task {
            profile.startingLevel = assessedLevel
            profile.placementScore = placementScore
            if profile.voicePracticeEnabled {
                let voiceGranted = await speechRecognition.requestPermissions()
                voicePermissionMessage = voiceGranted ? (bilingual ? "Listo para practicar hablando" : "Voice practice ready") : (bilingual ? "Puedes activarlo más tarde" : "You can enable this later")
            }
            let notificationGranted = await notifications.requestAuthorization()
            permissionMessage = notificationGranted ? (bilingual ? "Recordatorios activados" : "Reminders enabled") : (bilingual ? "Puedes activarlos después" : "You can enable these later")
            complete(scheduleNotifications: notificationGranted)
        }
    }

    private func complete(scheduleNotifications: Bool) {
        let plan = LearningPlan(
            assessedLevel: vocabularyLevel(from: assessedLevel),
            wordsPerWeek: weeklyGoal,
            remindersPerDay: rhythm == .custom ? customReminderCount : rhythm.suggestedCount,
            startHour: startHour,
            endHour: max(startHour + 2, endHour),
            rhythm: rhythm,
            knownEasy: EnglishPlacementWord.foundation.filter { knownWords.contains($0.word) }.count,
            knownIntermediate: EnglishPlacementWord.everyday.filter { knownWords.contains($0.word) }.count,
            knownAdvanced: EnglishPlacementWord.stretch.filter { knownWords.contains($0.word) }.count,
            createdAt: .now
        )
        store.completeOnboarding(with: plan, profile: profile)
        if scheduleNotifications {
            Task { await notifications.schedule(words: store.words, count: plan.remindersPerDay, startHour: plan.startHour, endHour: plan.endHour) }
        }
        isFinishing = false
    }

    private func vocabularyLevel(from level: CEFRLevel) -> VocabularyLevel {
        switch level { case .preA1, .a1: return .easy; case .a2, .b1: return .intermediate; case .b2, .c1: return .advanced }
    }
}

struct EnglishPlacementWord: Identifiable, Hashable {
    let word: String
    let example: String
    let level: CEFRLevel
    var id: String { "\(level.rawValue)-\(word)" }

    static let foundation = [
        EnglishPlacementWord(word: "today", example: "I work today.", level: .preA1),
        EnglishPlacementWord(word: "hungry", example: "I'm hungry.", level: .preA1),
        EnglishPlacementWord(word: "because", example: "I stayed because it was raining.", level: .a1),
        EnglishPlacementWord(word: "usually", example: "I usually wake up early.", level: .a1),
        EnglishPlacementWord(word: "borrow", example: "Can I borrow your pen?", level: .a1),
        EnglishPlacementWord(word: "enough", example: "That's enough for today.", level: .a1),
        EnglishPlacementWord(word: "quiet", example: "This room is quiet.", level: .a1),
        EnglishPlacementWord(word: "choose", example: "Choose one answer.", level: .a1)
    ]
    static let everyday = [
        EnglishPlacementWord(word: "appointment", example: "I have an appointment at three.", level: .a2),
        EnglishPlacementWord(word: "instead", example: "Let's walk instead.", level: .a2),
        EnglishPlacementWord(word: "improve", example: "I want to improve my English.", level: .a2),
        EnglishPlacementWord(word: "although", example: "Although I was tired, I went.", level: .b1),
        EnglishPlacementWord(word: "reliable", example: "She's a reliable coworker.", level: .b1),
        EnglishPlacementWord(word: "eventually", example: "Eventually, we found the address.", level: .b1),
        EnglishPlacementWord(word: "afford", example: "I can't afford that right now.", level: .b1),
        EnglishPlacementWord(word: "aware", example: "I wasn't aware of the change.", level: .b1)
    ]
    static let stretch = [
        EnglishPlacementWord(word: "subtle", example: "There is a subtle difference.", level: .b2),
        EnglishPlacementWord(word: "compelling", example: "She made a compelling argument.", level: .b2),
        EnglishPlacementWord(word: "ambiguous", example: "The instructions were ambiguous.", level: .b2),
        EnglishPlacementWord(word: "meticulous", example: "He is meticulous about details.", level: .c1),
        EnglishPlacementWord(word: "nuanced", example: "The issue requires a nuanced answer.", level: .c1),
        EnglishPlacementWord(word: "pragmatic", example: "We need a pragmatic solution.", level: .c1),
        EnglishPlacementWord(word: "articulate", example: "She can articulate the idea clearly.", level: .c1),
        EnglishPlacementWord(word: "inevitable", example: "Some change is inevitable.", level: .b2)
    ]
    static var all: [EnglishPlacementWord] { foundation + everyday + stretch }
}
