// © 2026 John Gary Pusey (see LICENSE.md)

public import XestiNumbers

/// A written duration, as a note or rest shows it: a base value from a breve down to a 128th note,
/// with up to two dots, and optionally as one of a tuplet.
///
/// A note value says nothing about pitch. Nor is it an amount of time, as a ``ScoreDuration`` is,
/// but a way to write one: 5/16 is one duration, but takes two tied note values.
///
/// A tuplet number *m*, such as 3 for a triplet, shortens the value by *m*:*n*, where *n* is the
/// largest power of two below *m*: 3:2, 5:4, 6:4, 7:4, 9:8 … 15:8.
///
/// Use ``decompose(_:)`` to find the note values that write a ``ScoreDuration``.
public struct NoteValue {

    // MARK: Public Initializers

    /// Creates a note value, returning `nil` if any argument is out of range.
    ///
    /// - Parameter exponent:   The base value, as a power of two of a whole note. Must be in
    ///                         ``exponents``.
    /// - Parameter dots:       The number of dots. Must be in ``dotCounts``. Defaults to `0`.
    /// - Parameter tuplet:     The tuplet number, or `nil` for none. Must be in
    ///                         ``tupletNumbers``. Defaults to `nil`.
    public init?(exponent: Int,
                 dots: Int = 0,
                 tuplet: Int? = nil) {
        guard Self.exponents.contains(exponent),
              Self.dotCounts.contains(dots),
              tuplet.map(Self.tupletNumbers.contains) ?? true
        else { return nil }

        self.dots = dots
        self.exponent = exponent
        self.tuplet = tuplet
    }

    // MARK: Public Instance Properties

    /// The number of dots.
    public let dots: Int

    /// The base value, as a power of two of a whole note: 1 for a breve, 0 for a whole note, −2
    /// for a quarter note, down to −7 for a 128th note.
    public let exponent: Int

    /// The tuplet number, such as 3 for a triplet, or `nil` if this value isn’t one of a tuplet.
    public let tuplet: Int?
}

// MARK: -

extension NoteValue {

    // MARK: Public Type Properties

    /// The numbers of dots a note value can have.
    public static let dotCounts = 0...2

    /// The base values a note value can have, as powers of two of a whole note.
    public static let exponents = -7...1

    /// The most tied note values ``decompose(_:)`` returns.
    public static let maximumTiedCount = 3

    /// The tuplet numbers a note value can have.
    public static let tupletNumbers = 3...15

    // MARK: Public Type Methods

    /// Returns the note values that write a duration, tied if there are several, or `nil` if it
    /// can’t be written as note values.
    ///
    /// The note values are found as follows:
    ///
    /// 1. If the odd part *m* of the duration’s denominator is greater than 1, every value is one
    ///    of a tuplet numbered *m*: 1/12 is a triplet eighth note.
    /// 2. If one plain, dotted or double-dotted value writes the duration, it’s the only one.
    /// 3. Otherwise, two or three tied values are taken greedily, longest first: 5/16 is a quarter
    ///    note tied to a 16th note.
    ///
    /// A duration can’t be written as note values if it’s zero or inexact, or if it needs more
    /// than ``maximumTiedCount`` values, a tuplet number outside ``tupletNumbers``, or a value
    /// shorter than a 128th note.
    ///
    /// - Parameter duration:   The duration to write.
    ///
    /// - Returns:  The note values, longest first and all with the same tuplet number, or `nil`.
    public static func decompose(_ duration: ScoreDuration) -> [Self]? {
        let value = duration.numberValue

        guard value.isExact,
              !duration.isZero,
              value.denominator <= maximumDenominator
        else { return nil }

        var oddPart = value.denominator.intValue

        while oddPart.isMultiple(of: 2) {
            oddPart /= 2
        }

        guard oddPart > 1
        else { return _tiedValues(value,
                                  tuplet: nil) }

        guard tupletNumbers.contains(oddPart)
        else { return nil }

        return _tiedValues(value * Number(numerator: oddPart,
                                          denominator: tupletDenominator(oddPart)),
                           tuplet: oddPart)
    }

    /// Returns *n* in a tuplet’s ratio *m*:*n*: the largest power of two below its number.
    ///
    /// For example, the result is 2 for a triplet, and 4 for a quintuplet.
    ///
    /// - Parameter tuplet:  The tuplet number, *m*.
    ///
    /// - Returns:  The largest power of two below `tuplet`, or 1 if there is none.
    public static func tupletDenominator(_ tuplet: Int) -> Int {
        var result = 1

        while result * 2 < tuplet {
            result *= 2
        }

        return result
    }

    // MARK: Public Instance Properties

    /// The length of this note value, in whole notes, with its dots and tuplet applied.
    public var duration: Number {
        undottedDuration * Number(numerator: (1 << (dots + 1)) - 1,
                                  denominator: 1 << dots)
    }

    /// The length of this note value, in whole notes, with its tuplet applied but not its dots.
    public var undottedDuration: Number {
        let base = exponent >= 0
            ? Number(1 << exponent)
            : Number(numerator: 1,
                     denominator: 1 << -exponent)

        guard let tuplet
        else { return base }

        return base * Number(numerator: Self.tupletDenominator(tuplet),
                             denominator: tuplet)
    }

    // MARK: Private Type Properties

    private static let maximumDenominator = Number(1 << 24)

    // Every plain, dotted and double-dotted value, longest first.
    private static let untupledValues: [Self] = exponents
        .flatMap { exponent in dotCounts.compactMap { Self(exponent: exponent, dots: $0) } }
        .sorted { $0.duration > $1.duration }

    // MARK: Private Type Methods

    // At most `maximumTiedCount` untupled values that add up to `value`, taken greedily, longest
    // first, each given `tuplet`.
    private static func _tiedValues(_ value: Number,
                                    tuplet: Int?) -> [Self]? {
        var result: [Self] = []
        var remaining = value

        while !remaining.isZero {
            guard result.count < maximumTiedCount,
                  let next = untupledValues.first(where: { $0.duration <= remaining }),
                  let tupled = Self(exponent: next.exponent,
                                    dots: next.dots,
                                    tuplet: tuplet)
            else { return nil }

            result.append(tupled)

            remaining -= next.duration
        }

        return result
    }
}

// MARK: - Hashable

extension NoteValue: Hashable {
}

// MARK: - Sendable

extension NoteValue: Sendable {
}
