// © 2025–2026 John Gary Pusey (see LICENSE.md)

public import XestiTools

private import XestiNumbers

/// A score-time–indexed map of tempos.
public struct TempoMap {

    // MARK: Public Initializers

    /// Creates a new, empty tempo map with the given default tempo.
    ///
    /// - Parameter defaultTempo:   The tempo used when the tempo map is empty.
    ///                             Defaults to `.default` (♩ = 60).
    public init(defaultTempo: Tempo = .default) {
        self.defaultTempo = defaultTempo
        self.entries = []
        self.hasExtras = false
    }

    // MARK: Public Instance Properties

    /// The tempo used when this tempo map contains no entries.
    public let defaultTempo: Tempo

    /// A Boolean value indicating whether any entry in this tempo map carries
    /// extra data.
    public internal(set) var hasExtras: Bool

    // MARK: Internal Instance Properties

    internal var entries: [StoredEntry]
}

// MARK: -

extension TempoMap {

    // MARK: Public Instance Subscripts

    /// Returns the interpolated tempo in effect at the given score time.
    ///
    /// Between two entries, the speed follows an ease-in curve: with starting and ending speeds
    /// *s* and *e* (each a tempo’s ``Tempo/numberValue``), the speed at fraction *f* of the way
    /// from one entry to the next is *s* + (*e* − *s*)·*f*². It’s computed exactly, and returned
    /// in the unit of the entry the ramp starts from. For example, halfway from ♩. = 90 to
    /// ♪ = 300, the speed is 555/16 whole notes per minute, returned as ♩. = 92½.
    ///
    /// - Parameter scoreTime:  The score time at which to query the tempo.
    ///
    /// - Returns:  The ``Tempo`` value in effect at `scoreTime`, or
    ///             ``defaultTempo`` if this tempo map is empty.
    public subscript(_ scoreTime: ScoreTime) -> Tempo {
        guard !entries.isEmpty
        else { return defaultTempo }

        guard let idx = entries.firstIndex(where: { scoreTime < $0.scoreTime })
        else { return entries[entries.endIndex - 1].tempo }

        guard idx > 0
        else { return entries[0].tempo }

        let startEntry = entries[idx - 1]
        let endEntry = entries[idx]

        let fraction = (scoreTime - startEntry.scoreTime).numberValue
            / (endEntry.scoreTime - startEntry.scoreTime).numberValue

        let startSpeed = startEntry.tempo.numberValue
        let endSpeed = endEntry.tempo.numberValue
        let speed = startSpeed + (endSpeed - startSpeed) * fraction * fraction
        let unit = startEntry.tempo.unit

        return Tempo(uncheckedRate: speed / unit.numberValue,
                     unit: unit)
    }

    // MARK: Public Instance Methods

    /// Inserts a tempo entry into this tempo map at the given score time.
    ///
    /// An entry that exactly duplicates one already present — same score time,
    /// tempo, and extras — carries no information beyond the original and is
    /// silently ignored. Two entries at the same score time with *different*
    /// tempos are a deliberate, meaningful step (interpolation jumps
    /// instantly at that score time), and are unaffected by this check.
    ///
    /// - Parameter scoreTime:  The score time at which the tempo takes effect.
    /// - Parameter tempo:      The tempo to insert.
    /// - Parameter extras:     Optional extra data attached to the entry.
    ///                         Defaults to `nil`.
    ///
    /// - Returns:  A pair of the identity that now addresses this entry —
    ///             a freshly generated identity, unless the insertion
    ///             collapsed into a pre-existing exact duplicate (see
    ///             above), in which case the survivor’s identity — and
    ///             `inserted`, `true` if a new entry was added and `false`
    ///             if the insertion collapsed into that pre-existing
    ///             duplicate instead.
    @discardableResult
    public mutating func insert(scoreTime: ScoreTime,
                                tempo: Tempo,
                                extras: Extras? = nil) -> (entryID: EntryID, inserted: Bool) {
        _insert(entryID: EntryID(),
                scoreTime: scoreTime,
                tempo: tempo,
                extras: extras)
    }

    /// Merges the entries from another tempo map into this tempo map.
    ///
    /// This tempo map keeps its own ``defaultTempo``; the default tempo of `other` is ignored.
    ///
    /// An entry of `other` that exactly duplicates one already present — same score time, tempo, and
    /// extras — is ignored, as in ``insert(scoreTime:tempo:extras:)``. The others keep their
    /// identities, except that one whose identity is already in use in this tempo map gets a new
    /// one.
    ///
    /// - Parameter other:  The tempo map whose entries are merged into this
    ///                     tempo map.
    public mutating func merge(with other: Self) {
        guard !other.entries.isEmpty
        else { return }

        var entryIDs = Set(entries.map(\.entryID))

        for entry in other.entries where !entries.contains(entry) {
            //
            // The maps can share identities if one began as a copy of the other, so an entry whose
            // identity is already taken gets a fresh one:
            //
            let entryID = entryIDs.contains(entry.entryID) ? EntryID() : entry.entryID

            entryIDs.insert(entryID)
            entries.append(StoredEntry(entryID: entryID,
                                       scoreTime: entry.scoreTime,
                                       tempo: entry.tempo,
                                       extras: entry.extras))
        }

        entries.sort()

        hasExtras = hasExtras || other.hasExtras
    }

    /// Moves the tempo entry with the given identity to a new score time,
    /// keeping its tempo and extras, and re-sorts it into place.
    ///
    /// Unlike ``update(entryID:tempo:extras:)``, this is expected to reorder
    /// entries — that is the point of editing the score time itself. Two
    /// entries legitimately ending up at the same score time (see
    /// ``insert(scoreTime:tempo:extras:)`` for the discontinuity use case) is
    /// not treated as a collision to reject; the moved entry simply takes
    /// its place among any others already there, exactly as a fresh
    /// insertion would.
    ///
    /// The one case where `entryID` stops identifying the moved entry afterward is
    /// when the move lands it exactly on top of another entry already
    /// present — same score time, tempo, and extras — the same exact-duplicate
    /// case ``insert(scoreTime:tempo:extras:)`` silently collapses. There, the
    /// moved entry merges into that pre-existing one instead of being kept
    /// separately, so `entryID` no longer names anything in the map; the returned
    /// identity is the survivor’s instead, which a caller must switch to
    /// addressing from then on.
    ///
    /// - Parameter entryID:    The identity of the entry to move.
    /// - Parameter scoreTime:  The new score time for the entry.
    ///
    /// - Returns:  The identity that now addresses this entry’s content — `entryID`
    ///             itself, unless the move merged it into a pre-existing exact
    ///             duplicate, in which case the survivor’s identity. `nil` if
    ///             `entryID` did not identify any entry and nothing moved.
    @discardableResult
    public mutating func move(entryID: EntryID,
                              to scoreTime: ScoreTime) -> EntryID? {
        guard let position = firstIndex(entryID: entryID)
        else { return nil }

        let entry = entries.remove(at: position)

        let (newID, _) = _insert(entryID: entryID,
                                 scoreTime: scoreTime,
                                 tempo: entry.tempo,
                                 extras: entry.extras)

        hasExtras = Self.hasExtras(in: entries)

        return newID
    }

    /// Removes the tempo entry with the given identity, if present.
    ///
    /// - Parameter entryID:  The identity of the entry to remove. An identity
    ///                       naming no entry is ignored.
    ///
    /// - Returns:  `true` if `entryID` identified an entry and it was
    ///             removed, `false` if `entryID` named no entry and nothing
    ///             happened.
    @discardableResult
    public mutating func remove(entryID: EntryID) -> Bool {
        guard let position = firstIndex(entryID: entryID)
        else { return false }

        entries.remove(at: position)

        hasExtras = Self.hasExtras(in: entries)

        return true
    }

    /// Replaces the tempo entry with the given identity, in place.
    ///
    /// Unlike a ``remove(entryID:)`` followed by an ``insert(scoreTime:tempo:extras:)``, this
    /// keeps the entry’s identity and does not reorder entries. Reordering only matters when more
    /// than one entry shares a score time: insertion always lands after every entry already at that
    /// score time, so a remove-then-insert edit of one entry among ties silently changes the order of
    /// entries that were never touched. And — unlike a position — the identity keeps addressing
    /// this same entry across any other entry’s edit, so a caller never needs to re-resolve it
    /// first.
    ///
    /// The edit can turn this entry into an exact duplicate of another one
    /// already at the same score time — same score time, tempo, and extras —
    /// the same combination ``insert(scoreTime:tempo:extras:)`` silently
    /// collapses. When that happens, `entryID` always keeps addressing the
    /// entry that was just updated; the *other*, pre-existing entry is the
    /// one silently removed instead. That is the only choice consistent
    /// with the guarantee above: a caller invoking this method already
    /// holds `entryID` and goes on using it afterward, so honoring “this
    /// identity keeps addressing this same entry” means the entry it
    /// wasn’t referencing has to be the one that gives way, never the one
    /// it was.
    ///
    /// - Parameter entryID:    The identity of the entry to replace. An
    ///                         identity naming no entry is ignored.
    /// - Parameter tempo:      The new tempo for the entry.
    /// - Parameter extras:     The new optional extra data for the entry.
    ///                         Defaults to `nil`.
    ///
    /// - Returns:  A pair of `updated`, `true` if `entryID` identified an
    ///             entry and it was updated, `false` if `entryID` named no
    ///             entry and nothing happened — and `removedEntryID`, the
    ///             identity of the pre-existing entry dropped because the
    ///             edit collapsed into it (see above). `nil` if `updated`
    ///             is `false`, or if it is `true` but no such collision
    ///             occurred.
    @discardableResult
    public mutating func update(entryID: EntryID,
                                tempo: Tempo,
                                extras: Extras? = nil) -> (updated: Bool, removedEntryID: EntryID?) {
        guard let position = firstIndex(entryID: entryID)
        else { return (false, nil) }

        entries[position] = StoredEntry(entryID: entryID,
                                        scoreTime: entries[position].scoreTime,
                                        tempo: tempo,
                                        extras: extras)

        //
        // The edit may have turned this entry into an exact duplicate of another
        // one already at the same score time — see `insert(scoreTime:tempo:extras:)`
        // for why that combination carries no information beyond a single entry.
        // Drop the other one rather than leave the duplicate in place. `StoredEntry`'s
        // own `==` already excludes identity, so comparing whole entries is enough
        // to find one that only *differs* in which entry it is.
        //
        var removedEntryID: EntryID?

        if let duplicate = entries.indices.first(where: {
            entries[$0].entryID != entryID && entries[$0] == entries[position]
        }) {
            removedEntryID = entries[duplicate].entryID

            entries.remove(at: duplicate)
        }

        hasExtras = Self.hasExtras(in: entries)

        return (true, removedEntryID)
    }

    // MARK: Private Instance Methods

    @discardableResult
    private mutating func _insert(entryID: EntryID,
                                  scoreTime: ScoreTime,
                                  tempo: Tempo,
                                  extras: Extras?) -> (entryID: EntryID, inserted: Bool) {
        if let existing = firstIndex(scoreTime: scoreTime,
                                     tempo: tempo,
                                     extras: extras) {
            return (entries[existing].entryID, false)
        }

        entries.insert(StoredEntry(entryID: entryID,
                                   scoreTime: scoreTime,
                                   tempo: tempo,
                                   extras: extras),
                       at: insertionIndex(for: scoreTime))

        if extras != nil {
            hasExtras = true
        }

        return (entryID, true)
    }
}

// MARK: - Codable

extension TempoMap: Codable {

    // MARK: Public Initializers

    /// Creates a tempo map by decoding from the provided decoder.
    ///
    /// Entries that exactly duplicate one another — same score time, tempo, and
    /// extras — are collapsed, keeping the first occurrence, the same rule
    /// ``insert(scoreTime:tempo:extras:)`` applies to a live tempo map. This is
    /// needed here, not just belt-and-suspenders: a document saved before that dedup
    /// rule existed can have duplicates already baked into its encoded form, and
    /// decoding is the only place left to catch those.
    ///
    /// - Parameter decoder:    The decoder to read from.
    ///
    /// - Throws:   `DecodingError` if the encoded data is invalid or corrupted.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.defaultTempo = try container.decode(Tempo.self,
                                                 forKey: .defaultTempo)

        let decodedEntries = try container.decode([StoredEntry].self,
                                                  forKey: .entries)

        self.entries = Self.deduplicated(decodedEntries)
        self.hasExtras = Self.hasExtras(in: entries)
    }

    // MARK: Public Instance Methods

    /// Encodes this tempo map into the provided encoder.
    ///
    /// - Parameter encoder:    The encoder to write to.
    ///
    /// - Throws:   `EncodingError` if the value cannot be encoded.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        //
        // Maintain order:
        //
        try container.encode(entries,
                             forKey: .entries)

        try container.encode(defaultTempo,
                             forKey: .defaultTempo)
    }

    // MARK: Private Nested Types

    private enum CodingKeys: String, CodingKey {
        case defaultTempo
        case entries
    }
}

// MARK: - Equatable

extension TempoMap: Equatable {
}

// MARK: - RandomAccessCollection

extension TempoMap: RandomAccessCollection {

    // MARK: Public Instance Properties

    /// The position one past the last entry in this tempo map.
    public var endIndex: Index {
        Index(entries.endIndex)
    }

    /// The position of the first entry in this tempo map, or ``endIndex`` if this tempo map is
    /// empty.
    public var startIndex: Index {
        Index(entries.startIndex)
    }

    // MARK: Public Instance Subscripts

    /// Returns the entry at the given position.
    ///
    /// - Parameter position:   A valid position in this tempo map, other than ``endIndex``.
    ///
    /// - Returns:  The ``Entry`` at `position`.
    public subscript(position: Index) -> Entry {
        Entry(entries[position.offset])
    }

    // MARK: Public Instance Methods

    /// Returns the number of positions between two positions in this tempo map.
    ///
    /// - Parameter start:  A valid position in this tempo map.
    /// - Parameter end:    Another valid position in this tempo map.
    ///
    /// - Returns:  The distance from `start` to `end`, negative if `end` precedes `start`.
    public func distance(from start: Index,
                         to end: Index) -> Int {
        end.offset - start.offset
    }

    /// Returns a position offset by the given distance from the given position.
    ///
    /// - Parameter index:      A valid position in this tempo map.
    /// - Parameter distance:   The distance to offset `index` by.
    ///
    /// - Returns:  The position `distance` positions from `index`.
    public func index(_ index: Index,
                      offsetBy distance: Int) -> Index {
        Index(index.offset + distance)
    }

    /// Returns the position immediately after the given position.
    ///
    /// - Parameter index:  A valid position in this tempo map, other than ``endIndex``.
    ///
    /// - Returns:  The position after `index`.
    public func index(after index: Index) -> Index {
        Index(index.offset + 1)
    }

    /// Returns the position immediately before the given position.
    ///
    /// - Parameter index:  A valid position in this tempo map, other than ``startIndex``.
    ///
    /// - Returns:  The position before `index`.
    public func index(before index: Index) -> Index {
        Index(index.offset - 1)
    }
}

// MARK: - Sendable

extension TempoMap: Sendable {
}
