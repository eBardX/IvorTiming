// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing
import XestiNumbers
import XestiTools

struct TimeProtocolTests {
}

// MARK: -

extension TimeProtocolTests {
    @Test
    func formatted_scoreTime() {
        let time: any TimeProtocol = ScoreTime(4)

        #expect(!time.formatted().characters.isEmpty)
    }

    @Test
    func formatted_otherType() {
        let time: any TimeProtocol = TickTime(ticks: 3)

        #expect(String(time.formatted().characters) == "tick 3")
    }

    @Test
    func formatted_wallTime() {
        let time: any TimeProtocol = WallTime(4)

        #expect(!time.formatted().characters.isEmpty)
    }

    @Test
    func plain_scoreTime() {
        let time: any TimeProtocol = ScoreTime(4)

        #expect(time.plain == "4")
    }

    @Test
    func plain_otherType() {
        let time: any TimeProtocol = TickTime(ticks: 3)

        #expect(time.plain == "tick 3")
    }

    @Test
    func plain_wallTime() {
        let time: any TimeProtocol = WallTime(4_000_000)

        #expect(time.plain == "4")
    }
}
