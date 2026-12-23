// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing

struct TimeBasisTests {
}

// MARK: -

extension TimeBasisTests {
    @Test
    func codable() throws {
        let scoreData = try JSONEncoder().encode(TimeBasis.score)
        let wallData = try JSONEncoder().encode(TimeBasis.wall)

        #expect(try JSONDecoder().decode(TimeBasis.self, from: scoreData) == .score)
        #expect(try JSONDecoder().decode(TimeBasis.self, from: wallData) == .wall)
    }

    @Test
    func codable_invalidValueThrows() {
        let data = Data("\"bar\"".utf8)

        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(TimeBasis.self,
                                     from: data)
        }
    }

    @Test
    func comparable() {
        #expect(TimeBasis.score < TimeBasis.wall)
        #expect(!(TimeBasis.wall < TimeBasis.score))
    }

    @Test
    func description() {
        #expect(TimeBasis.score.description == "score")
        #expect(TimeBasis.wall.description == "wall")
    }

    @Test
    func equality() {
        #expect(TimeBasis.score == .score)
        #expect(TimeBasis.wall == .wall)
        #expect(TimeBasis.score != .wall)
    }

    @Test
    func hashable() {
        let set: Set<TimeBasis> = [.score, .score, .wall]

        #expect(set.count == 2)
    }

    @Test
    func init_invalid() {
        #expect(throws: ParseError.self) { try TimeBasis(stringValue: "invalid") }
        #expect(throws: ParseError.self) { try TimeBasis(stringValue: "") }
    }

    @Test
    func init_valid() throws {
        #expect(try TimeBasis(stringValue: "score") == .score)
        #expect(try TimeBasis(stringValue: "wall") == .wall)
    }
}
