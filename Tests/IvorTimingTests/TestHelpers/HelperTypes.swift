// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTiming
import XestiNumbers
import XestiTools

// A duration type the package doesn't know about, for reaching the fallbacks in
// `DurationProtocol`.
internal struct TickDuration {
    internal let ticks: Int
}

// MARK: - CustomStringConvertible

extension TickDuration: CustomStringConvertible {
    internal var description: String {
        "\(ticks) ticks"
    }
}

// MARK: - DurationProtocol

extension TickDuration: DurationProtocol {
    internal static func < (lhs: Self,
                            rhs: Self) -> Bool {
        lhs.ticks < rhs.ticks
    }

    internal var isZero: Bool {
        ticks == 0
    }

    internal func adding(_ other: Self) -> Self? {
        Self(ticks: ticks + other.ticks)
    }

    internal func divided(by _: Number) -> Self? {
        nil
    }

    internal func multiplied(by _: Number) -> Self? {
        nil
    }

    internal func subtracting(_ other: Self) -> Self? {
        Self(ticks: ticks - other.ticks)
    }
}

// A time type the package doesn't know about, for reaching the fallbacks in `TimeProtocol`.
internal struct TickTime {
    internal let ticks: Int
}

// MARK: - CustomStringConvertible

extension TickTime: CustomStringConvertible {
    internal var description: String {
        "tick \(ticks)"
    }
}

// MARK: - TimeProtocol

extension TickTime: TimeProtocol {
    internal static let zero = Self(ticks: 0)

    internal static func < (lhs: Self,
                            rhs: Self) -> Bool {
        lhs.ticks < rhs.ticks
    }

    internal func duration(to _: Self) -> DirectedDuration<TickDuration>? {
        nil
    }

    internal func fraction(from _: Self,
                           through _: Self) -> Double {
        0
    }

    internal func moved(by _: DirectedDuration<TickDuration>) -> Self? {
        nil
    }
}
