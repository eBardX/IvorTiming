// © 2025–2026 John Gary Pusey (see LICENSE.md)

public import Foundation

private import XestiNumbers

extension WallTime {

    // MARK: Public Nested Types

    /// A format style that produces an attributed string representation of a
    /// ``WallTime`` value.
    public struct FormatStyle {

        // MARK: Public Initializers

        /// Creates a format style with the given locale.
        ///
        /// - Parameter locale:  The locale to use for formatting. Defaults to
        ///                      `.autoupdatingCurrent`.
        public init(locale: Locale = .autoupdatingCurrent) {
            self.baseStyle = Number.FormatStyle(locale: locale)
                .decimalPrecision(3)
                .fractionDisplay(strategy: .simple(alwaysShowDenominator: false))
                .attributed
            self.locale = locale
        }

        // MARK: Public Instance Properties

        /// The locale used for formatting.
        public let locale: Locale

        // MARK: Private Instance Properties

        private let baseStyle: Number.FormatStyle.Attributed
    }
}

// MARK: - FormatStyle

extension WallTime.FormatStyle: FormatStyle {

    // MARK: Public Instance Methods

    /// Returns an attributed string representation of the given wall time.
    ///
    /// - Parameter value:  The wall time to format.
    ///
    /// - Returns:  An attributed string representation of `value`.
    public func format(_ value: WallTime) -> AttributedString {
        baseStyle.format(Number(value.doubleValue))
    }
}

// MARK: - Sendable

extension WallTime.FormatStyle: Sendable {
}

// MARK: -

extension WallTime {

    // MARK: Public Instance Methods

    /// Returns an attributed string representation of this wall time using the
    /// default format style.
    public func formatted() -> AttributedString {
        FormatStyle().format(self)
    }
}
