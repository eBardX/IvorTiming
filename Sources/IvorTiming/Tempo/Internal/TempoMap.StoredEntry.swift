// © 2025–2026 John Gary Pusey (see LICENSE.md)

internal import XestiTools

extension TempoMap {

    // MARK: Internal Nested Types

    internal enum StoredEntry {
        case extended(EntryID, ScoreTime, Tempo, Extras)
        case simple(EntryID, ScoreTime, Tempo)

        // MARK: Internal Initializers

        //
        // `entryID` defaults to a fresh identity — the common case, a newly inserted or
        // decoded entry. Passing one explicitly is for the one caller that needs to
        // keep an existing identity across a content change: `update(entryID:tempo:extras:)`.
        //
        internal init(entryID: EntryID = EntryID(),
                      scoreTime: ScoreTime,
                      tempo: Tempo,
                      extras: Extras?) {
            if let extras, !extras.isEmpty {
                self = .extended(entryID, scoreTime, tempo, extras)
            } else {
                self = .simple(entryID, scoreTime, tempo)
            }
        }
    }
}

// MARK: -

extension TempoMap.StoredEntry {

    // MARK: Internal Instance Properties

    internal var entryID: TempoMap.EntryID {
        switch self {
        case let .extended(entryID, _, _, _),
            let .simple(entryID, _, _):
            entryID
        }
    }

    internal var extras: Extras? {
        switch self {
        case let .extended(_, _, _, extras):
            extras

        default:
            nil
        }
    }

    internal var scoreTime: ScoreTime {
        switch self {
        case let .extended(_, scoreTime, _, _),
            let .simple(_, scoreTime, _):
            scoreTime
        }
    }

    internal var tempo: Tempo {
        switch self {
        case let .extended(_, _, tempo, _),
            let .simple(_, _, tempo):
            tempo
        }
    }
}

// MARK: - Codable

extension TempoMap.StoredEntry: Codable {

    // MARK: Internal Initializers

    //
    // Identity is never encoded (see `EntryID`’s doc comment), so decoding always
    // assigns a fresh one via the default parameter — indistinguishable from a
    // freshly inserted entry.
    //
    internal init(from decoder: any Decoder) throws {
        var container = try decoder.unkeyedContainer()

        let scoreTime = try container.decode(ScoreTime.self)
        let tempo = try container.decode(Tempo.self)
        let extras = try container.decodeIfPresent(Extras.self)

        self.init(scoreTime: scoreTime,
                  tempo: tempo,
                  extras: extras)
    }

    // MARK: Internal Instance Methods

    internal func encode(to encoder: any Encoder) throws {
        var container = encoder.unkeyedContainer()

        try container.encode(scoreTime)
        try container.encode(tempo)

        if let extras {
            try container.encode(extras)
        }
    }
}

// MARK: - Comparable

extension TempoMap.StoredEntry: Comparable {

    // MARK: Internal Type Methods

    internal static func < (lhs: Self,
                            rhs: Self) -> Bool {
        lhs.scoreTime < rhs.scoreTime
    }
}

// MARK: - Equatable

extension TempoMap.StoredEntry: Equatable {

    // MARK: Internal Type Methods

    //
    // Identity is deliberately excluded: two entries are equal here exactly when
    // they carry the same score time, tempo, and extras, regardless of which
    // `EntryID` each holds. This is what lets `insert`'s exact-duplicate check, and
    // the `codable`/`equality` tests that construct content-identical entries
    // independently, keep working — a synthesized `==` that compared identity too
    // would make every such pair unequal, since each got a fresh, distinct entryID.
    //
    internal static func == (lhs: Self,
                             rhs: Self) -> Bool {
        (lhs.scoreTime, lhs.tempo, lhs.extras) == (rhs.scoreTime, rhs.tempo, rhs.extras)
    }
}

// MARK: - Sendable

extension TempoMap.StoredEntry: Sendable {
}
