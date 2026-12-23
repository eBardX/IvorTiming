// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTiming
import Testing

struct ScoreDurationCommonTests {
}

// MARK: -

extension ScoreDurationCommonTests {
    @Test
    func dottedEighth() {
        #expect(ScoreDuration.dottedEighth == dur(3, 16))
        #expect(ScoreDuration.dottedEighth == ScoreDuration.eighth * frac(3, 2))
    }

    @Test
    func dottedHalf() {
        #expect(ScoreDuration.dottedHalf == dur(3, 4))
        #expect(ScoreDuration.dottedHalf == ScoreDuration.half * frac(3, 2))
    }

    @Test
    func dottedQuarter() {
        #expect(ScoreDuration.dottedQuarter == dur(3, 8))
        #expect(ScoreDuration.dottedQuarter == ScoreDuration.quarter * frac(3, 2))
    }

    @Test
    func eighth() {
        #expect(ScoreDuration.eighth == dur(1, 8))
    }

    @Test
    func half() {
        #expect(ScoreDuration.half == dur(1, 2))
    }

    @Test
    func quarter() {
        #expect(ScoreDuration.quarter == dur(1, 4))
    }

    @Test
    func sixteenth() {
        #expect(ScoreDuration.sixteenth == dur(1, 16))
    }

    @Test
    func whole() {
        #expect(ScoreDuration.whole == dur(1))
    }
}
