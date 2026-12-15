// © 2025–2026 John Gary Pusey (see LICENSE.md)

public import XestiNumbers

internal import XestiTools

extension WallDuration {

    // MARK: Public Type Methods

    /// Returns a wall duration scaled by a factor.
    ///
    /// - Parameter dur:     The wall duration to scale.
    /// - Parameter factor:  The scaling factor.
    ///
    /// - Returns:  The product of `dur` and `factor`.
    ///
    /// - Precondition: `factor` must not be negative, and the product must be representable.
    public static func * (dur: Self,
                          factor: Number) -> Self {
        WallDuration(seconds: dur.doubleValue * factor.doubleValue)
    }

    /// Scales a wall duration by a factor in place.
    ///
    /// - Parameter dur:     The wall duration to update.
    /// - Parameter factor:  The scaling factor.
    ///
    /// - Precondition: `factor` must not be negative, and the product must be representable.
    public static func *= (dur: inout Self,
                           factor: Number) {
        dur = dur * factor
    }

    /// Returns the sum of two wall durations.
    ///
    /// - Parameter dur1:   The first wall duration.
    /// - Parameter dur2:   The second wall duration.
    ///
    /// - Returns:  The sum of `dur1` and `dur2`.
    ///
    /// - Precondition: The sum must be representable.
    public static func + (dur1: Self,
                          dur2: Self) -> Self {
        WallDuration(dur1.uintValue + dur2.uintValue)
    }

    /// Adds a wall duration to another in place.
    ///
    /// - Parameter dur1:   The wall duration to update.
    /// - Parameter dur2:   The wall duration to add.
    ///
    /// - Precondition: The sum must be representable.
    public static func += (dur1: inout Self,
                           dur2: Self) {
        dur1 = dur1 + dur2
    }

    /// Returns the difference of two wall durations.
    ///
    /// - Parameter dur1:   The wall duration to subtract from.
    /// - Parameter dur2:   The wall duration to subtract.
    ///
    /// - Returns:  The difference of `dur1` and `dur2`.
    ///
    /// - Precondition: `dur2` must not exceed `dur1`.
    public static func - (dur1: Self,
                          dur2: Self) -> Self {
        WallDuration(dur1.uintValue - dur2.uintValue)
    }

    /// Subtracts a wall duration from another in place.
    ///
    /// - Parameter dur1:   The wall duration to update.
    /// - Parameter dur2:   The wall duration to subtract.
    ///
    /// - Precondition: `dur2` must not exceed `dur1`.
    public static func -= (dur1: inout Self,
                           dur2: Self) {
        dur1 = dur1 - dur2
    }
}
