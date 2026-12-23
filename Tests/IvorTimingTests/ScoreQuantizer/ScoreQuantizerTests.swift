// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTiming
import Testing
import XestiNumbers

struct ScoreQuantizerTests {
}

// MARK: -

extension ScoreQuantizerTests {
    @Test
    func firstGridPoint_multipleFactors() throws {
        let q = try ScoreQuantizer(factors: [16, 12])

        #expect(q.firstGridPoint(after: "0") == "1/16")
        #expect(q.firstGridPoint(after: "1/48") == "1/16")
        #expect(q.firstGridPoint(after: "1/16") == "1/12")
        #expect(q.firstGridPoint(after: "1/12") == "1/8")
        #expect(q.firstGridPoint(after: "15/16") == "1")
        #expect(q.firstGridPoint(after: "1") == "17/16")
    }

    @Test
    func firstGridPoint_singleFactor() throws {
        let q = try ScoreQuantizer(factors: [4])

        #expect(q.firstGridPoint(after: "0") == "1/4")
        #expect(q.firstGridPoint(after: "1/5") == "1/4")
        #expect(q.firstGridPoint(after: "1/4") == "1/2")
        #expect(q.firstGridPoint(after: "3/4") == "1")
    }

    @Test
    func gridUnit() throws {
        let q4 = try ScoreQuantizer(factors: [4])
        let q43 = try ScoreQuantizer(factors: [4, 3])

        #expect(q4.gridUnit == ScoreDuration(numberValue: Number(numerator: 1, denominator: 4))!) // swiftlint:disable:this force_unwrapping
        #expect(q43.gridUnit == ScoreDuration(numberValue: Number(numerator: 1, denominator: 12))!) // swiftlint:disable:this force_unwrapping
    }

    @Test
    func init_emptyFactors() {
        #expect(throws: ScoreQuantizer.Error.emptyFactors) { try ScoreQuantizer(factors: []) }
    }

    @Test
    func init_invalidFactor() {
        #expect(throws: ScoreQuantizer.Error.invalidFactor(0)) { try ScoreQuantizer(factors: [0]) }
        #expect(throws: ScoreQuantizer.Error.invalidFactor(-1)) { try ScoreQuantizer(factors: [-1]) }
        #expect(throws: ScoreQuantizer.Error.invalidFactor(0)) { try ScoreQuantizer(factors: [4, 0, 2]) }
    }

    @Test
    func init_validFactors() throws {
        _ = try ScoreQuantizer(factors: [1])
        _ = try ScoreQuantizer(factors: [2, 3, 4])
    }

    @Test
    func quantize_alreadyOnGrid() throws {
        let q = try ScoreQuantizer(factors: [4])

        #expect(q.quantize("1/4") == "1/4")
        #expect(q.quantize("3/4") == "3/4")
        #expect(q.quantize(ScoreTime(2)) == ScoreTime(2))
    }

    @Test
    func quantize_equivalentFactors() throws {
        let q4  = try ScoreQuantizer(factors: [4])
        let q8  = try ScoreQuantizer(factors: [8])
        let q48 = try ScoreQuantizer(factors: [4, 8])

        let bt = ScoreTime(3.141592)

        #expect(q48.quantize(bt) == q8.quantize(bt))
        #expect(q48.quantize(bt) != q4.quantize(bt))
    }

    @Test
    func quantize_inexact() throws {
        let q4 = try ScoreQuantizer(factors: [4])
        let q8 = try ScoreQuantizer(factors: [8])

        #expect(q4.quantize(ScoreTime(0.123456)) == ScoreTime(0))
        #expect(q4.quantize(ScoreTime(1.888888)) == ScoreTime(2))
        #expect(q4.quantize(ScoreTime(2.376543)) == ScoreTime(2.5))
        #expect(q4.quantize(ScoreTime(3.141592)) == ScoreTime(3.25))
        #expect(q8.quantize(ScoreTime(3.141592)) == ScoreTime(3.125))
    }

    @Test
    func quantize_inexact_producesRational() throws {
        let q = try ScoreQuantizer(factors: [4])

        #expect(q.quantize(ScoreTime(0.123456)).numberValue.isExact)
        #expect(q.quantize(ScoreTime(3.141592)).numberValue.isExact)
        #expect(q.quantize(ScoreTime(2.376543)).numberValue.isExact)
    }

    @Test
    func quantize_multipleFactors() throws {
        let q = try ScoreQuantizer(factors: [2, 3])

        #expect(q.quantize("1/4") == "1/3")
        #expect(q.quantize("5/8") == "2/3")
    }

    @Test
    func quantize_multipleFactors_snapsOnlyToFactorGrids() throws {
        let q = try ScoreQuantizer(factors: [16, 12])

        // Each input is on the common 1/48 grid, but only 1/16 and 1/12 are on a factor’s grid:
        #expect(q.quantize("1/48") == "0")
        #expect(q.quantize("1/24") == "1/16")
        #expect(q.quantize("1/16") == "1/16")
        #expect(q.quantize("1/12") == "1/12")
    }

    @Test
    func quantize_multipleFactors_tie() throws {
        let q23 = try ScoreQuantizer(factors: [2, 3])
        let q32 = try ScoreQuantizer(factors: [3, 2])

        #expect(q23.quantize("5/12") == "1/2")
        #expect(q32.quantize("5/12") == "1/2")
    }

    @Test
    func quantize_subdivision() throws {
        let q = try ScoreQuantizer(factors: [2])

        #expect(q.quantize("3/8") == "1/2")
        #expect(q.quantize("5/8") == "1/2")
        #expect(q.quantize("11/8") == "3/2")
    }
}
