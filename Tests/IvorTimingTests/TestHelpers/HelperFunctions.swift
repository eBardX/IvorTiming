// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTiming
import Testing
import XestiNumbers
import XestiTools

// MARK: -

internal func codingRoundTrip<Value: Codable>(_ value: Value) throws -> Value {
    try JSONDecoder().decode(Value.self, from: JSONEncoder().encode(value))
}

internal func dottedQuarter(_ rate: UInt) -> Tempo {
    Tempo(rate, unit: .dottedQuarter)
}

internal func dur(_ numerator: Int,
                  _ denominator: Int = 1) -> ScoreDuration {
    ScoreDuration(frac(numerator, denominator))
}

internal func encodedJSON(_ value: some Encodable) throws -> String {
    let encoder = JSONEncoder()

    encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]

    return try #require(String(bytes: encoder.encode(value), encoding: .utf8))
}

internal func extras() -> Extras {
    Extras(elements: [Extra(name: "tag")])
}

internal func formatRate(_ tempo: Tempo) -> String {
    let style = Tempo.FormatStyle(locale: Locale(identifier: "en_US"))

    return String(style.format(tempo).characters)
}

internal func frac(_ numerator: Int,
                   _ denominator: Int) -> Number {
    Number(numerator: numerator,
           denominator: denominator)
}

internal func meter(_ plain: String) -> Meter {
    // swiftlint:disable:next force_unwrapping
    Meter(plain: plain)!
}

// A positive score duration of `numerator / denominator` whole notes.
internal func positiveDur(_ numerator: Int,
                          _ denominator: Int = 1) -> PositiveDuration<ScoreDuration> {
    // swiftlint:disable:next force_unwrapping
    PositiveDuration(dur(numerator, denominator))!
}

// A positive wall duration of `numerator / denominator` seconds.
internal func positiveSeconds(_ numerator: Int,
                              _ denominator: Int = 1) -> PositiveDuration<WallDuration> {
    // swiftlint:disable:next force_unwrapping
    PositiveDuration(WallDuration(numberValue: frac(numerator, denominator))!)!
}

internal func scoreTime(_ numerator: Int,
                        _ denominator: Int = 1) -> ScoreTime {
    ScoreTime(frac(numerator, denominator))
}
