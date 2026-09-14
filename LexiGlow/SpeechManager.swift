import AVFoundation
import Combine

@MainActor
final class SpeechManager: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    static let shared = SpeechManager()
    private let synth = AVSpeechSynthesizer()
    @Published var isSpeaking = false
    @Published var rate: Float = 0.44
    @Published var voiceCode = "en-US"
    @Published var selectedVoiceIdentifier: String = ""

    override private init() {
        super.init()
        synth.delegate = self
        selectedVoiceIdentifier = bestVoice(for: voiceCode)?.identifier ?? ""
    }

    var availableVoices: [AVSpeechSynthesisVoice] {
        AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.hasPrefix("en") }
            .sorted {
                if $0.quality != $1.quality { return $0.quality.rawValue > $1.quality.rawValue }
                return $0.name < $1.name
            }
    }

    var activeVoiceName: String {
        resolvedVoice()?.name ?? "System voice"
    }

    func chooseBestVoice() {
        selectedVoiceIdentifier = bestVoice(for: voiceCode)?.identifier ?? ""
    }

    func speak(_ text: String, slower: Bool = false) {
        synth.stopSpeaking(at: .immediate)
        let cleaned = text.replacingOccurrences(of: "\n\n+", with: "\n", options: .regularExpression)
        let utterance = AVSpeechUtterance(string: cleaned)
        utterance.voice = resolvedVoice()
        utterance.rate = slower ? 0.36 : rate
        utterance.pitchMultiplier = 0.98
        utterance.volume = 1
        utterance.preUtteranceDelay = 0.08
        utterance.postUtteranceDelay = 0.12
        synth.usesApplicationAudioSession = true
        synth.speak(utterance)
    }

    func toggle(_ text: String) {
        if synth.isSpeaking { synth.stopSpeaking(at: .word) } else { speak(text) }
    }

    func stop() { synth.stopSpeaking(at: .immediate) }

    private func resolvedVoice() -> AVSpeechSynthesisVoice? {
        if !selectedVoiceIdentifier.isEmpty,
           let voice = AVSpeechSynthesisVoice(identifier: selectedVoiceIdentifier) { return voice }
        return bestVoice(for: voiceCode) ?? AVSpeechSynthesisVoice(language: voiceCode)
    }

    private func bestVoice(for language: String) -> AVSpeechSynthesisVoice? {
        let candidates = AVSpeechSynthesisVoice.speechVoices().filter { $0.language == language }
        return candidates.sorted {
            if $0.quality != $1.quality { return $0.quality.rawValue > $1.quality.rawValue }
            let preferred = ["Samantha", "Ava", "Zoe", "Daniel", "Jamie", "Serena"]
            return (preferred.firstIndex(of: $0.name) ?? 999) < (preferred.firstIndex(of: $1.name) ?? 999)
        }.first
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) { Task { @MainActor in isSpeaking = true } }
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) { Task { @MainActor in isSpeaking = false } }
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) { Task { @MainActor in isSpeaking = false } }
}
