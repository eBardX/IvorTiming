// © 2025–2026 John Gary Pusey (see LICENSE.md)

public import XestiNumbers

extension ScoreTime {

    // MARK: Public Type Methods

    /// Returns a score time scaled by a factor.
    ///
    /// - Parameter time:    The score time to scale.
    /// - Parameter factor:  The scaling factor.
    ///
    /// - Returns:  The product of `time` and `factor`.
    ///
    /// - Precondition: `factor` must be rational and non-negative.
    public static func * (time: Self,
                          factor: Number) -> Self {
        ScoreTime(time.numberValue * factor)
    }

    /// Scales a score time by a factor in place.
    ///
    /// - Parameter time:    The score time to update.
    /// - Parameter factor:  The scaling factor.
    ///
    /// - Precondition: `factor` must be rational and non-negative.
    public static func *= (time: inout Self,
                           factor: Number) {
        time = time * factor
    }

    /// Returns a score time advanced by a duration.
    ///
    /// - Parameter time:  The score time to advance.
    /// - Parameter dur:   The score duration to add.
    ///
    /// - Returns:  The score time `dur` after `time`.
    public static func + (time: Self,
                          dur: ScoreDuration) -> Self {
        ScoreTime(time.numberValue + dur.numberValue)
    }

    /// Advances a score time by a duration in place.
    ///
    /// - Parameter time:  The score time to update.
    /// - Parameter dur:   The score duration to add.
    public static func += (time: inout Self,
                           dur: ScoreDuration) {
        time = time + dur
    }

    /// Returns a score time retreated by a duration.
    ///
    /// - Parameter time:  The score time to retreat.
    /// - Parameter dur:   The score duration to subtract.
    ///
    /// - Returns:  The score time `dur` before `time`.
    ///
    /// - Precondition: `dur` must not exceed `time`.
    public static func - (time: Self,
                          dur: ScoreDuration) -> Self {
        ScoreTime(time.numberValue - dur.numberValue)
    }

    /// Returns the duration between two score times.
    ///
    /// - Parameter time1:  The first score time.
    /// - Parameter time2:  The second score time.
    ///
    /// - Returns:  The score duration from `time2` to `time1`.
    ///
    /// - Precondition: `time2` must not be later than `time1`.
    public static func - (time1: Self,
                          time2: Self) -> ScoreDuration {
        ScoreDuration(time1.numberValue - time2.numberValue)
    }

    /// Retreats a score time by a duration in place.
    ///
    /// - Parameter time:  The score time to update.
    /// - Parameter dur:   The score duration to subtract.
    ///
    /// - Precondition: `dur` must not exceed `time`.
    public static func -= (time: inout Self,
                           dur: ScoreDuration) {
        time = time - dur
    }
}
