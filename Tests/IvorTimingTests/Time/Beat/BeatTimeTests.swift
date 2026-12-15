// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing
import XestiNumbers

struct BeatTimeTests {
}

// MARK: -

extension BeatTimeTests {
    @Test
    func codable() throws {
        let original = BeatTime(3)
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(BeatTime.self, from: data)

        #expect(decoded == original)
    }

    @Test
    func comparable() {
        #expect(BeatTime(1) < BeatTime(2))
        #expect(BeatTime(1) == BeatTime(1)) // swiftlint:disable:this identical_operands
    }

    @Test
    func duration_to_backward() {
        let result = BeatTime(3).duration(to: BeatTime(1))

        #expect(result?.duration == BeatDuration(2))
        #expect(result?.direction == .backward)
    }

    @Test
    func duration_to_forward() {
        let result = BeatTime(1).duration(to: BeatTime(3))

        #expect(result?.duration == BeatDuration(2))
        #expect(result?.direction == .forward)
    }

    @Test
    func duration_to_same() {
        let result = BeatTime(2).duration(to: BeatTime(2))

        #expect(result?.duration == .zero)
        #expect(result?.direction == .same)
    }

    @Test
    func fraction() {
        let start = BeatTime(0)
        let end = BeatTime(4)

        #expect(BeatTime(0).fraction(from: start, through: end) == 0.0)
        #expect(BeatTime(2).fraction(from: start, through: end) == 0.5)
        #expect(BeatTime(4).fraction(from: start, through: end) == 1.0)
    }

    @Test
    func hashable() {
        let set: Set<BeatTime> = [BeatTime(1), BeatTime(1), BeatTime(2)]

        #expect(set.count == 2)
    }

    @Test
    func init_invalid() {
        #expect(BeatTime(numberValue: -1) == nil)
    }

    @Test
    func init_valid() {
        #expect(BeatTime(numberValue: 0) != nil)
        #expect(BeatTime(numberValue: 1) != nil)
    }

    @Test
    func isValid() {
        #expect(BeatTime.isValid(Number(0)))
        #expect(BeatTime.isValid(Number(1)))
        #expect(!BeatTime.isValid(Number(-1)))
    }

    @Test
    func isValid_notRational() {
        #expect(!BeatTime.isValid(.nan))
        #expect(!BeatTime.isValid(.positiveInfinity))
    }

    @Test
    func moved_backward() {
        #expect(BeatTime(3).moved(by: DirectedDuration(duration: BeatDuration(2), direction: .backward)) == BeatTime(1))
        #expect(BeatTime(0).moved(by: DirectedDuration(duration: BeatDuration(1), direction: .backward)) == nil)
    }

    @Test
    func moved_forward() {
        #expect(BeatTime(1).moved(by: DirectedDuration(duration: BeatDuration(2), direction: .forward)) == BeatTime(3))
    }

    @Test
    func moved_same() {
        #expect(BeatTime(1).moved(by: DirectedDuration(duration: BeatDuration.zero, direction: .same)) == BeatTime(1))
    }

    @Test
    func plain() {
        #expect(BeatTime(4).plain == "4")
        #expect(BeatTime(Number(3) / Number(4)).plain == "0 3/4")
    }

    @Test
    func plain_negative_returnsNil() {
        #expect(BeatTime(plain: "-1") == nil)
    }

    @Test
    func plain_roundTrip() {
        #expect(BeatTime(plain: "4") == BeatTime(4))
        #expect(BeatTime(plain: "3/4") == BeatTime(Number(3) / Number(4)))
        #expect(BeatTime(plain: "0 3/4") == BeatTime(Number(3) / Number(4)))
        #expect(BeatTime(plain: "not a number") == nil)
    }

    @Test
    func zero() throws {
        let z = try #require(BeatTime(numberValue: 0))

        #expect(z == .zero)
    }
}
