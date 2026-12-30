// © 2026 John Gary Pusey (see LICENSE.md)

public import XestiNumbers

private import Foundation

/// A meter: one or more terms, each of one or more numerator groups over a positive integer
/// denominator, or *free*.
///
/// A meter of one term with a single numerator, such as 3/4 or 6/8, is in *simple form*; one with two
/// or more, such as 2+2+3/8, is *grouped*. A meter whose groups have different denominators, such as
/// 3/4+3/8, has several terms. Any positive integer denominator is allowed, so 4/3 and 7/12 are meters
/// too. A *free* meter has no terms, no bar length and no pulse.
///
/// A meter never changes timing: ``ScoreTime`` and ``ScoreDuration`` count
/// whole notes whatever the meter. It only says where the barlines and the felt beats — the
/// ``pulse`` — fall.
///
/// Display-only symbols, such as C for common time, aren’t part of a meter.
public struct Meter {

    // MARK: Public Initializers

    /// Creates a metered meter of one term from its numerator groups and denominator, returning `nil`
    /// if there are no groups, or if any numerator or the denominator is zero.
    ///
    /// - Parameter numerators:     The numerator groups, in order: one for a simple-form meter,
    ///                             two or more for a grouped one.
    /// - Parameter denominator:    The denominator.
    public init?(numerators: [UInt],
                 denominator: UInt) {
        guard let term = Term(numerators: numerators,
                              denominator: denominator)
        else { return nil }

        self.init(uncheckedTerms: [term])
    }

    /// Creates a meter by parsing its plain string representation, returning `nil` if the string
    /// cannot be parsed or is not a valid meter.
    ///
    /// The forms accepted are those ``plain`` produces — `"3/4"`, `"2+2+3/8"`, `"3/4+3/8"` and
    /// `"free"` — with optional spaces around `+` and `/`. A number with no denominator of its own
    /// belongs to the next one written: `"3+2/8+1/4"` is 3+2/8 and then 1/4.
    ///
    /// - Parameter plain:  The plain string representation of the meter.
    public init?(plain: String) {
        let trimmed = plain.trimmingCharacters(in: .whitespaces)

        if trimmed == Self.freePlain {
            self = .free
            return
        }

        var terms: [Term] = []
        var numerators: [UInt] = []

        for group in trimmed.split(separator: "+",
                                   omittingEmptySubsequences: false) {
            let halves = group.split(separator: "/",
                                     omittingEmptySubsequences: false)

            guard halves.count <= 2,
                  let numerator = Self._parseUInt(halves[0])
            else { return nil }

            numerators.append(numerator)

            guard halves.count == 2
            else { continue }

            guard let denominator = Self._parseUInt(halves[1]),
                  let term = Term(numerators: numerators,
                                  denominator: denominator)
            else { return nil }

            terms.append(term)
            numerators = []
        }

        guard numerators.isEmpty
        else { return nil }

        self.init(terms: terms)
    }

    /// Creates a metered meter from its terms, returning `nil` if there are none.
    ///
    /// Terms are kept as they are, even if they have the same denominator: 3/4+2/4 is felt in five
    /// beats, and 3+2/4 in two.
    ///
    /// - Parameter terms:  The terms, in order.
    public init?(terms: [Term]) {
        guard !terms.isEmpty
        else { return nil }

        self.init(uncheckedTerms: terms)
    }

    // MARK: Public Instance Properties

    /// The terms of this meter, in order, or an empty array if it’s free.
    public let terms: [Term]

    // MARK: Private Initializers

    private init(uncheckedTerms terms: [Term]) {
        self.terms = terms
    }
}

// MARK: -

extension Meter {

    // MARK: Public Type Properties

    /// The free meter: no bar length and no pulse.
    public static let free = Self(uncheckedTerms: [])

    // MARK: Public Instance Properties

    /// The length of one full bar of this meter, in whole notes: the sum of its terms, each the sum of
    /// its numerators over its denominator, or `nil` if this meter is free.
    ///
    /// For example, 6/8 has a bar length of 3/4, 2+2+3/8 one of 7/8, and 3/4+3/8 one of 9/8.
    public var barLength: ScoreDuration? {
        guard !isFree
        else { return nil }

        return terms.reduce(.zero) { $0 + $1.length }
    }

    /// The length of each beat of this meter, if its beats are all the same length; otherwise —
    /// for an uneven meter such as 3+2/8 or 3/4+3/8, or a free meter — `nil`.
    public var evenPulse: ScoreDuration? {
        let pulse = pulse

        guard let first = pulse.first,
              pulse.allSatisfy({ $0 == first })
        else { return nil }

        return first
    }

    /// A Boolean value indicating whether this meter is free.
    public var isFree: Bool {
        terms.isEmpty
    }

    /// The meter made by bringing this meter’s terms over their least common denominator, as one term:
    /// 3/4+3/8 becomes 6+3/8. The bar length stays the same, but the pulse can change.
    ///
    /// A free meter, or one that already has one term, is returned as it is. This is `nil` if the
    /// numbers would be too large.
    public var merged: Self? {
        guard terms.count > 1
        else { return self }

        var common: UInt = 1

        for term in terms {
            let (product, overflow) = (common / Self._gcd(common, term.denominator))
                .multipliedReportingOverflow(by: term.denominator)

            guard !overflow
            else { return nil }

            common = product
        }

        var numerators: [UInt] = []

        for term in terms {
            for numerator in term.numerators {
                let (product, overflow) = numerator.multipliedReportingOverflow(by: common / term.denominator)

                guard !overflow
                else { return nil }

                numerators.append(product)
            }
        }

        return Self(numerators: numerators,
                    denominator: common)
    }

    /// The plain string representation of this meter, such as `"3/4"`, `"2+2+3/8"`, `"3/4+3/8"` or
    /// `"free"`.
    public var plain: String {
        isFree ? Self.freePlain : terms.map(\.plain).joined(separator: "+")
    }

    /// The felt beats of one full bar of this meter, as a list of their lengths in whole notes, or
    /// an empty array if this meter is free.
    ///
    /// The pulse of a meter of several terms is each term’s own, one after the other: 3/4+3/8 is felt as
    /// ♩ + ♩ + ♩ + ♩. — and that of a term follows these rules:
    ///
    /// - A grouped term has one beat per group, each *g*/*d* long: 3+2/8 is felt as ♩. + ♩.
    /// - A term with one numerator, *n*/*d*:
    ///   - with *n* = 3 and *d* ≥ 8 has **one** beat of 3/*d*: 3/8, 3/12 and 3/16 are felt in one;
    ///   - otherwise, with *n* a multiple of 3 greater than 3, is compound, with *n*/3 beats of
    ///     3/*d*: 6/8 is 2 × ♩., 6/4 is 2 × 𝅗𝅥., and 6/12 is 2 × ♩;
    ///   - otherwise has *n* beats of 1/*d*: 5/8 is 5 × ♪, 3/4 is 3 × ♩, and 4/3 is 4 × 1/3.
    public var pulse: [ScoreDuration] {
        terms.flatMap(\.pulse)
    }

    // MARK: Public Instance Methods

    /// Returns this meter re-notated so that one bar is a given factor as long, as augmentation
    /// and diminution need.
    ///
    /// For a factor *p*/*q* in lowest terms, if *d*·*q*/*p* is a whole number, the numerators are
    /// kept and that becomes the denominator: 3/4 × 2 is 3/2, and 6/8 × 4/3 is 6/6. Otherwise,
    /// every numerator is multiplied by *p* and the denominator by *q*: 3/4 × 3/2 is 9/8, and
    /// 2+2+3/8 × 3/2 is 6+6+9/16. A simple-form meter stays simple, and a grouped one stays
    /// grouped. The pulse is re-derived by the usual rules, so it can change: 3/4 ÷ 2 is 3/8, felt
    /// in one. Each term of a meter is scaled by itself, so their forms can come out different. A free
    /// meter stays free.
    ///
    /// - Parameter factor:  The factor by which to scale the bar length.
    ///
    /// - Returns:  The scaled meter.
    ///
    /// - Precondition: `factor` must be a positive rational number, and the scaled numerators and
    ///                 denominator must be small enough to represent.
    public func scaled(by factor: Number) -> Self {
        precondition(factor.isRational && factor.isPositive,
                     "Meter scaling factor must be a positive rational number")

        let num = factor.numerator.uintValue
        let den = factor.denominator.uintValue

        return Self(uncheckedTerms: terms.map { $0.scaled(by: num, over: den) })
    }

    // MARK: Private Type Properties

    private static let freePlain = "free"

    // MARK: Private Type Methods

    private static func _gcd(_ lhs: UInt,
                             _ rhs: UInt) -> UInt {
        rhs == 0 ? lhs : _gcd(rhs, lhs % rhs)
    }

    private static func _parseUInt(_ text: Substring) -> UInt? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)

        guard !trimmed.isEmpty,
              trimmed.allSatisfy({ ("0"..."9").contains($0) })
        else { return nil }

        return UInt(trimmed)
    }
}

// MARK: - Codable

extension Meter: Codable {

    // MARK: Public Initializers

    /// Creates a meter by decoding its plain string representation from the provided decoder.
    ///
    /// - Parameter decoder:    The decoder to read from.
    ///
    /// - Throws:   `DecodingError` if the encoded data isn’t a valid plain string representation
    ///             of a meter.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let plain = try container.decode(String.self)

        guard let meter = Self(plain: plain)
        else { throw DecodingError.dataCorruptedError(in: container,
                                                      debugDescription: "Invalid meter: \(plain)") }

        self = meter
    }

    // MARK: Public Instance Methods

    /// Encodes the plain string representation of this meter into the provided encoder.
    ///
    /// - Parameter encoder:    The encoder to write to.
    ///
    /// - Throws:   `EncodingError` if the value cannot be encoded.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()

        try container.encode(plain)
    }
}

// MARK: - CustomStringConvertible

extension Meter: CustomStringConvertible {

    // MARK: Public Instance Properties

    /// A textual representation of this meter: its plain string representation.
    public var description: String {
        plain
    }
}

// MARK: - Hashable

extension Meter: Hashable {
}

// MARK: - Sendable

extension Meter: Sendable {
}
