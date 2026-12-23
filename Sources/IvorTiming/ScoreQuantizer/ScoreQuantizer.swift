// © 2026 John Gary Pusey (see LICENSE.md)

private import XestiNumbers

/// A type that quantizes score times to the nearest subdivision.
///
/// Create a `ScoreQuantizer` with an array of subdivision factors and use it
/// to snap score times to the closest rhythmic grid point.
///
/// Each factor `n` defines a grid of `1/n`-whole-note subdivisions: 16 for
/// sixteenth notes, 12 for triplet eighth notes. The quantizer snaps to
/// whichever grid point across all factors is nearest to the input time.
public struct ScoreQuantizer {

    // MARK: Public Initializers

    /// Creates a score quantizer with the given subdivision factors.
    ///
    /// - Parameter factors:    An array of positive integer subdivision factors. A factor `n`
    ///                         subdivides the whole note into `n` parts.
    ///
    /// - Throws:   ``ScoreQuantizer/Error/emptyFactors`` if `factors` is empty,
    ///             or ``ScoreQuantizer/Error/invalidFactor(_:)`` if any factor is
    ///             not positive.
    public init(factors: [Int]) throws(Error) {
        self.lcmFactor = try Self._computeLCMFactor(factors)
        self.sortedFactors = factors.sorted().map { Number($0) }
    }

    // MARK: Private Instance Properties

    private let lcmFactor: Number
    private let sortedFactors: [Number]
}

// MARK: -

extension ScoreQuantizer {

    // MARK: Public Instance Properties

    /// The largest score duration that evenly divides every factor’s grid spacing — the reciprocal
    /// of the least common multiple of the subdivision factors. For example, 1/48 for factors of
    /// 16 and 12.
    ///
    /// Every grid point is a multiple of this duration, but with several factors, not every
    /// multiple of it is a grid point.
    public var gridUnit: ScoreDuration {
        ScoreDuration(1 / lcmFactor)
    }

    // MARK: Public Instance Methods

    /// Returns the first grid point later than `scoreTime` across the grids of all factors.
    ///
    /// Use this method to find the shortest length that starts at a grid point and also ends on
    /// one. With several factors, that length varies from point to point, and can be longer than
    /// ``gridUnit``.
    ///
    /// - Parameter scoreTime:  The score time to search from. It doesn’t need to be a grid point.
    ///
    /// - Returns:  The earliest grid point strictly after `scoreTime`.
    public func firstGridPoint(after scoreTime: ScoreTime) -> ScoreTime {
        let value = scoreTime.numberValue

        var first = Self._firstPoint(after: value,
                                     factor: sortedFactors[0])

        for factor in sortedFactors.dropFirst() {
            first = min(first, Self._firstPoint(after: value,
                                                factor: factor))
        }

        return ScoreTime(first)
    }

    /// Returns the grid point nearest to `scoreTime` across the grids of all factors.
    ///
    /// If points of two grids are equally near, the one on the coarser grid is returned.
    ///
    /// - Parameter scoreTime:  The score time to quantize.
    ///
    /// - Returns:  The quantized ``ScoreTime``.
    public func quantize(_ scoreTime: ScoreTime) -> ScoreTime {
        let value = scoreTime.numberValue

        var nearest = Self._nearestPoint(to: value,
                                         factor: sortedFactors[0])

        for factor in sortedFactors.dropFirst() {
            let point = Self._nearestPoint(to: value,
                                           factor: factor)

            if abs(point - value) < abs(nearest - value) {
                nearest = point
            }
        }

        return ScoreTime(nearest)
    }

    // MARK: Private Type Methods

    private static func _computeLCMFactor(_ factors: [Int]) throws(Error) -> Number {
        guard !factors.isEmpty
        else { throw Error.emptyFactors }

        for factor in factors {
            guard factor > 0
            else { throw Error.invalidFactor(factor) }
        }

        return factors.reduce(Number(1)) { lcm($0, Number($1)) }
    }

    private static func _firstPoint(after value: Number,
                                    factor: Number) -> Number {
        Number(floor(value * factor).exact.intValue + 1) / factor
    }

    private static func _nearestPoint(to value: Number,
                                      factor: Number) -> Number {
        Number(round(value * factor).exact.intValue) / factor
    }
}

// MARK: - Sendable

extension ScoreQuantizer: Sendable {
}
