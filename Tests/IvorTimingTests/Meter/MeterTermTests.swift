// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTiming
import Testing
import XestiNumbers

struct MeterTermTests {
}

// MARK: -

extension MeterTermTests {
    @Test
    func hashable() throws {
        // 3/4 and 6/8 have the same length, and 3+2/8 and 5/8 too, but they’re different terms.
        let terms = try [#require(Meter.Term(numerators: [3], denominator: 4)),
                         #require(Meter.Term(numerators: [3], denominator: 4)),
                         #require(Meter.Term(numerators: [6], denominator: 8)),
                         #require(Meter.Term(numerators: [3, 2], denominator: 8)),
                         #require(Meter.Term(numerators: [5], denominator: 8))]

        #expect(Set(terms).count == 4)
    }

    @Test
    func init_invalidParts() {
        #expect(Meter.Term(numerators: [], denominator: 4) == nil)
        #expect(Meter.Term(numerators: [0], denominator: 4) == nil)
        #expect(Meter.Term(numerators: [3, 0], denominator: 4) == nil)
        #expect(Meter.Term(numerators: [3], denominator: 0) == nil)
    }

    @Test
    func init_validParts() throws {
        let term = try #require(Meter.Term(numerators: [3, 2], denominator: 8))

        #expect(term.numerators == [3, 2])
        #expect(term.denominator == 8)
    }

    @Test(arguments: [([3], 4, dur(3, 4)),
                      ([2, 2, 3], 8, dur(7, 8)),
                      ([4], 3, dur(4, 3))] as [([UInt], UInt, ScoreDuration)])
    func length(_ numerators: [UInt], _ denominator: UInt, _ expected: ScoreDuration) throws {
        let term = try #require(Meter.Term(numerators: numerators, denominator: denominator))

        #expect(term.length == expected)
    }

    @Test
    func plain() throws {
        let simple = try #require(Meter.Term(numerators: [3], denominator: 4))
        let grouped = try #require(Meter.Term(numerators: [2, 2, 3], denominator: 8))

        #expect(simple.plain == "3/4")
        #expect(grouped.plain == "2+2+3/8")
    }

    @Test(arguments: [([3, 2], 8, [dur(3, 8), dur(1, 4)]),
                      ([3], 8, [dur(3, 8)]),
                      ([3], 7, [dur(1, 7), dur(1, 7), dur(1, 7)]),
                      ([6], 4, [dur(3, 4), dur(3, 4)]),
                      ([1], 4, [dur(1, 4)]),
                      ([2], 3, [dur(1, 3), dur(1, 3)])] as [([UInt], UInt, [ScoreDuration])])
    func pulse(_ numerators: [UInt], _ denominator: UInt, _ expected: [ScoreDuration]) throws {
        let term = try #require(Meter.Term(numerators: numerators, denominator: denominator))

        #expect(term.pulse == expected)
    }

    @Test
    func scaled_denominatorDivides() throws {
        let term = try #require(Meter.Term(numerators: [3, 2], denominator: 8))

        #expect(term.scaled(by: 4, over: 3) == Meter.Term(numerators: [3, 2], denominator: 6))
    }

    @Test
    func scaled_denominatorDoesNotDivide() throws {
        let term = try #require(Meter.Term(numerators: [2, 2, 3], denominator: 8))

        #expect(term.scaled(by: 3, over: 2) == Meter.Term(numerators: [6, 6, 9], denominator: 16))
    }
}
