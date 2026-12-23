// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing
import XestiNumbers

struct ScoreTimeFormatStyleTests {
}

// MARK: -

extension ScoreTimeFormatStyleTests {
    @Test
    func format() {
        let style = ScoreTime.FormatStyle(locale: Locale(identifier: "en_US"))
        let plain = style.format(ScoreTime(4)).characters.reduce(into: "") { $0.append($1) }

        #expect(plain == "4")
    }

    @Test
    func formatted() {
        #expect(!ScoreTime(4).formatted().characters.isEmpty)
    }

    @Test
    func hashable() {
        let english = ScoreTime.FormatStyle(locale: Locale(identifier: "en_US"))
        let french = ScoreTime.FormatStyle(locale: Locale(identifier: "fr_FR"))

        #expect(Set([english, english, french]).count == 2)
    }

    @Test
    func locale() {
        let style = ScoreTime.FormatStyle(locale: Locale(identifier: "en_US"))

        #expect(style.locale.identifier == "en_US")
    }

    @Test
    func sendable() {
        //
        // The conformance is checked when this compiles:
        //
        let style: any Sendable = ScoreTime.FormatStyle()

        #expect(style is ScoreTime.FormatStyle)
    }
}
