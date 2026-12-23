// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTiming
import Testing
import XestiNumbers
import XestiTools

struct TimeConverterTests {
}

// MARK: -

extension TimeConverterTests {
    @Test
    func scoreTime_beforeFirstEntry() {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)

        let tconv = TimeConverter(tempoMap: tmap)

        #expect(tconv.scoreTime(at: WallTime(0)) == ScoreTime(0))
        #expect(tconv.scoreTime(at: WallTime(1_000_000)) == scoreTime(1, 2))
    }

    @Test
    func scoreTime_constantTempo120() {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        tmap.insert(scoreTime: .zero, tempo: t120)

        let tconv = TimeConverter(tempoMap: tmap)

        #expect(tconv.scoreTime(at: WallTime(0)) == ScoreTime(0))
        #expect(tconv.scoreTime(at: WallTime(1_000_000)) == scoreTime(1, 2))
        #expect(tconv.scoreTime(at: WallTime(2_000_000)) == ScoreTime(1))
    }

    @Test
    func scoreTime_constantTempo60() {
        let tconv = TimeConverter(tempoMap: TempoMap())

        #expect(tconv.scoreTime(at: WallTime(0)) == ScoreTime(0))
        #expect(tconv.scoreTime(at: WallTime(2_000_000)) == scoreTime(1, 2))
        #expect(tconv.scoreTime(at: WallTime(4_000_000)) == ScoreTime(1))
    }

    @Test
    func scoreTime_insideRamp() {
        var rising = TempoMap()

        rising.insert(scoreTime: ScoreTime(0), tempo: Tempo(60))
        rising.insert(scoreTime: ScoreTime(1), tempo: Tempo(120))

        // From 15 to 30 whole notes per minute over one whole note, the wall time at beat b is
        // 4·atan(b) seconds, so the score time at 2 seconds is tan(1/2).
        let risingBeat = TimeConverter(tempoMap: rising).scoreTime(at: WallTime(2_000_000))

        #expect(abs(risingBeat.numberValue.doubleValue - 0.546302) < 0.00001)

        var falling = TempoMap()

        falling.insert(scoreTime: ScoreTime(0), tempo: Tempo(120))
        falling.insert(scoreTime: ScoreTime(2), tempo: Tempo(60))

        // From 30 to 15 over two whole notes, it’s 4√2·atanh(b / 2√2) seconds, so the score time
        // at 2 seconds is 2√2·tanh(1 / 2√2).
        let fallingBeat = TimeConverter(tempoMap: falling).scoreTime(at: WallTime(2_000_000))

        #expect(abs(fallingBeat.numberValue.doubleValue - 0.960316) < 0.00001)
    }

    @Test
    func dottedQuarter67_isExactOverFiveMinutes() {
        // ♩. = 67 is 201/8 whole notes per minute, stored exactly, so five minutes is exactly
        // 1005/8 whole notes.
        let tconv = TimeConverter(tempoMap: TempoMap(defaultTempo: dottedQuarter(67)))
        let fiveMinutes = WallTime(300_000_000)

        #expect(tconv.scoreTime(at: fiveMinutes) == scoreTime(1_005, 8))
        #expect(tconv.wallTime(at: scoreTime(1_005, 8)) == fiveMinutes)
        #expect(tconv.wallTime(at: tconv.scoreTime(at: fiveMinutes)) == fiveMinutes)
    }

    @Test
    func dottedQuarter67_roundTripWithEntry() {
        var tmap = TempoMap()

        tmap.insert(scoreTime: .zero, tempo: dottedQuarter(67))

        let tconv = TimeConverter(tempoMap: tmap)
        let scoreTime = tconv.scoreTime(at: WallTime(300_000_000))

        #expect(abs(scoreTime.numberValue.doubleValue - 125.625) < 0.0001)
        #expect(abs(tconv.wallTime(at: scoreTime).doubleValue - 300) < 0.00001)
    }

    @Test
    func init_snapshotsTempoMap() {
        var tmap = TempoMap()

        tmap.insert(scoreTime: 0, tempo: Tempo(60))

        let converter = TimeConverter(tempoMap: tmap)
        let before = converter.wallTime(at: 1)

        tmap.insert(scoreTime: 0, tempo: Tempo(120))

        #expect(converter.wallTime(at: 1) == before)
        #expect(TimeConverter(tempoMap: tmap).wallTime(at: 1) != before)
    }

    @Test
    func roundTrip() {
        let tconv    = TimeConverter(tempoMap: TempoMap())
        let scoreTime = scoreTime(3, 4)
        let wallTime = tconv.wallTime(at: scoreTime)

        #expect(tconv.scoreTime(at: wallTime) == scoreTime)
    }

    // Two entries at the same tempo keeps arithmetic rational, testing the
    // multi-entry code path without transcendental rounding error.
    @Test
    func roundTrip_multiEntry() {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(0), tempo: t120)
        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)

        let tconv = TimeConverter(tempoMap: tmap)
        let scoreTime = scoreTime(1, 2)
        let wallTime = tconv.wallTime(at: scoreTime)

        #expect(tconv.scoreTime(at: wallTime) == scoreTime)
    }

    @Test
    func wallTime_beforeFirstEntry() {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)

        let tconv = TimeConverter(tempoMap: tmap)

        #expect(tconv.wallTime(at: ScoreTime(0)) == WallTime(0))
        #expect(tconv.wallTime(at: scoreTime(1, 2)) == WallTime(1_000_000))
    }

    @Test
    func wallTime_constantTempo120() {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        tmap.insert(scoreTime: .zero, tempo: t120)

        let tconv = TimeConverter(tempoMap: tmap)

        #expect(tconv.wallTime(at: ScoreTime(0)) == WallTime(0))
        #expect(tconv.wallTime(at: scoreTime(1, 2)) == WallTime(1_000_000))
        #expect(tconv.wallTime(at: ScoreTime(1)) == WallTime(2_000_000))
    }

    @Test
    func wallTime_constantTempo60() {
        let tconv = TimeConverter(tempoMap: TempoMap())

        #expect(tconv.wallTime(at: ScoreTime(0)) == WallTime(0))
        #expect(tconv.wallTime(at: scoreTime(1, 2)) == WallTime(2_000_000))
        #expect(tconv.wallTime(at: ScoreTime(1)) == WallTime(4_000_000))
    }

    @Test
    func wallTime_decreasingTempo_isMonotone() {
        let t120 = Tempo(120)
        let t60  = Tempo(60)
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(0), tempo: t120)
        tmap.insert(scoreTime: ScoreTime(1), tempo: t60)

        let tconv = TimeConverter(tempoMap: tmap)

        let wt1 = tconv.wallTime(at: scoreTime(1, 4))
        let wt2 = tconv.wallTime(at: scoreTime(1, 2))
        let wt3 = tconv.wallTime(at: scoreTime(3, 4))

        #expect(wt1 < wt2)
        #expect(wt2 < wt3)
        #expect(tconv.scoreTime(at: wt1) < tconv.scoreTime(at: wt2))
        #expect(tconv.scoreTime(at: wt2) < tconv.scoreTime(at: wt3))
    }

    @Test
    func wallTime_defaultTempo_wholeNoteLastsFourSeconds() {
        let tconv = TimeConverter(tempoMap: TempoMap())

        #expect(tconv.wallTime(at: ScoreTime(1)) == WallTime(4_000_000))
        #expect(tconv.wallTime(at: scoreTime(1, 4)) == WallTime(1_000_000))
    }

    @Test
    func wallTime_insideRamp() {
        var rising = TempoMap()

        rising.insert(scoreTime: ScoreTime(0), tempo: Tempo(60))
        rising.insert(scoreTime: ScoreTime(1), tempo: Tempo(120))

        // 4·atan(1/2) seconds; see `scoreTime_insideRamp`.
        #expect(abs(TimeConverter(tempoMap: rising).wallTime(at: scoreTime(1, 2)).doubleValue - 1.854590) < 0.00001)

        var falling = TempoMap()

        falling.insert(scoreTime: ScoreTime(0), tempo: Tempo(120))
        falling.insert(scoreTime: ScoreTime(2), tempo: Tempo(60))

        // 4√2·atanh(1 / 2√2) seconds.
        #expect(abs(TimeConverter(tempoMap: falling).wallTime(at: ScoreTime(1)).doubleValue - 2.090202) < 0.00001)
    }

    @Test
    func wallTime_varyingTempo_isMonotone() {
        let t60  = Tempo(60)
        let t120 = Tempo(120)
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(0), tempo: t60)
        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)

        let tconv = TimeConverter(tempoMap: tmap)

        let wt1 = tconv.wallTime(at: scoreTime(1, 4))
        let wt2 = tconv.wallTime(at: scoreTime(1, 2))
        let wt3 = tconv.wallTime(at: scoreTime(3, 4))

        #expect(wt1 < wt2)
        #expect(wt2 < wt3)
        #expect(tconv.scoreTime(at: wt1) < tconv.scoreTime(at: wt2))
        #expect(tconv.scoreTime(at: wt2) < tconv.scoreTime(at: wt3))
    }
}
