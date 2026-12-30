// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing
import XestiNumbers

struct MeterTests {
}

// MARK: -

extension MeterTests {
    @Test
    func codable_rejectsInvalidPlainString() {
        let data = Data(#"["3/0"]"#.utf8)

        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode([Meter].self, from: data)
        }
    }

    @Test
    func codable_roundTripsAsPlainString() throws {
        let meters = [meter("2+2+3/8"), meter("6/8"), meter("3/4+3/8"), Meter.free]
        let data = try JSONEncoder().encode(meters)

        #expect(String(data: data, encoding: .utf8) == #"["2+2+3\/8","6\/8","3\/4+3\/8","free"]"#)
        #expect(try JSONDecoder().decode([Meter].self, from: data) == meters)
    }

    @Test
    func evenPulse() {
        #expect(meter("6/8").evenPulse == dur(3, 8))
        #expect(meter("2+2/8").evenPulse == dur(1, 4))
        #expect(meter("3/4+2/4").evenPulse == dur(1, 4))
        #expect(meter("3+2/8").evenPulse == nil)
        #expect(meter("3/4+3/8").evenPulse == nil)
        #expect(Meter.free.evenPulse == nil)
    }

    @Test
    func free_properties() {
        #expect(Meter.free.isFree)
        #expect(Meter.free.terms.isEmpty)
        #expect(Meter.free.pulse.isEmpty)
        #expect(!meter("3/4").isFree)
        #expect(meter("3/4").terms.map(\.numerators) == [[3]])
        #expect(meter("3/4").terms.map(\.denominator) == [4])
    }

    @Test
    func hashable() {
        // 3/4 and 6/8 have the same bar length, but they’re different meters.
        let set: Set<Meter> = [meter("3/4"), meter("3/4"), meter("6/8"), .free]

        #expect(set.count == 3)
    }

    @Test
    func init_rejectsInvalidParts() {
        #expect(Meter(numerators: [], denominator: 4) == nil)
        #expect(Meter(numerators: [3, 0], denominator: 4) == nil)
        #expect(Meter(numerators: [3], denominator: 0) == nil)
        #expect(Meter(numerators: [2, 2, 3], denominator: 8) == meter("2+2+3/8"))
    }

    @Test
    func init_terms() throws {
        let first = try #require(Meter.Term(numerators: [3, 2], denominator: 8))
        let second = try #require(Meter.Term(numerators: [1], denominator: 4))

        #expect(Meter(terms: [first, second]) == meter("3+2/8+1/4"))
        #expect(meter("3+2/8+1/4").terms == [first, second])
        #expect(Meter(terms: []) == nil)
    }

    @Test(arguments: [("3/4+3/8", "6+3/8"),
                      ("3+2/8+1/4", "3+2+2/8"),
                      ("1/4+1/6", "3+2/12"),
                      ("3/4+2/4", "3+2/4"),
                      ("6/8", "6/8"),
                      ("free", "free")])
    func merged(_ plain: String, _ expected: String) {
        #expect(meter(plain).merged == meter(expected))
        #expect(meter(plain).merged?.barLength == meter(plain).barLength)
    }

    @Test
    func merged_tooLarge() {
        #expect(meter("1/18446744073709551615+1/2").merged == nil)
        #expect(meter("18446744073709551615/2+1/4").merged == nil)
    }

    @Test
    func plain_acceptsSpaces() {
        #expect(Meter(plain: " 2 + 2 + 3 / 8 ")?.plain == "2+2+3/8")
        #expect(Meter(plain: "3 /4")?.plain == "3/4")
        #expect(Meter(plain: "3/4 + 3 / 8")?.plain == "3/4+3/8")
    }

    @Test(arguments: ["0/4",
                      "3/0",
                      "+/8",
                      "3/",
                      "/4",
                      "",
                      "3+/8",
                      "3/4/4",
                      "a/4",
                      "-3/4",
                      "3.0/4",
                      "Free",
                      "3 4/4",
                      "99999999999999999999/4",
                      "3/4+",
                      "3/4+3",
                      "+3/4",
                      "3/4+0/8",
                      "3/4+3/0",
                      "3/4+free",
                      "3/4+3/8/8"])
    func plain_rejects(_ plain: String) {
        #expect(Meter(plain: plain) == nil)
    }

    @Test(arguments: ["3/4", "2+2+3/8", "free", "4/3", "7/12", "12/8", "3/4+3/8", "3+2/8+1/4", "3/4+2/4"])
    func plain_roundTrips(_ plain: String) throws {
        let meter = try #require(Meter(plain: plain))

        #expect(meter.plain == plain)
        #expect(meter.description == plain)
    }

    @Test
    func pulse_sameDenominatorInTwoTerms() {
        // Five beats, where 3+2/4 has two.
        #expect(meter("3/4+2/4") != meter("3+2/4"))
        #expect(meter("3/4+2/4").pulse == Array(repeating: dur(1, 4), count: 5))
        #expect(meter("3+2/4").pulse == [dur(3, 4), dur(1, 2)])
    }

    @Test(arguments: Fixtures.pulseCases)
    func pulseRule(_ testCase: PulseCase) throws {
        let meter = try #require(Meter(plain: testCase.plain))

        #expect(meter.pulse.map(\.numberValue) == testCase.pulse)
        #expect(meter.barLength?.numberValue == testCase.barLength)
    }

    @Test
    func scaled_changesPulse() {
        // 3/4 ÷ 2 is 3/8, felt in one.
        #expect(meter("3/4").scaled(by: frac(1, 2)).pulse == [dur(3, 8)])
    }

    @Test
    func scaled_eachTermInItsOwnForm() {
        #expect(meter("1/2+1/6").scaled(by: 3).plain == "3/2+1/2")
    }

    @Test
    func scaled_freeStaysFree() {
        #expect(Meter.free.scaled(by: 2) == .free)
    }

    @Test
    func scaled_invalidFactor_traps() async {
        await #expect(processExitsWith: .failure) {
            _ = meter("3/4").scaled(by: 0)
        }

        await #expect(processExitsWith: .failure) {
            _ = meter("3/4").scaled(by: -2)
        }

        await #expect(processExitsWith: .failure) {
            _ = Meter.free.scaled(by: 0)
        }
    }

    @Test
    func scaled_tooLarge_traps() async {
        await #expect(processExitsWith: .failure) {
            _ = meter("3/18446744073709551615").scaled(by: frac(1, 2))
        }

        await #expect(processExitsWith: .failure) {
            _ = meter("18446744073709551615/4").scaled(by: 3)
        }
    }

    @Test(arguments: Fixtures.scalingCases)
    func scalingRule(_ testCase: ScalingCase) {
        let scaled = meter(testCase.plain).scaled(by: testCase.factor)

        #expect(scaled.plain == testCase.expected)
        #expect(scaled.barLength?.numberValue == meter(testCase.plain).barLength.map { $0.numberValue * testCase.factor })
    }
}
