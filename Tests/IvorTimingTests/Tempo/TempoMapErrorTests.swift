// © 2025–2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTiming
import Testing
import XestiNumbers
import XestiTools

struct TempoMapErrorTests {
}

// MARK: -

extension TempoMapErrorTests {
    @Test
    func category() {
        #expect(TempoMap.Error.invalidAugmentationFactor(2).category == Category("IvorTiming"))
    }

    @Test
    func equality() {
        #expect(TempoMap.Error.invalidAnchor == .invalidAnchor)
        #expect(TempoMap.Error.augmentFailure(ScoreTime(1)) == .augmentFailure(ScoreTime(1)))
        #expect(TempoMap.Error.invalidAugmentationFactor(2) == .invalidAugmentationFactor(2))
    }

    @Test
    func inequality() {
        #expect(TempoMap.Error.invalidAnchor != .augmentFailure(ScoreTime(1)))
        #expect(TempoMap.Error.augmentFailure(ScoreTime(1)) != .augmentFailure(ScoreTime(2)))
        #expect(TempoMap.Error.invalidAugmentationFactor(1) != .invalidAugmentationFactor(2))
    }

    @Test
    func message_augmentFailure() {
        let msg = TempoMap.Error.augmentFailure(ScoreTime(0)).message

        #expect(msg.contains("augment"))
    }

    @Test
    func message_diminishFailure() {
        let msg = TempoMap.Error.diminishFailure(ScoreTime(0)).message

        #expect(msg.contains("diminish"))
    }

    @Test
    func message_invalidAnchor() {
        let msg = TempoMap.Error.invalidAnchor.message

        #expect(msg.contains("anchor"))
    }

    @Test
    func message_invalidAugmentationFactor() {
        let msg = TempoMap.Error.invalidAugmentationFactor(Number(0)).message

        #expect(msg.contains("augmentation"))
    }

    @Test
    func message_invalidDiminutionFactor() {
        let msg = TempoMap.Error.invalidDiminutionFactor(Number(0)).message

        #expect(msg.contains("diminution"))
    }

    @Test
    func message_moveFailure() {
        let msg = TempoMap.Error.moveFailure(ScoreTime(0)).message

        #expect(msg.contains("move"))
    }

    @Test
    func message_reverseFailure() {
        let msg = TempoMap.Error.reverseFailure(ScoreTime(0)).message

        #expect(msg.contains("reverse"))
    }
}
