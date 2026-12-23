// © 2025–2026 John Gary Pusey (see LICENSE.md)

public import XestiNumbers
public import XestiTools

private import Foundation

/// A point in musical score time, measured in whole notes from time zero.
///
/// A score time counts whole notes, not the beats of a meter: a quarter note after time zero is
/// 1/4, and a triplet eighth note is 1/12. The meter never changes score time; only a ``Tempo``
/// relates whole notes to the clock.
public struct ScoreTime {

    // MARK: Public Initializers

    /// Creates a ``ScoreTime`` from a rational number value.
    ///
    /// - Parameter numberValue:    The rational number of whole notes.
    ///
    /// - Returns:  A new ``ScoreTime``, or `nil` if `numberValue` is not a valid
    ///             score time.
    public init?(numberValue: Number) {
        guard Self.isValid(numberValue)
        else { return nil }

        self.numberValue = numberValue
    }

    /// Creates a score time by parsing its plain string representation, returning `nil` if the
    /// string cannot be parsed or is out of range.
    ///
    /// - Parameter plain:  The plain string representation of the score time (as produced by
    ///                     `plain`).
    public init?(plain: String) {
        guard let numberValue = try? Self.plainParseStrategy.parse(plain)
        else { return nil }

        self.init(numberValue: numberValue)
    }

    // MARK: Public Instance Properties

    /// The rational number of whole notes from time zero representing this time.
    public let numberValue: Number
}

// MARK: -

extension ScoreTime {

    // MARK: Public Type Properties

    /// The zero score time.
    public static let zero = Self(0)

    // MARK: Public Type Methods

    /// Returns a Boolean value indicating whether the given number is a valid
    /// score time.
    ///
    /// - Parameter numberValue:    The number to validate.
    ///
    /// - Returns:  `true` if `numberValue` is rational and non-negative;
    ///             otherwise, `false`.
    public static func isValid(_ numberValue: Number) -> Bool {
        numberValue.isRational && !numberValue.isNegative
    }

    // MARK: Public Instance Properties

    /// The plain string representation of this score time.
    public var plain: String {
        Self.plainFormatStyle.format(numberValue)
    }

    // MARK: Private Type Properties

    private static let plainFormatStyle = Number.FormatStyle(locale: plainLocale)
        .decimalPrecision(0...3)
        .fractionDisplay(strategy: .mixed(alwaysShowInteger: true))
        .grouping(false)

    private static let plainLocale = Locale(identifier: "en_US_POSIX")

    private static let plainParseStrategy = plainFormatStyle.parseStrategy
}

// MARK: - InterpolatableKey

extension ScoreTime: InterpolatableKey {

    // MARK: Public Instance Methods

    /// Returns the fractional position of this score time between two boundary
    /// times.
    ///
    /// - Parameter startValue:  The lower boundary score time.
    /// - Parameter endValue:    The upper boundary score time.
    ///
    /// - Returns:  The fraction in the unit interval `[0, 1]` representing
    ///             this time’s position between `startValue` and `endValue`.
    public func fraction(from startValue: Self,
                         through endValue: Self) -> Double {
        (doubleValue - startValue.doubleValue) / (endValue.doubleValue - startValue.doubleValue)
    }
}

// MARK: - NumberRepresentable

extension ScoreTime: NumberRepresentable {
}

// MARK: - TimeProtocol

extension ScoreTime: TimeProtocol {

    // MARK: Public Type Aliases

    /// The duration type for a score time.
    public typealias DurationType = ScoreDuration

    // MARK: Public Instance Methods

    /// Returns the directed duration from this score time to another.
    ///
    /// - Parameter time:   The destination score time.
    ///
    /// - Returns:  A ``DirectedDuration`` representing the distance and
    ///             direction from this score time to `time`, or `nil` if the
    ///             result cannot be computed.
    public func duration(to time: Self) -> DirectedDuration<DurationType>? {
        let val1 = numberValue
        let val2 = time.numberValue

        if val1 < val2 {
            return DirectedDuration(duration: ScoreDuration(val2 - val1),
                                    direction: .forward)
        }

        if val1 > val2 {
            return DirectedDuration(duration: ScoreDuration(val1 - val2),
                                    direction: .backward)
        }

        return DirectedDuration(duration: .zero,
                                direction: .same)
    }

    /// Returns the score time obtained by moving this time by a directed
    /// duration.
    ///
    /// - Parameter directedDuration:  The directed duration to move by.
    ///
    /// - Returns:  The resulting score time, or `nil` if the result is invalid.
    public func moved(by directedDuration: DirectedDuration<DurationType>) -> Self? {
        switch directedDuration.direction {
        case .backward:
            Self(numberValue: numberValue - directedDuration.duration.numberValue)

        case .forward:
            Self(numberValue: numberValue + directedDuration.duration.numberValue)

        case .same:
            self
        }
    }
}
