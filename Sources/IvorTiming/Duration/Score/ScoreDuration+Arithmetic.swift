// © 2025–2026 John Gary Pusey (see LICENSE.md)

public import XestiNumbers

extension ScoreDuration {

    // MARK: Public Type Methods

    /// Returns a score duration scaled by a factor.
    ///
    /// - Parameter dur:     The score duration to scale.
    /// - Parameter factor:  The scaling factor.
    ///
    /// - Returns:  The product of `dur` and `factor`.
    ///
    /// - Precondition: `factor` must be rational and non-negative.
    public static func * (dur: Self,
                          factor: Number) -> Self {
        ScoreDuration(dur.numberValue * factor)
    }

    /// Scales a score duration by a factor in place.
    ///
    /// - Parameter dur:     The score duration to update.
    /// - Parameter factor:  The scaling factor.
    ///
    /// - Precondition: `factor` must be rational and non-negative.
    public static func *= (dur: inout Self,
                           factor: Number) {
        dur = dur * factor
    }

    /// Returns the sum of two score durations.
    ///
    /// - Parameter dur1:   The first score duration.
    /// - Parameter dur2:   The second score duration.
    ///
    /// - Returns:  The sum of `dur1` and `dur2`.
    public static func + (dur1: Self,
                          dur2: Self) -> Self {
        ScoreDuration(dur1.numberValue + dur2.numberValue)
    }

    /// Adds a score duration to another in place.
    ///
    /// - Parameter dur1:   The score duration to update.
    /// - Parameter dur2:   The score duration to add.
    public static func += (dur1: inout Self,
                           dur2: Self) {
        dur1 = dur1 + dur2
    }

    /// Returns the difference of two score durations.
    ///
    /// - Parameter dur1:   The score duration to subtract from.
    /// - Parameter dur2:   The score duration to subtract.
    ///
    /// - Returns:  The difference of `dur1` and `dur2`.
    ///
    /// - Precondition: `dur2` must not exceed `dur1`.
    public static func - (dur1: Self,
                          dur2: Self) -> Self {
        ScoreDuration(dur1.numberValue - dur2.numberValue)
    }

    /// Subtracts a score duration from another in place.
    ///
    /// - Parameter dur1:   The score duration to update.
    /// - Parameter dur2:   The score duration to subtract.
    ///
    /// - Precondition: `dur2` must not exceed `dur1`.
    public static func -= (dur1: inout Self,
                           dur2: Self) {
        dur1 = dur1 - dur2
    }
}
