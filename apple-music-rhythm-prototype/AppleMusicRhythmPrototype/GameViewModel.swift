import Foundation

@MainActor
final class GameViewModel: ObservableObject {
    enum Side: String {
        case left = "LEFT"
        case right = "RIGHT"
    }

    enum Judgement: String {
        case perfect = "PERFECT"
        case good = "GOOD"
        case miss = "MISS"
        case free = "FREE"
    }

    @Published var bpm: Double = 120
    @Published var latencyOffsetMilliseconds: Double = 0
    @Published private(set) var combo = 0
    @Published private(set) var leftCount = 0
    @Published private(set) var rightCount = 0
    @Published private(set) var judgement: Judgement = .free
    @Published private(set) var timingErrorMilliseconds: Double = 0
    @Published private(set) var lastSide: Side?

    private let soundEngine = TapSoundEngine()

    func tap(_ side: Side, playbackTime: TimeInterval, hasSong: Bool) {
        lastSide = side

        switch side {
        case .left:
            leftCount += 1
            soundEngine.playLeft()
        case .right:
            rightCount += 1
            soundEngine.playRight()
        }

        guard hasSong, playbackTime.isFinite, playbackTime >= 0 else {
            judgement = .free
            timingErrorMilliseconds = 0
            return
        }

        let adjustedTime = playbackTime - latencyOffsetMilliseconds / 1_000
        let beatDuration = 60.0 / max(bpm, 1)
        let nearestBeat = (adjustedTime / beatDuration).rounded() * beatDuration
        let error = adjustedTime - nearestBeat
        let absoluteError = abs(error)

        timingErrorMilliseconds = error * 1_000

        if absoluteError <= 0.08 {
            judgement = .perfect
            combo += 1
        } else if absoluteError <= 0.16 {
            judgement = .good
            combo += 1
        } else {
            judgement = .miss
            combo = 0
        }
    }

    func resetScore() {
        combo = 0
        leftCount = 0
        rightCount = 0
        judgement = .free
        timingErrorMilliseconds = 0
        lastSide = nil
    }
}
