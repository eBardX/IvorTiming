// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing
import XestiNumbers

struct DirectedDurationTests {
}

// MARK: -

extension DirectedDurationTests {
    @Test
    func codable() throws {
        let original = DirectedDuration(duration: ScoreDuration(2), direction: .forward)
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(DirectedDuration<ScoreDuration>.self, from: data)

        #expect(decoded == original)
    }

    @Test
    func codable_inconsistentDirectionThrows() throws {
        let moving = try encodedJSON(DirectedDuration(duration: ScoreDuration(2), direction: .forward))
        let still = try encodedJSON(DirectedDuration(duration: ScoreDuration.zero, direction: .same))

        // Swap the durations, so that each direction is paired with the wrong one.
        let movingByZero = moving.replacingOccurrences(of: "2", with: "0")
        let stillByTwo = still.replacingOccurrences(of: "0", with: "2")

        #expect(movingByZero != moving)
        #expect(stillByTwo != still)

        for json in [movingByZero, stillByTwo] {
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode(DirectedDuration<ScoreDuration>.self, from: Data(json.utf8))
            }
        }
    }

    @Test
    func equality() {
        let d1 = DirectedDuration(duration: ScoreDuration(2), direction: .forward)
        let d2 = DirectedDuration(duration: ScoreDuration(2), direction: .forward)

        #expect(d1 == d2)
    }

    @Test
    func inequality() {
        let d1 = DirectedDuration(duration: ScoreDuration(1), direction: .forward)
        let d2 = DirectedDuration(duration: ScoreDuration(2), direction: .forward)
        let d3 = DirectedDuration(duration: ScoreDuration(1), direction: .backward)

        #expect(d1 != d2)
        #expect(d1 != d3)
    }

    @Test
    func init_backward() {
        let d = DirectedDuration(duration: ScoreDuration(3), direction: .backward)

        #expect(d.direction == .backward)
        #expect(d.duration == ScoreDuration(3))
    }

    @Test
    func init_forward() {
        let d = DirectedDuration(duration: ScoreDuration(1), direction: .forward)

        #expect(d.direction == .forward)
        #expect(d.duration == ScoreDuration(1))
    }

    @Test
    func init_inconsistentDirection_traps() async {
        await #expect(processExitsWith: .failure) {
            _ = DirectedDuration(duration: ScoreDuration(1), direction: .same)
        }

        await #expect(processExitsWith: .failure) {
            _ = DirectedDuration(duration: ScoreDuration.zero, direction: .forward)
        }
    }

    @Test
    func init_zero() {
        let d = DirectedDuration(duration: ScoreDuration.zero, direction: .same)

        #expect(d.direction == .same)
        #expect(d.duration == .zero)
    }
}
