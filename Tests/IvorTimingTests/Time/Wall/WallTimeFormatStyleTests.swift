// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing
import XestiTools

struct WallTimeFormatStyleTests {
}

// MARK: -

extension WallTimeFormatStyleTests {
    @Test
    func format() {
        let style = WallTime.FormatStyle(locale: Locale(identifier: "en_US"))
        let plain = style.format(WallTime(4_000_000)).characters.reduce(into: "") { $0.append($1) }

        #expect(plain == "4.000")
    }

    @Test
    func formatted() {
        #expect(!WallTime(4_000_000).formatted().characters.isEmpty)
    }

    @Test
    func hashable() {
        let english = WallTime.FormatStyle(locale: Locale(identifier: "en_US"))
        let french = WallTime.FormatStyle(locale: Locale(identifier: "fr_FR"))

        #expect(Set([english, english, french]).count == 2)
    }

    @Test
    func locale() {
        let style = WallTime.FormatStyle(locale: Locale(identifier: "en_US"))

        #expect(style.locale.identifier == "en_US")
    }

    @Test
    func sendable() {
        //
        // The conformance is checked when this compiles:
        //
        let style: any Sendable = WallTime.FormatStyle()

        #expect(style is WallTime.FormatStyle)
    }
}
