// © 2026 John Gary Pusey (see LICENSE.md)

public import XestiTools

extension ScoreQuantizer {

    // MARK: Public Nested Types

    /// An error that can occur while performing a score quantizer operation.
    public enum Error {
        /// An empty array of subdivision factors.
        case emptyFactors

        /// A subdivision factor that is not positive.
        case invalidFactor(Int)
    }
}

// MARK: - EnhancedError

extension ScoreQuantizer.Error: EnhancedError {

    // MARK: Public Instance Properties

    /// The error category identifying the source module.
    public var category: Category? {
        Category("IvorTiming")
    }

    /// A human-readable description of this error.
    public var message: String {
        switch self {
        case .emptyFactors:
            "The subdivision factors must not be empty"

        case let .invalidFactor(factor):
            "Invalid subdivision factor: \(factor)"
        }
    }
}

// MARK: - Equatable

extension ScoreQuantizer.Error: Equatable {
}

// MARK: - Sendable

extension ScoreQuantizer.Error: Sendable {
}
