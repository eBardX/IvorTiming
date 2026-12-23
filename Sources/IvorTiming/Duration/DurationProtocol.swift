// © 2025–2026 John Gary Pusey (see LICENSE.md)

public import Foundation
public import XestiNumbers

/// A protocol for types that represent a non-negative duration of time.
public protocol DurationProtocol: Codable,
                                  Comparable,
                                  Equatable,
                                  Hashable,
                                  Sendable {

    // MARK: Public Instance Properties

    /// A Boolean value indicating whether this duration is zero.
    var isZero: Bool { get }

    // MARK: Public Instance Methods

    /// Returns the sum of this duration and another, or `nil` if the result
    /// is invalid.
    ///
    /// - Parameter other:  The duration to add.
    ///
    /// - Returns:  The sum of the two durations, or `nil` if the result is
    ///             invalid.
    func adding(_ other: Self) -> Self?

    /// Returns this duration divided by a factor, or `nil` if the result is
    /// invalid.
    ///
    /// - Parameter factor:  The divisor.
    ///
    /// - Returns:  This duration divided by `factor`, or `nil` if the result
    ///             is invalid.
    func divided(by factor: Number) -> Self?

    /// Returns this duration multiplied by a factor, or `nil` if the result
    /// is invalid.
    ///
    /// - Parameter factor:  The multiplier.
    ///
    /// - Returns:  This duration multiplied by `factor`, or `nil` if the
    ///             result is invalid.
    func multiplied(by factor: Number) -> Self?

    /// Returns the result of subtracting another duration from this duration,
    /// or `nil` if the result is invalid.
    ///
    /// - Parameter other:  The duration to subtract.
    ///
    /// - Returns:  The difference of the two durations, or `nil` if the
    ///             result is invalid.
    func subtracting(_ other: Self) -> Self?
}

// MARK: -

extension DurationProtocol {

    // MARK: Public Instance Properties

    /// The plain string representation of this duration.
    public var plain: String {
        switch self {
        case let value as ScoreDuration:
            value.plain

        case let value as WallDuration:
            value.plain

        default:
            "\(self)"
        }
    }

    // MARK: Public Instance Methods

    /// Returns an attributed string representation of this duration using the
    /// default format style.
    public func formatted() -> AttributedString {
        switch self {
        case let value as ScoreDuration:
            value.formatted()

        case let value as WallDuration:
            value.formatted()

        default:
            AttributedString("\(self)")
        }
    }
}
