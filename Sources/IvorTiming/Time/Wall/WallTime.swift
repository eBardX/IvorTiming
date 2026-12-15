// © 2025–2026 John Gary Pusey (see LICENSE.md)

public import XestiNumbers
public import XestiTools

private import Foundation

/// A point in wall-clock time, measured in microseconds from time zero.
public struct WallTime {

    // MARK: Public Initializers

    /// Creates a ``WallTime`` from a number of seconds, rounded to the nearest microsecond.
    ///
    /// A value exactly halfway between two microseconds rounds to the even one.
    ///
    /// - Parameter doubleValue:    The number of seconds from time zero.
    ///
    /// - Returns:  A new ``WallTime``, or `nil` if `doubleValue` is negative, infinite, or NaN,
    ///             or is too large to represent.
    public init?(doubleValue: Double) {
        guard let uintValue = UInt(microsecondsFromSeconds: doubleValue)
        else { return nil }

        self.uintValue = uintValue
    }

    /// Creates a ``WallTime`` from a rational number of seconds, rounded to the nearest
    /// microsecond.
    ///
    /// A value exactly halfway between two microseconds rounds to the even one.
    ///
    /// - Parameter numberValue:    The number of seconds from time zero.
    ///
    /// - Returns:  A new ``WallTime``, or `nil` if `numberValue` is negative or not rational, or
    ///             is too large to represent.
    public init?(numberValue: Number) {
        guard let uintValue = UInt(microsecondsFromSeconds: numberValue)
        else { return nil }

        self.uintValue = uintValue
    }

    /// Creates a wall time by parsing its plain string representation, returning `nil` if the
    /// string cannot be parsed or is out of range.
    ///
    /// - Parameter plain:  The plain string representation of the wall time, in seconds (as
    ///                     produced by `plain`).
    public init?(plain: String) {
        guard let numberValue = try? Self.plainParseStrategy.parse(plain)
        else { return nil }

        self.init(numberValue: numberValue)
    }

    /// Creates a ``WallTime`` from a microsecond count.
    ///
    /// - Parameter uintValue:  The number of microseconds from time zero.
    ///
    /// - Returns:  A new ``WallTime``. This initializer never returns `nil`; it is
    ///             failable only to satisfy the `UIntRepresentable` requirement.
    public init?(uintValue: UInt) {
        self.uintValue = uintValue
    }

    // MARK: Public Instance Properties

    /// The number of microseconds from time zero to this time.
    public let uintValue: UInt

    // MARK: Internal Initializers

    //
    // For internal callers whose seconds are valid by construction. Rounds as
    // `init?(doubleValue:)` does, but traps rather than returning `nil`.
    //
    internal init(seconds: Double) {
        guard let value = Self(doubleValue: seconds)
        else { preconditionFailure("Invalid wall time: \(seconds) seconds") }

        self = value
    }
}

// MARK: -

extension WallTime {

    // MARK: Public Type Properties

    /// The zero wall time.
    public static let zero = Self(0)

    // MARK: Public Instance Properties

    /// The number of seconds from time zero to this time.
    public var doubleValue: Double {
        Double(uintValue) / 1_000_000
    }

    /// The number of seconds from time zero to this time, as a `Number`.
    public var numberValue: Number {
        Number(uintValue) / 1_000_000
    }

    /// The plain string representation of this wall time, in seconds, omitting trailing zero
    /// decimal digits.
    public var plain: String {
        Self.plainFormatStyle.format(numberValue)
    }

    // MARK: Private Type Properties

    private static let plainFormatStyle = Number.FormatStyle(locale: plainLocale)
        .decimalPrecision(0...6)
        .fractionDisplay(strategy: .decimal)
        .grouping(false)

    private static let plainLocale = Locale(identifier: "en_US_POSIX")

    private static let plainParseStrategy = plainFormatStyle.parseStrategy
}

// MARK: - CustomStringConvertible

extension WallTime: CustomStringConvertible {

    // MARK: Public Instance Properties

    /// The plain string representation of this wall time.
    public var description: String {
        plain
    }
}

// MARK: - InterpolatableKey

extension WallTime: InterpolatableKey {

    // MARK: Public Instance Methods

    /// Returns the fractional position of this time between two boundary times.
    ///
    /// - Parameter startValue:  The lower boundary time.
    /// - Parameter endValue:    The upper boundary time.
    ///
    /// - Returns:  The fraction in the unit interval `[0, 1]` representing this
    ///             time’s position between `startValue` and `endValue`.
    public func fraction(from startValue: Self,
                         through endValue: Self) -> Double {
        (doubleValue - startValue.doubleValue) / (endValue.doubleValue - startValue.doubleValue)
    }
}

// MARK: - TimeProtocol

extension WallTime: TimeProtocol {

    // MARK: Public Type Aliases

    /// The duration type for a wall time.
    public typealias DurationType = WallDuration

    // MARK: Public Instance Methods

    /// Returns the directed duration from this wall time to another.
    ///
    /// - Parameter time:   The destination wall time.
    ///
    /// - Returns:  A ``DirectedDuration`` representing the distance and
    ///             direction from this wall time to `time`, or `nil` if the
    ///             result cannot be computed.
    public func duration(to time: Self) -> DirectedDuration<DurationType>? {
        if uintValue < time.uintValue {
            return DirectedDuration(duration: WallDuration(time.uintValue - uintValue),
                                    direction: .forward)
        }

        if uintValue > time.uintValue {
            return DirectedDuration(duration: WallDuration(uintValue - time.uintValue),
                                    direction: .backward)
        }

        return DirectedDuration(duration: .zero,
                                direction: .same)
    }

    /// Returns the wall time obtained by moving this time by a directed
    /// duration.
    ///
    /// - Parameter directedDuration:  The directed duration to move by.
    ///
    /// - Returns:  The resulting wall time, or `nil` if the result is invalid.
    public func moved(by directedDuration: DirectedDuration<DurationType>) -> Self? {
        switch directedDuration.direction {
        case .backward:
            guard uintValue >= directedDuration.duration.uintValue
            else { return nil }

            return Self(uintValue: uintValue - directedDuration.duration.uintValue)

        case .forward:
            let (result, overflow) = uintValue.addingReportingOverflow(directedDuration.duration.uintValue)

            return overflow ? nil : Self(uintValue: result)

        case .same:
            return self
        }
    }
}

// MARK: - UIntRepresentable

extension WallTime: UIntRepresentable {
}
