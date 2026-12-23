// © 2025–2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTiming
import Testing
import XestiNumbers

struct ScoreTimeArithmeticTests {
}

// MARK: -

extension ScoreTimeArithmeticTests {
    @Test
    func advancingInPlace() {
        var time = ScoreTime(1)

        time += ScoreDuration(2)

        #expect(time == ScoreTime(3))
    }

    @Test
    func difference_laterTime_traps() async {
        await #expect(processExitsWith: .failure) {
            _ = ScoreTime(1) - ScoreTime(2)
        }
    }

    @Test
    func operators() {
        #expect(ScoreTime(1) + ScoreDuration(2) == ScoreTime(3))
        #expect(ScoreTime(3) - ScoreDuration(2) == ScoreTime(1))
        #expect(ScoreTime(3) - ScoreTime(1) == ScoreDuration(2))
    }

    @Test
    func retreating_pastZero_traps() async {
        await #expect(processExitsWith: .failure) {
            _ = ScoreTime(1) - ScoreDuration(2)
        }
    }

    @Test
    func retreatingInPlace() {
        var time = ScoreTime(3)

        time -= ScoreDuration(2)

        #expect(time == ScoreTime(1))
    }

    @Test
    func scaling() {
        #expect(ScoreTime(2) * Number(3) == ScoreTime(6))
    }

    @Test
    func scaling_negativeFactor_traps() async {
        await #expect(processExitsWith: .failure) {
            _ = ScoreTime(2) * Number(-1)
        }
    }

    @Test
    func scalingInPlace() {
        var time = ScoreTime(2)

        time *= Number(3)

        #expect(time == ScoreTime(6))
    }
}
