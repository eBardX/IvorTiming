// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTiming
import Testing
import XestiTools

struct ScoreQuantizerErrorTests {
}

// MARK: -

extension ScoreQuantizerErrorTests {
    @Test
    func category() {
        #expect(ScoreQuantizer.Error.invalidFactor(0).category == Category("IvorTiming"))
    }

    @Test
    func equality() {
        #expect(ScoreQuantizer.Error.emptyFactors == .emptyFactors)
        #expect(ScoreQuantizer.Error.invalidFactor(1) == .invalidFactor(1))
    }

    @Test
    func inequality() {
        #expect(ScoreQuantizer.Error.emptyFactors != .invalidFactor(1))
        #expect(ScoreQuantizer.Error.invalidFactor(1) != .invalidFactor(2))
    }

    @Test
    func message_emptyFactors() {
        #expect(ScoreQuantizer.Error.emptyFactors.message == "The subdivision factors must not be empty")
    }

    @Test
    func message_invalidFactor() {
        #expect(ScoreQuantizer.Error.invalidFactor(-3).message == "Invalid subdivision factor: -3")
    }
}
