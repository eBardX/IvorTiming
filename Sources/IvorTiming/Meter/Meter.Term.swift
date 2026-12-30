// © 2026 John Gary Pusey (see LICENSE.md)

private import XestiNumbers

extension Meter {

    // MARK: Public Nested Types

    /// One term of a ``Meter``: one or more numerator groups over a positive integer denominator.
    ///
    /// Most meters have one term. A meter such as 3/4+3/8, whose groups have different
    /// denominators, has several.
    public struct Term {

        // MARK: Public Initializers

        /// Creates a term from its numerator groups and denominator, returning `nil` if there are
        /// no groups, or if any numerator or the denominator is zero.
        ///
        /// - Parameter numerators:     The numerator groups, in order.
        /// - Parameter denominator:    The denominator.
        public init?(numerators: [UInt],
                     denominator: UInt) {
            guard !numerators.isEmpty,
                  !numerators.contains(0),
                  denominator > 0
            else { return nil }

            self.init(uncheckedNumerators: numerators,
                      denominator: denominator)
        }

        // MARK: Public Instance Properties

        /// The denominator of this term.
        public let denominator: UInt

        /// The numerator groups of this term, in order; never empty.
        public let numerators: [UInt]

        // MARK: Private Initializers

        private init(uncheckedNumerators numerators: [UInt],
                     denominator: UInt) {
            self.denominator = denominator
            self.numerators = numerators
        }
    }
}

// MARK: -

extension Meter.Term {

    // MARK: Public Instance Properties

    /// The felt beats of this term, as a list of their lengths in whole notes, by the rules
    /// ``Meter/pulse`` gives.
    public var pulse: [ScoreDuration] {
        if numerators.count > 1 {
            return numerators.map(_beat)
        }

        let numerator = numerators[0]

        if numerator == 3,
           denominator >= 8 {
            return [_beat(3)]
        }

        if numerator > 3,
           numerator.isMultiple(of: 3) {
            return Array(repeating: _beat(3),
                         count: Int(numerator / 3))
        }

        return Array(repeating: _beat(1),
                     count: Int(numerator))
    }

    // MARK: Internal Instance Properties

    internal var length: ScoreDuration {
        ScoreDuration(Number(numerator: numerators.reduce(0, +),
                             denominator: denominator))
    }

    internal var plain: String {
        numerators.map(String.init).joined(separator: "+") + "/" + String(denominator)
    }

    // MARK: Internal Instance Methods

    // This term by the rule `Meter.scaled(by:)` gives, for a factor `num`/`den` in lowest terms.
    internal func scaled(by num: UInt,
                         over den: UInt) -> Self {
        let product = denominator * den

        if product.isMultiple(of: num) {
            return Self(uncheckedNumerators: numerators,
                        denominator: product / num)
        }

        return Self(uncheckedNumerators: numerators.map { $0 * num },
                    denominator: product)
    }

    // MARK: Private Instance Methods

    private func _beat(_ numerator: UInt) -> ScoreDuration {
        ScoreDuration(Number(numerator: numerator,
                             denominator: denominator))
    }
}

// MARK: - Hashable

extension Meter.Term: Hashable {
}

// MARK: - Sendable

extension Meter.Term: Sendable {
}
