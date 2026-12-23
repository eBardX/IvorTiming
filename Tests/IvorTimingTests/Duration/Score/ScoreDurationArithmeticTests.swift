// © 2025–2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTiming
import Testing
import XestiNumbers

struct ScoreDurationArithmeticTests {
}

// MARK: -

extension ScoreDurationArithmeticTests {
    @Test
    func addingInPlace() {
        var dur = ScoreDuration(1)

        dur += ScoreDuration(2)

        #expect(dur == ScoreDuration(3))
    }

    @Test
    func operators() {
        #expect(ScoreDuration(1) + ScoreDuration(2) == ScoreDuration(3))
        #expect(ScoreDuration(3) - ScoreDuration(1) == ScoreDuration(2))
        #expect(ScoreDuration(2) * Number(3) == ScoreDuration(6))
    }

    @Test
    func scaling_negativeFactor_traps() async {
        await #expect(processExitsWith: .failure) {
            _ = ScoreDuration(2) * Number(-1)
        }
    }

    @Test
    func scalingInPlace() {
        var dur = ScoreDuration(2)

        dur *= Number(3)

        #expect(dur == ScoreDuration(6))
    }

    @Test
    func subtracting_pastZero_traps() async {
        await #expect(processExitsWith: .failure) {
            _ = ScoreDuration(1) - ScoreDuration(2)
        }
    }

    @Test
    func subtractingInPlace() {
        var dur = ScoreDuration(3)

        dur -= ScoreDuration(1)

        #expect(dur == ScoreDuration(2))
    }
}
