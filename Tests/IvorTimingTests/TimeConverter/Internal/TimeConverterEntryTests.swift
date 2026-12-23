// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTiming
import Testing
import XestiNumbers

struct TimeConverterEntryTests {
}

// MARK: -

extension TimeConverterEntryTests {
    @Test
    func init_validValues() {
        let t120 = Tempo(120)
        let entry = TimeConverter.Entry(scoreTime: ScoreTime(1), tempo: t120)

        #expect(entry.scoreTime == ScoreTime(1))
        #expect(entry.tempo == t120)
        #expect(entry.scoreDuration == .zero)
        #expect(entry.tempoChange == 0)
        #expect(entry.wallDuration == .zero)
        #expect(entry.wallTime == .zero)
    }
}
