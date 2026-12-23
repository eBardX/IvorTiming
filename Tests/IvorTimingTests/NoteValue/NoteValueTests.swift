// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTiming
import Testing
import XestiNumbers

struct NoteValueTests {
}

// MARK: -

extension NoteValueTests {
    @Test(arguments: [frac(1, 17),       // odd factor above 15
                      frac(85, 128),     // 4 tied values
                      frac(1, 256),      // shorter than a 128th
                      frac(15, 1)])      // more than 3 tied values
    func decompose_fallback_isNil(duration: Number) {
        #expect(NoteValue.decompose(ScoreDuration(duration)) == nil)
    }

    @Test
    func decompose_inexactOrZero_isNil() {
        #expect(NoteValue.decompose(ScoreDuration(0.25)) == nil)
        #expect(NoteValue.decompose(.zero) == nil)
    }

    @Test(arguments: [(frac(1, 4), [NoteValue(exponent: -2)]),
                      (frac(3, 16), [NoteValue(exponent: -3, dots: 1)]),
                      (frac(7, 16), [NoteValue(exponent: -2, dots: 2)]),
                      (frac(7, 2), [NoteValue(exponent: 1, dots: 2)]),
                      (frac(1, 128), [NoteValue(exponent: -7)]),
                      (frac(5, 16), [NoteValue(exponent: -2), NoteValue(exponent: -4)]),
                      (frac(21, 128), [NoteValue(exponent: -3), NoteValue(exponent: -5), NoteValue(exponent: -7)]),
                      (frac(1, 12), [NoteValue(exponent: -3, tuplet: 3)]),
                      (frac(5, 12), [NoteValue(exponent: -1, tuplet: 3), NoteValue(exponent: -3, tuplet: 3)]),
                      (frac(1, 20), [NoteValue(exponent: -4, tuplet: 5)]),
                      (frac(1, 15), [NoteValue(exponent: -3, tuplet: 15)])])
    func decompose_testVectors(duration: Number,
                               expected: [NoteValue?]) throws {
        let values = try #require(NoteValue.decompose(ScoreDuration(duration)))

        #expect(values == expected)
        #expect(values.reduce(Number(0)) { $0 + $1.duration } == duration)
    }

    @Test
    func duration_appliesDotsAndTuplet() throws {
        let value = try #require(NoteValue(exponent: -2,
                                           dots: 1,
                                           tuplet: 3))

        #expect(value.duration == frac(1, 4))
        #expect(value.undottedDuration == frac(1, 6))
    }

    @Test
    func hashable() {
        let set: Set<NoteValue?> = [NoteValue(exponent: -2), NoteValue(exponent: -2), NoteValue(exponent: -2, dots: 1)]

        #expect(set.count == 2)
    }

    @Test
    func init_rejectsOutOfRangeArguments() {
        #expect(NoteValue(exponent: 2) == nil)
        #expect(NoteValue(exponent: -8) == nil)
        #expect(NoteValue(exponent: -2, dots: 3) == nil)
        #expect(NoteValue(exponent: -2, dots: -1) == nil)
        #expect(NoteValue(exponent: -2, tuplet: 2) == nil)
        #expect(NoteValue(exponent: -2, tuplet: 16) == nil)
    }

    @Test
    func tupletDenominator_isLargestPowerOfTwoBelow() {
        #expect([3, 5, 6, 7, 9, 15].map(NoteValue.tupletDenominator) == [2, 4, 4, 4, 8, 8])

        // A power of two isn’t below itself.
        #expect([2, 4, 8].map(NoteValue.tupletDenominator) == [1, 2, 4])

        // Nothing is below 1, so the result falls back to 1.
        #expect(NoteValue.tupletDenominator(1) == 1)
    }
}
