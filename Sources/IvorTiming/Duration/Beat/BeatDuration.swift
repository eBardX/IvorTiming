// © 2025–2026 John Gary Pusey (see LICENSE.md)

public import XestiNumbers

private import Foundation

/// A non-negative duration in musical beat time, measured in whole notes.
///
/// A beat duration counts whole notes, not the beats of a meter: a quarter note is 1/4, a dotted
/// eighth note 3/16, and a triplet eighth note 1/12.
public struct BeatDuration {

    // MARK: Public Initializers

    /// Creates a ``BeatDuration`` from a rational number value.
    ///
    /// - Parameter numberValue:    The rational number of whole notes.
    ///
    /// - Returns:  A new ``BeatDuration``, or `nil` if `numberValue` is not
    ///             a valid beat duration.
    public init?(numberValue: Number) {
        guard Self.isValid(numberValue)
        else { return nil }

        self.numberValue = numberValue
    }

    /// Creates a beat duration by parsing its plain string representation, returning `nil` if the
    /// string cannot be parsed or is out of range.
    ///
    /// - Parameter plain:  The plain string representation of the beat duration (as produced by
    ///                     `plain`).
    public init?(plain: String) {
        guard let numberValue = try? Self.plainParseStrategy.parse(plain)
        else { return nil }

        self.init(numberValue: numberValue)
    }

    // MARK: Public Instance Properties

    /// The rational number of whole notes representing this duration.
    public let numberValue: Number
}

// MARK: -

extension BeatDuration {

    // MARK: Public Type Properties

    /// The zero beat duration.
    public static let zero = Self(0)

    // MARK: Public Type Methods

    /// Returns a Boolean value indicating whether the given number is a valid
    /// beat duration.
    ///
    /// - Parameter numberValue:    The number to validate.
    ///
    /// - Returns:  `true` if `numberValue` is rational and non-negative;
    ///             otherwise, `false`.
    public static func isValid(_ numberValue: Number) -> Bool {
        numberValue.isRational && !numberValue.isNegative
    }

    // MARK: Public Instance Properties

    /// The plain string representation of this beat duration.
    public var plain: String {
        Self.plainFormatStyle.format(numberValue)
    }

    // MARK: Private Type Properties

    private static let plainFormatStyle = Number.FormatStyle(locale: plainLocale)
        .decimalPrecision(0...3)
        .fractionDisplay(strategy: .mixed(alwaysShowInteger: false))
        .grouping(false)

    private static let plainLocale = Locale(identifier: "en_US_POSIX")

    private static let plainParseStrategy = plainFormatStyle.parseStrategy
}

// MARK: - DurationProtocol

extension BeatDuration: DurationProtocol {

    // MARK: Public Instance Properties

    /// A Boolean value indicating whether this duration is zero.
    public var isZero: Bool {
        self == .zero
    }

    // MARK: Public Instance Methods

    /// Returns the sum of this beat duration and another.
    ///
    /// - Parameter other:  The beat duration to add.
    ///
    /// - Returns:  The sum, or `nil` if the result is not a valid beat
    ///             duration.
    public func adding(_ other: Self) -> Self? {
        Self(numberValue: numberValue + other.numberValue)
    }

    /// Returns this beat duration divided by a factor.
    ///
    /// - Parameter factor:  The divisor.
    ///
    /// - Returns:  The quotient, or `nil` if the result is not a valid beat
    ///             duration.
    public func divided(by factor: Number) -> Self? {
        guard !factor.isZero
        else { return nil }

        return Self(numberValue: numberValue / factor)
    }

    /// Returns this beat duration multiplied by a factor.
    ///
    /// - Parameter factor:  The multiplier.
    ///
    /// - Returns:  The product, or `nil` if the result is not a valid beat
    ///             duration.
    public func multiplied(by factor: Number) -> Self? {
        Self(numberValue: numberValue * factor)
    }

    /// Returns the result of subtracting another beat duration from this
    /// duration.
    ///
    /// - Parameter other:  The beat duration to subtract.
    ///
    /// - Returns:  The difference, or `nil` if the result is not a valid beat
    ///             duration.
    public func subtracting(_ other: Self) -> Self? {
        Self(numberValue: numberValue - other.numberValue)
    }
}

// MARK: - NumberRepresentable

extension BeatDuration: NumberRepresentable {
}
