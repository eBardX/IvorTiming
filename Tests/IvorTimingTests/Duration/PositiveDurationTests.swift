// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing
import XestiNumbers

struct PositiveDurationTests {
}

// MARK: -

extension PositiveDurationTests {
    @Test
    func codable_encodesTheDuration() throws {
        #expect(try encodedJSON(positiveDur(1, 8)) == encodedJSON(dur(1, 8)))
        #expect(try codingRoundTrip(positiveDur(1, 8)) == positiveDur(1, 8))
        #expect(try codingRoundTrip(positiveSeconds(3, 2)) == positiveSeconds(3, 2))
    }

    @Test
    func codable_rejectsZero() throws {
        let data = try JSONEncoder().encode(ScoreDuration.zero)

        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(PositiveDuration<ScoreDuration>.self, from: data)
        }
    }

    @Test
    func hashable() {
        #expect(Set([positiveDur(1, 4), positiveDur(1, 4), positiveDur(1, 8)]).count == 2)
    }

    @Test
    func init_rejectsZero() {
        #expect(PositiveDuration(ScoreDuration.zero) == nil)
        #expect(PositiveDuration(dur(1, 4))?.duration == dur(1, 4))
        #expect(PositiveDuration.isValid(dur(1, 4)))
        #expect(!PositiveDuration.isValid(ScoreDuration.zero))
    }

    @Test
    func scaled() {
        #expect(positiveDur(1, 8).scaled(by: 2) == positiveDur(1, 4))
        #expect(positiveDur(1, 8).scaled(by: frac(1, 2)) == positiveDur(1, 16))
        #expect(positiveDur(1, 8).scaled(by: 0) == nil)
    }

    @Test
    func scaled_negativeFactor_returnsNil() {
        #expect(positiveDur(1, 8).scaled(by: -2) == nil)
    }
}
