// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing
import XestiNumbers

struct ScoreDurationTests {
}

// MARK: -

extension ScoreDurationTests {
    @Test
    func adding() {
        #expect(ScoreDuration(1).adding(ScoreDuration(2)) == ScoreDuration(3))
        #expect(ScoreDuration.zero.adding(.zero) == .zero)
    }

    @Test
    func codable() throws {
        let original = ScoreDuration(3)
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(ScoreDuration.self, from: data)

        #expect(decoded == original)
    }

    @Test
    func comparable() {
        #expect(ScoreDuration(1) < ScoreDuration(2))
        #expect(ScoreDuration(1) == ScoreDuration(1)) // swiftlint:disable:this identical_operands
        #expect(ScoreDuration(2) > ScoreDuration(1))
    }

    @Test
    func divided() {
        #expect(ScoreDuration(4).divided(by: 2) == ScoreDuration(2))
        #expect(ScoreDuration(4).divided(by: 0) == nil)
        #expect(ScoreDuration(4).divided(by: Number(0.0)) == nil)
    }

    @Test
    func divided_negativeFactor_returnsNil() {
        #expect(ScoreDuration(4).divided(by: -2) == nil)
    }

    @Test
    func hashable() {
        let set: Set<ScoreDuration> = [ScoreDuration(1), ScoreDuration(1), ScoreDuration(2)]

        #expect(set.count == 2)
    }

    @Test
    func init_invalid() {
        #expect(ScoreDuration(numberValue: -1) == nil)
    }

    @Test
    func init_valid() {
        #expect(ScoreDuration(numberValue: 0) != nil)
        #expect(ScoreDuration(numberValue: 1) != nil)
    }

    @Test
    func isValid() {
        #expect(ScoreDuration.isValid(Number(0)))
        #expect(ScoreDuration.isValid(Number(1)))
        #expect(!ScoreDuration.isValid(Number(-1)))
    }

    @Test
    func isValid_notRational() {
        #expect(!ScoreDuration.isValid(.nan))
        #expect(!ScoreDuration.isValid(.positiveInfinity))
    }

    @Test
    func isZero() {
        #expect(ScoreDuration.zero.isZero)
        #expect(!ScoreDuration(1).isZero)
    }

    @Test
    func multiplied() {
        #expect(ScoreDuration(2).multiplied(by: 3) == ScoreDuration(6))
    }

    @Test
    func multiplied_negativeFactor_returnsNil() {
        #expect(ScoreDuration(2).multiplied(by: -3) == nil)
    }

    @Test
    func plain() {
        #expect(ScoreDuration(4).plain == "4")
        #expect(ScoreDuration(Number(3) / Number(4)).plain == "3/4")
    }

    @Test
    func plain_negative_returnsNil() {
        #expect(ScoreDuration(plain: "-1") == nil)
    }

    @Test
    func plain_roundTrip() {
        #expect(ScoreDuration(plain: "4") == ScoreDuration(4))
        #expect(ScoreDuration(plain: "3/4") == ScoreDuration(Number(3) / Number(4)))
        #expect(ScoreDuration(plain: "not a number") == nil)
    }

    @Test
    func subtracting() {
        #expect(ScoreDuration(3).subtracting(ScoreDuration(1)) == ScoreDuration(2))
        #expect(ScoreDuration(1).subtracting(ScoreDuration(3)) == nil)
    }

    @Test
    func zero() throws {
        let z = try #require(ScoreDuration(numberValue: 0))

        #expect(z == .zero)
        #expect(z.isZero)
    }
}
