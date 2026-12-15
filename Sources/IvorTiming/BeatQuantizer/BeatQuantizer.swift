// © 2026 John Gary Pusey (see LICENSE.md)

private import XestiNumbers

/// A type that quantizes beat times to the nearest subdivision.
///
/// Create a `BeatQuantizer` with an array of subdivision factors and use it
/// to snap beat times to the closest rhythmic grid point.
///
/// Each factor `n` defines a grid of `1/n`-whole-note subdivisions: 16 for
/// sixteenth notes, 12 for triplet eighth notes. The quantizer snaps to
/// whichever grid point across all factors is nearest to the input time.
public struct BeatQuantizer {

    // MARK: Public Initializers

    /// Creates a beat quantizer with the given subdivision factors.
    ///
    /// - Parameter factors:    An array of positive integer subdivision factors. A factor `n`
    ///                         subdivides the whole note into `n` parts.
    ///
    /// - Throws:   ``BeatQuantizer/Error/emptyFactors`` if `factors` is empty,
    ///             or ``BeatQuantizer/Error/invalidFactor(_:)`` if any factor is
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

extension BeatQuantizer {

    // MARK: Public Instance Properties

    /// The largest beat duration that evenly divides every factor’s grid spacing — the reciprocal
    /// of the least common multiple of the subdivision factors. For example, 1/48 for factors of
    /// 16 and 12.
    ///
    /// Every grid point is a multiple of this duration, but with several factors, not every
    /// multiple of it is a grid point.
    public var gridUnit: BeatDuration {
        BeatDuration(1 / lcmFactor)
    }

    // MARK: Public Instance Methods

    /// Returns the grid point nearest to `beatTime` across the grids of all factors.
    ///
    /// If points of two grids are equally near, the one on the coarser grid is returned.
    ///
    /// - Parameter beatTime:   The beat time to quantize.
    ///
    /// - Returns:  The quantized ``BeatTime``.
    public func quantize(_ beatTime: BeatTime) -> BeatTime {
        let value = beatTime.numberValue

        var nearest = Self._nearestPoint(to: value,
                                         factor: sortedFactors[0])

        for factor in sortedFactors.dropFirst() {
            let point = Self._nearestPoint(to: value,
                                           factor: factor)

            if abs(point - value) < abs(nearest - value) {
                nearest = point
            }
        }

        return BeatTime(nearest)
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

    private static func _nearestPoint(to value: Number,
                                      factor: Number) -> Number {
        Number(round(value * factor).exact.intValue) / factor
    }
}

// MARK: - Sendable

extension BeatQuantizer: Sendable {
}
