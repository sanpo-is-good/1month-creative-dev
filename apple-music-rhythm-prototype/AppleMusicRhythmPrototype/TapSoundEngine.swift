import AVFoundation

final class TapSoundEngine {
    private let engine = AVAudioEngine()
    private let leftPlayer = AVAudioPlayerNode()
    private let rightPlayer = AVAudioPlayerNode()
    private let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2)!
    private var leftBuffer: AVAudioPCMBuffer!
    private var rightBuffer: AVAudioPCMBuffer!

    init() {
        configureAudioSession()
        configureEngine()
    }

    func playLeft() {
        play(buffer: leftBuffer, on: leftPlayer)
    }

    func playRight() {
        play(buffer: rightBuffer, on: rightPlayer)
    }

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            print("Audio session setup failed: \(error)")
        }
    }

    private func configureEngine() {
        engine.attach(leftPlayer)
        engine.attach(rightPlayer)
        engine.connect(leftPlayer, to: engine.mainMixerNode, format: format)
        engine.connect(rightPlayer, to: engine.mainMixerNode, format: format)

        leftPlayer.pan = -0.9
        rightPlayer.pan = 0.9

        leftBuffer = makeClickBuffer(frequency: 720)
        rightBuffer = makeClickBuffer(frequency: 1_080)

        do {
            try engine.start()
            leftPlayer.play()
            rightPlayer.play()
        } catch {
            print("Audio engine failed to start: \(error)")
        }
    }

    private func play(buffer: AVAudioPCMBuffer, on player: AVAudioPlayerNode) {
        if !engine.isRunning {
            try? engine.start()
        }
        if !player.isPlaying {
            player.play()
        }
        player.scheduleBuffer(buffer, at: nil, options: [.interrupts])
    }

    private func makeClickBuffer(frequency: Double) -> AVAudioPCMBuffer {
        let sampleRate = format.sampleRate
        let duration = 0.055
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount

        guard let channels = buffer.floatChannelData else { return buffer }

        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / sampleRate
            let attack = min(1.0, t / 0.002)
            let decay = exp(-t * 55.0)
            let transient = sin(2.0 * .pi * frequency * t) + 0.35 * sin(2.0 * .pi * frequency * 2.0 * t)
            let sample = Float(0.42 * attack * decay * transient)
            channels[0][frame] = sample
            channels[1][frame] = sample
        }

        return buffer
    }
}
