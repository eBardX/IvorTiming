// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing
import XestiNumbers

struct ScoreDurationFormatStyleTests {
}

// MARK: -

extension ScoreDurationFormatStyleTests {
    @Test
    func format() {
        let style = ScoreDuration.FormatStyle(locale: Locale(identifier: "en_US"))
        let plain = style.format(ScoreDuration(4)).characters.reduce(into: "") { $0.append($1) }

        #expect(plain == "4")
    }

    @Test
    func formatted() {
        #expect(!ScoreDuration(4).formatted().characters.isEmpty)
    }

    @Test
    func hashable() {
        let english = ScoreDuration.FormatStyle(locale: Locale(identifier: "en_US"))
        let french = ScoreDuration.FormatStyle(locale: Locale(identifier: "fr_FR"))

        #expect(Set([english, english, french]).count == 2)
    }

    @Test
    func locale() {
        let style = ScoreDuration.FormatStyle(locale: Locale(identifier: "en_US"))

        #expect(style.locale.identifier == "en_US")
    }

    @Test
    func sendable() {
        //
        // The conformance is checked when this compiles:
        //
        let style: any Sendable = ScoreDuration.FormatStyle()

        #expect(style is ScoreDuration.FormatStyle)
    }
}
