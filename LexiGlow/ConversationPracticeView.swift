import SwiftUI

struct ConversationPracticeView: View {
    @EnvironmentObject var store: WordStore
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Practice real conversations").font(.largeTitle.bold())
                    Text(store.learnerProfile.isSpanishSupported ? "Practica sin presión. Usa las pistas en español cuando las necesites." : "Practice without pressure. Use hints when you need them.")
                        .foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading)
                ForEach(ConversationLibrary.scenarios(for: store.learnerProfile)) { scenario in
                    NavigationLink { ConversationSessionView(scenario: scenario) } label: {
                        HStack(spacing: 15) {
                            Image(systemName: scenario.icon).font(.title2).frame(width: 48, height: 48).background(.teal.opacity(0.13), in: Circle())
                            VStack(alignment: .leading, spacing: 4) {
                                Text(store.learnerProfile.isSpanishSupported ? scenario.spanishTitle : scenario.title).font(.headline)
                                Text("\(scenario.level.rawValue) · 3–5 min").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer(); Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                        }.padding().background(.background, in: RoundedRectangle(cornerRadius: 20)).shadow(color: .black.opacity(0.05), radius: 10, y: 4)
                    }.buttonStyle(.plain)
                }
            }.padding()
        }.navigationTitle("Conversation")
    }
}

struct ConversationSessionView: View {
    @EnvironmentObject var store: WordStore
    @ObservedObject private var speech = SpeechManager.shared
    @StateObject private var recognition = SpeechRecognitionManager()
    let scenario: ConversationScenario
    @State private var turnIndex = 0
    @State private var selectedReply: ConversationReply?
    @State private var showTranslation = false
    @State private var typedReply = ""
    @State private var completed = false

    private var turn: ConversationTurn { scenario.turns[min(turnIndex, scenario.turns.count - 1)] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack { Label(scenario.level.rawValue, systemImage: scenario.icon); Spacer(); Text("\(turnIndex + 1)/\(scenario.turns.count)") }.font(.subheadline.bold()).foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 12) {
                    Text(turn.speaker).font(.caption.bold()).foregroundStyle(.secondary)
                    Text(turn.english).font(.system(size: 28, weight: .semibold, design: .rounded))
                    HStack {
                        Button { speech.speak(turn.english) } label: { Label("Listen", systemImage: "speaker.wave.2.fill") }
                        if store.learnerProfile.isSpanishSupported {
                            Button { withAnimation { showTranslation.toggle() } } label: { Label(showTranslation ? "Hide Spanish" : "Español", systemImage: "text.bubble") }
                        }
                    }.buttonStyle(.bordered)
                    if showTranslation && store.learnerProfile.isSpanishSupported { Text(turn.spanish).foregroundStyle(.secondary).transition(.opacity) }
                }.padding(20).background(.indigo.opacity(0.09), in: RoundedRectangle(cornerRadius: 24))

                Text("Your reply").font(.title3.bold())
                if store.learnerProfile.conversationStyle != .immersion {
                    ForEach(turn.suggestedReplies) { reply in
                        Button {
                            selectedReply = reply
                            typedReply = reply.english
                            speech.speak(reply.english, slower: true)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(reply.english).font(.headline)
                                if store.learnerProfile.isSpanishSupported && store.learnerProfile.conversationStyle == .guided { Text(reply.spanish).font(.caption).foregroundStyle(.secondary) }
                            }.frame(maxWidth: .infinity, alignment: .leading).padding().background(selectedReply?.id == reply.id ? .teal.opacity(0.16) : .secondary.opacity(0.07), in: RoundedRectangle(cornerRadius: 17))
                        }.buttonStyle(.plain)
                    }
                }

                TextField("Type your own reply", text: $typedReply, axis: .vertical).textFieldStyle(.roundedBorder).lineLimit(2...5)

                if store.learnerProfile.voicePracticeEnabled {
                    Button {
                        Task {
                            if recognition.isListening { recognition.stop() }
                            else { await recognition.start() }
                        }
                    } label: {
                        Label(recognition.isListening ? "Stop listening" : "Say your reply", systemImage: recognition.isListening ? "stop.circle.fill" : "mic.fill")
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                    }.buttonStyle(.bordered)
                    if !recognition.transcript.isEmpty {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("I heard:").font(.caption.bold()).foregroundStyle(.secondary)
                            Text(recognition.transcript)
                            Button("Use this reply") { typedReply = recognition.transcript }
                        }.padding().frame(maxWidth: .infinity, alignment: .leading).background(.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
                    }
                }

                Button(turnIndex == scenario.turns.count - 1 ? "Finish conversation" : "Continue") {
                    if turnIndex < scenario.turns.count - 1 {
                        turnIndex += 1; selectedReply = nil; typedReply = ""; showTranslation = false; recognition.transcript = ""
                    } else {
                        if !completed { store.recordLessonCompletion(id: "conversation.\(scenario.id)", xp: 35) }
                        completed = true
                    }
                }.buttonStyle(.borderedProminent).frame(maxWidth: .infinity).disabled(typedReply.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                if completed {
                    Label("Conversation complete · +35 XP", systemImage: "checkmark.seal.fill").font(.headline).foregroundStyle(.green).frame(maxWidth: .infinity)
                }
            }.padding()
        }.navigationTitle(store.learnerProfile.isSpanishSupported ? scenario.spanishTitle : scenario.title).navigationBarTitleDisplayMode(.inline).onDisappear { recognition.stop() }
    }
}
