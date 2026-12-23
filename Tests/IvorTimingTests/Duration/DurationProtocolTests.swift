// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing
import XestiNumbers
import XestiTools

struct DurationProtocolTests {
}

// MARK: -

extension DurationProtocolTests {
    @Test
    func formatted_scoreDuration() {
        let duration: any DurationProtocol = ScoreDuration(4)

        #expect(!duration.formatted().characters.isEmpty)
    }

    @Test
    func formatted_otherType() {
        let duration: any DurationProtocol = TickDuration(ticks: 3)

        #expect(String(duration.formatted().characters) == "3 ticks")
    }

    @Test
    func formatted_wallDuration() {
        let duration: any DurationProtocol = WallDuration(4)

        #expect(!duration.formatted().characters.isEmpty)
    }

    @Test
    func plain_scoreDuration() {
        let duration: any DurationProtocol = ScoreDuration(4)

        #expect(duration.plain == "4")
    }

    @Test
    func plain_otherType() {
        let duration: any DurationProtocol = TickDuration(ticks: 3)

        #expect(duration.plain == "3 ticks")
    }

    @Test
    func plain_wallDuration() {
        let duration: any DurationProtocol = WallDuration(4_000_000)

        #expect(duration.plain == "4")
    }
}
