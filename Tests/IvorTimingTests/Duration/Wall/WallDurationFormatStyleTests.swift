// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing
import XestiTools

struct WallDurationFormatStyleTests {
}

// MARK: -

extension WallDurationFormatStyleTests {
    @Test
    func format() {
        let style = WallDuration.FormatStyle(locale: Locale(identifier: "en_US"))
        let plain = style.format(WallDuration(4_000_000)).characters.reduce(into: "") { $0.append($1) }

        #expect(plain == "4.000")
    }

    @Test
    func formatted() {
        #expect(!WallDuration(4_000_000).formatted().characters.isEmpty)
    }

    @Test
    func hashable() {
        let english = WallDuration.FormatStyle(locale: Locale(identifier: "en_US"))
        let french = WallDuration.FormatStyle(locale: Locale(identifier: "fr_FR"))

        #expect(Set([english, english, french]).count == 2)
    }

    @Test
    func locale() {
        let style = WallDuration.FormatStyle(locale: Locale(identifier: "en_US"))

        #expect(style.locale.identifier == "en_US")
    }

    @Test
    func sendable() {
        //
        // The conformance is checked when this compiles:
        //
        let style: any Sendable = WallDuration.FormatStyle()

        #expect(style is WallDuration.FormatStyle)
    }
}
