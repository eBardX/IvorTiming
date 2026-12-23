// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing
import XestiNumbers

struct ScoreTimeTests {
}

// MARK: -

extension ScoreTimeTests {
    @Test
    func codable() throws {
        let original = ScoreTime(3)
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(ScoreTime.self, from: data)

        #expect(decoded == original)
    }

    @Test
    func comparable() {
        #expect(ScoreTime(1) < ScoreTime(2))
        #expect(ScoreTime(1) == ScoreTime(1)) // swiftlint:disable:this identical_operands
    }

    @Test
    func duration_to_backward() {
        let result = ScoreTime(3).duration(to: ScoreTime(1))

        #expect(result?.duration == ScoreDuration(2))
        #expect(result?.direction == .backward)
    }

    @Test
    func duration_to_forward() {
        let result = ScoreTime(1).duration(to: ScoreTime(3))

        #expect(result?.duration == ScoreDuration(2))
        #expect(result?.direction == .forward)
    }

    @Test
    func duration_to_same() {
        let result = ScoreTime(2).duration(to: ScoreTime(2))

        #expect(result?.duration == .zero)
        #expect(result?.direction == .same)
    }

    @Test
    func fraction() {
        let start = ScoreTime(0)
        let end = ScoreTime(4)

        #expect(ScoreTime(0).fraction(from: start, through: end) == 0.0)
        #expect(ScoreTime(2).fraction(from: start, through: end) == 0.5)
        #expect(ScoreTime(4).fraction(from: start, through: end) == 1.0)
    }

    @Test
    func hashable() {
        let set: Set<ScoreTime> = [ScoreTime(1), ScoreTime(1), ScoreTime(2)]

        #expect(set.count == 2)
    }

    @Test
    func init_invalid() {
        #expect(ScoreTime(numberValue: -1) == nil)
    }

    @Test
    func init_valid() {
        #expect(ScoreTime(numberValue: 0) != nil)
        #expect(ScoreTime(numberValue: 1) != nil)
    }

    @Test
    func isValid() {
        #expect(ScoreTime.isValid(Number(0)))
        #expect(ScoreTime.isValid(Number(1)))
        #expect(!ScoreTime.isValid(Number(-1)))
    }

    @Test
    func isValid_notRational() {
        #expect(!ScoreTime.isValid(.nan))
        #expect(!ScoreTime.isValid(.positiveInfinity))
    }

    @Test
    func moved_backward() {
        #expect(ScoreTime(3).moved(by: DirectedDuration(duration: ScoreDuration(2), direction: .backward)) == ScoreTime(1))
        #expect(ScoreTime(0).moved(by: DirectedDuration(duration: ScoreDuration(1), direction: .backward)) == nil)
    }

    @Test
    func moved_forward() {
        #expect(ScoreTime(1).moved(by: DirectedDuration(duration: ScoreDuration(2), direction: .forward)) == ScoreTime(3))
    }

    @Test
    func moved_same() {
        #expect(ScoreTime(1).moved(by: DirectedDuration(duration: ScoreDuration.zero, direction: .same)) == ScoreTime(1))
    }

    @Test
    func plain() {
        #expect(ScoreTime(4).plain == "4")
        #expect(ScoreTime(Number(3) / Number(4)).plain == "0 3/4")
    }

    @Test
    func plain_negative_returnsNil() {
        #expect(ScoreTime(plain: "-1") == nil)
    }

    @Test
    func plain_roundTrip() {
        #expect(ScoreTime(plain: "4") == ScoreTime(4))
        #expect(ScoreTime(plain: "3/4") == ScoreTime(Number(3) / Number(4)))
        #expect(ScoreTime(plain: "0 3/4") == ScoreTime(Number(3) / Number(4)))
        #expect(ScoreTime(plain: "not a number") == nil)
    }

    @Test
    func zero() throws {
        let z = try #require(ScoreTime(numberValue: 0))

        #expect(z == .zero)
    }
}
