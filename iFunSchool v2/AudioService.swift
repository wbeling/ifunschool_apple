import Foundation
import AVFoundation
import Combine

class AudioService: ObservableObject {
    static let shared = AudioService()

    private let soundKey = "is_sound_enabled"
    private let musicKey = "is_music_enabled"

    @Published var isSoundEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isSoundEnabled, forKey: soundKey)
            if !isSoundEnabled {
                stopAudioPrompt()
            }
        }
    }

    @Published var isMusicEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isMusicEnabled, forKey: musicKey)
            if !isMusicEnabled {
                stopMusic()
            }
        }
    }

    @Published var isPromptAudioPlaying: Bool = false

    private var soundPlayer: AVAudioPlayer?
    private var musicPlayer: AVAudioPlayer?

    // Native Synth & Speech Engine (B1)
    private var audioEngine: AVAudioEngine?
    private var synthPlayerNode: AVAudioPlayerNode?
    private let synthSampleRate: Double = 44_100
    private var speechSynthesizer: AVSpeechSynthesizer?
    private var speechDelegateBridge: SpeechDelegateBridge?
    private var activePromptToken: UUID = UUID()
    private var activePromptCompletion: (() -> Void)?
    private var promptWatchdogWorkItem: DispatchWorkItem?

    init() {
        // Default to true if key not set
        if UserDefaults.standard.object(forKey: soundKey) == nil {
            UserDefaults.standard.set(true, forKey: soundKey)
        }
        if UserDefaults.standard.object(forKey: musicKey) == nil {
            UserDefaults.standard.set(true, forKey: musicKey)
        }

        self.isSoundEnabled = UserDefaults.standard.bool(forKey: soundKey)
        self.isMusicEnabled = UserDefaults.standard.bool(forKey: musicKey)

        configureAudioSession()
    }

    private func configureAudioSession() {
        #if !os(macOS)
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.ambient, mode: .default)
            #if compiler(>=6.4)
            if #available(iOS 27.0, tvOS 27.0, visionOS 27.0, *) {
                Task {
                    do {
                        _ = try await AVAudioSession.sharedInstance().activate()
                    } catch {
                        print("AudioSession setup error: \(error.localizedDescription)")
                    }
                }
                return
            }
            #endif
            Task.detached(priority: .userInitiated) {
                do {
                    try AVAudioSession.sharedInstance().setActive(true)
                } catch {
                    print("AudioSession setup error: \(error.localizedDescription)")
                }
            }
        } catch {
            print("AudioSession setup error: \(error.localizedDescription)")
        }
        #endif
    }

    // MARK: - Sound Effects
    func playGoodSound() {
        stopAudioPrompt()
        guard isSoundEnabled else { return }
        let randomIndex = Int.random(in: 1...4)
        playSoundFile(named: "Good\(randomIndex)")
    }

    func playBadSound() {
        stopAudioPrompt()
        guard isSoundEnabled else { return }
        let randomIndex = Int.random(in: 1...4)
        playSoundFile(named: "Bad\(randomIndex)")
    }

    func playGameOverSound() {
        stopAudioPrompt()
        stopMusic()
        guard isSoundEnabled else { return }
        playSoundFile(named: "GameOver")
    }

    private func playSoundFile(named name: String) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "m4a") else {
            print("Sound file not found: \(name).m4a")
            return
        }

        do {
            soundPlayer = try AVAudioPlayer(contentsOf: url)
            soundPlayer?.volume = 1.0
            soundPlayer?.prepareToPlay()
            soundPlayer?.play()
        } catch {
            print("Error playing sound \(name): \(error.localizedDescription)")
        }
    }

    // MARK: - Background Music
    func startMusic() {
        guard isMusicEnabled else { return }
        let randomIndex = Int.random(in: 1...6)
        let musicName = "Music\(randomIndex)"

        guard let url = Bundle.main.url(forResource: musicName, withExtension: "m4a") else {
            print("Music file not found: \(musicName).m4a")
            return
        }

        do {
            stopMusic()
            musicPlayer = try AVAudioPlayer(contentsOf: url)
            musicPlayer?.numberOfLoops = -1 // Loop continuously during game
            musicPlayer?.volume = 0.6
            musicPlayer?.prepareToPlay()
            musicPlayer?.play()
        } catch {
            print("Error starting music \(musicName): \(error.localizedDescription)")
        }
    }

    func stopMusic() {
        if let player = musicPlayer, player.isPlaying {
            player.stop()
        }
        musicPlayer = nil
    }

    // MARK: - Native Audio Prompt Engine (AVAudioEngine Synth + AVSpeechSynthesizer)

    func playAudioPrompt(_ prompt: AudioPrompt, onFinished: (() -> Void)? = nil) {
        stopAudioPrompt()

        guard isSoundEnabled else {
            DispatchQueue.main.async {
                onFinished?()
            }
            return
        }

        let token = UUID()
        activePromptToken = token
        activePromptCompletion = onFinished
        isPromptAudioPlaying = true

        switch prompt {
        case .toneSequence(let events, _):
            playToneEvents(events, estimatedDuration: prompt.estimatedDuration, token: token)
        case .morse(let code, let unitDuration, let frequency):
            let events = buildMorseToneEvents(code: code, unitDuration: unitDuration, frequency: frequency)
            playToneEvents(events, estimatedDuration: prompt.estimatedDuration, token: token)
        case .speech(let text, let languageCode, let rate):
            playSpeechPrompt(text: text, languageCode: languageCode, rate: rate, estimatedDuration: prompt.estimatedDuration, token: token)
        }
    }

    func stopAudioPrompt() {
        activePromptToken = UUID()
        promptWatchdogWorkItem?.cancel()
        promptWatchdogWorkItem = nil
        activePromptCompletion = nil

        if let node = synthPlayerNode {
            node.stop()
        }
        if let synth = speechSynthesizer, synth.isSpeaking {
            synth.stopSpeaking(at: .immediate)
        }

        if isPromptAudioPlaying {
            if Thread.isMainThread {
                isPromptAudioPlaying = false
            } else {
                DispatchQueue.main.async {
                    self.isPromptAudioPlaying = false
                }
            }
        }
    }

    private func finishPromptIfCurrent(token: UUID) {
        let finishBlock = {
            guard self.activePromptToken == token else { return }
            self.promptWatchdogWorkItem?.cancel()
            self.promptWatchdogWorkItem = nil
            self.isPromptAudioPlaying = false
            let completion = self.activePromptCompletion
            self.activePromptCompletion = nil
            completion?()
        }

        if Thread.isMainThread {
            finishBlock()
        } else {
            DispatchQueue.main.async(execute: finishBlock)
        }
    }

    private func schedulePromptWatchdog(after delay: Double, token: UUID) {
        promptWatchdogWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.finishPromptIfCurrent(token: token)
        }
        promptWatchdogWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    private func buildMorseToneEvents(code: String, unitDuration: Double, frequency: Double) -> [AudioToneEvent] {
        var events: [AudioToneEvent] = []
        var cursor = 0.04
        let chars = Array(code)
        for (idx, ch) in chars.enumerated() {
            switch ch {
            case ".":
                events.append(AudioToneEvent(frequencies: [frequency], startTime: cursor, duration: unitDuration, waveform: .sine, gain: 0.72))
                cursor += unitDuration
                if idx + 1 < chars.count && chars[idx + 1] != " " {
                    cursor += unitDuration
                }
            case "-":
                let dahDuration = unitDuration * 3.0
                events.append(AudioToneEvent(frequencies: [frequency], startTime: cursor, duration: dahDuration, waveform: .sine, gain: 0.72))
                cursor += dahDuration
                if idx + 1 < chars.count && chars[idx + 1] != " " {
                    cursor += unitDuration
                }
            case " ":
                cursor += unitDuration * 3.0
            default:
                cursor += unitDuration
            }
        }
        return events
    }

    private func ensureAudioEngineReady() -> AVAudioPlayerNode? {
        if audioEngine == nil || synthPlayerNode == nil {
            let engine = AVAudioEngine()
            let player = AVAudioPlayerNode()
            engine.attach(player)
            guard let format = AVAudioFormat(standardFormatWithSampleRate: synthSampleRate, channels: 1) else {
                return nil
            }
            engine.connect(player, to: engine.mainMixerNode, format: format)
            engine.prepare()
            self.audioEngine = engine
            self.synthPlayerNode = player
        }

        guard let engine = audioEngine, let player = synthPlayerNode else { return nil }
        if !engine.isRunning {
            do {
                try engine.start()
            } catch {
                print("AVAudioEngine start error: \(error.localizedDescription)")
                return nil
            }
        }
        return player
    }

    private func playToneEvents(_ events: [AudioToneEvent], estimatedDuration: Double, token: UUID) {
        guard !events.isEmpty,
              let buffer = synthesizeBuffer(from: events),
              let player = ensureAudioEngineReady() else {
            finishPromptIfCurrent(token: token)
            return
        }

        schedulePromptWatchdog(after: estimatedDuration + 0.8, token: token)

        player.stop()
        player.scheduleBuffer(buffer, at: nil, options: .interrupts) { [weak self] in
            self?.finishPromptIfCurrent(token: token)
        }
        player.play()
    }

    private func synthesizeBuffer(from events: [AudioToneEvent]) -> AVAudioPCMBuffer? {
        guard let format = AVAudioFormat(standardFormatWithSampleRate: synthSampleRate, channels: 1) else {
            return nil
        }
        let maxEndTime = events.map { $0.startTime + $0.duration }.max() ?? 0.5
        let totalDuration = maxEndTime + 0.08
        let frameCount = AVAudioFrameCount(max(1, Int(ceil(totalDuration * synthSampleRate))))
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount
        guard let samples = buffer.floatChannelData?[0] else {
            return nil
        }

        for i in 0..<Int(frameCount) {
            samples[i] = 0
        }

        let twoPi = 2.0 * Double.pi
        for event in events {
            let startFrame = max(0, Int(event.startTime * synthSampleRate))
            let eventFrames = max(1, Int(event.duration * synthSampleRate))
            let endFrame = min(Int(frameCount), startFrame + eventFrames)
            guard startFrame < endFrame, !event.frequencies.isEmpty else { continue }

            let chordScale = 1.0 / sqrt(Double(event.frequencies.count))
            let fadeFrames = min(eventFrames / 3, Int(0.006 * synthSampleRate))

            for frame in startFrame..<endFrame {
                let localFrame = frame - startFrame
                let t = Double(localFrame) / synthSampleRate
                let envelope: Double
                if event.waveform == .piano {
                    let attack = fadeFrames > 0 ? min(1.0, Double(localFrame) / Double(fadeFrames)) : 1.0
                    let releaseFrames = min(eventFrames / 2, Int(0.04 * synthSampleRate))
                    let framesLeft = endFrame - frame
                    let release = releaseFrames > 0 && framesLeft < releaseFrames ? Double(framesLeft) / Double(releaseFrames) : 1.0
                    envelope = attack * exp(-t * 2.2) * release
                } else if event.waveform == .woodblock {
                    let wbAttackFrames = max(1, Int(0.0015 * synthSampleRate))
                    let attack = localFrame < wbAttackFrames ? Double(localFrame) / Double(wbAttackFrames) : 1.0
                    let releaseFrames = min(eventFrames / 3, Int(0.008 * synthSampleRate))
                    let framesLeft = endFrame - frame
                    let release = releaseFrames > 0 && framesLeft < releaseFrames ? Double(framesLeft) / Double(releaseFrames) : 1.0
                    envelope = attack * exp(-t * 48.0) * release
                } else {
                    let attack = fadeFrames > 0 && localFrame < fadeFrames
                        ? 0.5 * (1.0 - cos(Double.pi * Double(localFrame) / Double(fadeFrames)))
                        : 1.0
                    let framesLeft = endFrame - frame
                    let release = fadeFrames > 0 && framesLeft < fadeFrames
                        ? 0.5 * (1.0 - cos(Double.pi * Double(framesLeft) / Double(fadeFrames)))
                        : 1.0
                    envelope = attack * release
                }

                var mix = 0.0
                for freq in event.frequencies {
                    let phase = twoPi * freq * t
                    switch event.waveform {
                    case .sine:
                        mix += sin(phase)
                    case .piano:
                        mix += sin(phase)
                            + 0.35 * sin(2.0 * phase) * exp(-t * 3.0)
                            + 0.16 * sin(3.0 * phase) * exp(-t * 4.5)
                            + 0.08 * sin(4.0 * phase) * exp(-t * 6.0)
                    case .triangle:
                        let normPhase = (freq * t).truncatingRemainder(dividingBy: 1.0)
                        mix += 4.0 * abs(normPhase - 0.5) - 1.0
                    case .square:
                        mix += sin(phase) >= 0 ? 0.65 : -0.65
                    case .woodblock:
                        mix += sin(phase)
                            + 0.42 * sin(2.76 * phase) * exp(-t * 70.0)
                            + 0.18 * sin(5.40 * phase) * exp(-t * 95.0)
                    }
                }
                samples[frame] += Float(mix * chordScale * envelope * Double(event.gain))
            }
        }

        // Normalize gently if polyphonic mix peaks above 0.85
        var maxAbs: Float = 0.0
        for i in 0..<Int(frameCount) {
            let v = abs(samples[i])
            if v > maxAbs { maxAbs = v }
        }
        if maxAbs > 0.85 {
            let norm = 0.85 / maxAbs
            for i in 0..<Int(frameCount) {
                samples[i] *= norm
            }
        }

        return buffer
    }

    private func playSpeechPrompt(text: String, languageCode: String, rate: Float, estimatedDuration: Double, token: UUID) {
        if speechSynthesizer == nil {
            let synth = AVSpeechSynthesizer()
            let bridge = SpeechDelegateBridge { [weak self] finishedToken in
                self?.finishPromptIfCurrent(token: finishedToken)
            }
            synth.delegate = bridge
            self.speechSynthesizer = synth
            self.speechDelegateBridge = bridge
        }

        guard let synth = speechSynthesizer, let bridge = speechDelegateBridge else {
            finishPromptIfCurrent(token: token)
            return
        }

        bridge.currentToken = token
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = resolveSpeechVoice(for: languageCode)
        let clampedRate = min(AVSpeechUtteranceMaximumSpeechRate, max(AVSpeechUtteranceMinimumSpeechRate, rate))
        utterance.rate = clampedRate
        utterance.volume = 1.0

        schedulePromptWatchdog(after: min(6.0, estimatedDuration + 1.5), token: token)
        synth.speak(utterance)
    }

    private func resolveSpeechVoice(for languageCode: String) -> AVSpeechSynthesisVoice? {
        if let exact = AVSpeechSynthesisVoice(language: languageCode) {
            return exact
        }
        let lowered = languageCode.lowercased()
        let basePrefix = lowered.split(separator: "-").first.map(String.init) ?? lowered
        let allVoices = AVSpeechSynthesisVoice.speechVoices()
        if let prefixMatch = allVoices.first(where: { $0.language.lowercased().hasPrefix(basePrefix + "-") }) {
            return prefixMatch
        }
        return AVSpeechSynthesisVoice(language: "en-US")
    }
}

private final class SpeechDelegateBridge: NSObject, AVSpeechSynthesizerDelegate {
    var currentToken: UUID = UUID()
    private let onComplete: (UUID) -> Void

    init(onComplete: @escaping (UUID) -> Void) {
        self.onComplete = onComplete
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        onComplete(currentToken)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        onComplete(currentToken)
    }
}
