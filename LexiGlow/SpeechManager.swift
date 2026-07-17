import AVFoundation

@MainActor
final class SpeechManager: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    static let shared = SpeechManager()
    private let synth = AVSpeechSynthesizer()
    @Published var isSpeaking = false
    @Published var rate: Float = 0.48
    @Published var voiceCode = "en-US"

    override private init() {
        super.init()
        synth.delegate = self
    }

    func speak(_ text: String, slower: Bool = false) {
        synth.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: voiceCode)
        utterance.rate = slower ? 0.35 : rate
        utterance.pitchMultiplier = 1.0
        synth.speak(utterance)
    }

    func toggle(_ text: String) {
        if synth.isSpeaking { synth.stopSpeaking(at: .immediate) } else { speak(text) }
    }

    func stop() { synth.stopSpeaking(at: .immediate) }
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) { Task { @MainActor in isSpeaking = true } }
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) { Task { @MainActor in isSpeaking = false } }
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) { Task { @MainActor in isSpeaking = false } }
}
