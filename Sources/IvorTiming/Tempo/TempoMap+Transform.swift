// © 2025–2026 John Gary Pusey (see LICENSE.md)

public import XestiNumbers

extension TempoMap {

    // MARK: Public Instance Methods

    /// Augments entry score times by a rational factor.
    ///
    /// - Parameter factor:     A rational number ≥ 1 by which to stretch the selected entry score
    ///                         times.
    /// - Parameter anchor:     The low score-time bound to stretch score times relative to. `nil`
    ///                         resolves to the score time of the first entry in the map, or —
    ///                         when `entryIDs` is non-`nil` — of the first selected entry.
    /// - Parameter entryIDs:   The identities of the entries to augment, or `nil` to augment every
    ///                         entry in the map.
    ///
    /// - Throws:   ``TempoMap/Error/invalidAugmentationFactor(_:)`` if `factor` is not a rational
    ///             number ≥ 1; ``TempoMap/Error/invalidAnchor`` if `anchor` is later than the low
    ///             bound of the entries being augmented; otherwise,
    ///             ``TempoMap/Error/augmentFailure(_:)`` if an entry cannot be augmented.
    public mutating func augment(by factor: Number,
                                 anchor: ScoreTime? = nil,
                                 entryIDs: Set<EntryID>? = nil) throws(Error) {
        guard factor.isRational,
              factor >= 1
        else { throw Error.invalidAugmentationFactor(factor) }

        guard !entries.isEmpty,
              factor > 1
        else { return }

        guard let selectedRange = _selectedScoreTimeRange(entryIDs: entryIDs)
        else { return }

        let loScoreTime = try _resolvedLowerBound(anchor, containing: selectedRange)

        var newEntries = entries

        for (idx, entry) in entries.enumerated() {
            guard entryIDs?.contains(entry.entryID) ?? true
            else { continue }

            guard let result = loScoreTime.duration(to: entry.scoreTime),
                  let duration = result.duration.multiplied(by: factor),
                  let newScoreTime = loScoreTime.moved(by: DirectedDuration(duration: duration,
                                                                            direction: result.direction))
            else { throw Error.augmentFailure(entry.scoreTime) }

            newEntries[idx] = StoredEntry(entryID: entry.entryID,
                                          scoreTime: newScoreTime,
                                          tempo: entry.tempo,
                                          extras: entry.extras)
        }

        newEntries.sort()

        entries = newEntries
    }

    /// Diminishes entry score times by a rational factor.
    ///
    /// - Parameter factor:     A rational number ≥ 1 by which to compress the selected entry score
    ///                         times.
    /// - Parameter anchor:     The low score-time bound to compress score times relative to. `nil`
    ///                         resolves to the score time of the first entry in the map, or —
    ///                         when `entryIDs` is non-`nil` — of the first selected entry.
    /// - Parameter entryIDs:   The identities of the entries to diminish, or `nil` to diminish
    ///                         every entry in the map.
    ///
    /// - Throws:   ``TempoMap/Error/invalidDiminutionFactor(_:)`` if `factor` is not a rational
    ///             number ≥ 1; ``TempoMap/Error/invalidAnchor`` if `anchor` is later than the low
    ///             bound of the entries being diminished; otherwise,
    ///             ``TempoMap/Error/diminishFailure(_:)`` if an entry cannot be diminished.
    public mutating func diminish(by factor: Number,
                                  anchor: ScoreTime? = nil,
                                  entryIDs: Set<EntryID>? = nil) throws(Error) {
        guard factor.isRational,
              factor >= 1
        else { throw Error.invalidDiminutionFactor(factor) }

        guard !entries.isEmpty,
              factor > 1
        else { return }

        guard let selectedRange = _selectedScoreTimeRange(entryIDs: entryIDs)
        else { return }

        let loScoreTime = try _resolvedLowerBound(anchor, containing: selectedRange)

        var newEntries = entries

        for (idx, entry) in entries.enumerated() {
            guard entryIDs?.contains(entry.entryID) ?? true
            else { continue }

            guard let result = loScoreTime.duration(to: entry.scoreTime),
                  let duration = result.duration.divided(by: factor),
                  let newScoreTime = loScoreTime.moved(by: DirectedDuration(duration: duration,
                                                                            direction: result.direction))
            else { throw Error.diminishFailure(entry.scoreTime) }

            newEntries[idx] = StoredEntry(entryID: entry.entryID,
                                          scoreTime: newScoreTime,
                                          tempo: entry.tempo,
                                          extras: entry.extras)
        }

        newEntries.sort()

        entries = newEntries
    }

    /// Moves entry score times by a directed duration.
    ///
    /// - Parameter directedDuration:   The directed duration by which to move the selected entry
    ///                                 score times.
    /// - Parameter entryIDs:           The identities of the entries to move, or `nil` to move
    ///                                 every entry in the map.
    ///
    /// - Throws:   ``TempoMap/Error/moveFailure(_:)`` if an entry cannot be moved.
    public mutating func move(by directedDuration: DirectedDuration<ScoreDuration>,
                              entryIDs: Set<EntryID>? = nil) throws(Error) {
        guard !entries.isEmpty,
              !directedDuration.duration.isZero
        else { return }

        var newEntries = entries

        for (idx, entry) in entries.enumerated() {
            guard entryIDs?.contains(entry.entryID) ?? true
            else { continue }

            guard let newScoreTime = entry.scoreTime.moved(by: directedDuration)
            else { throw Error.moveFailure(entry.scoreTime) }

            newEntries[idx] = StoredEntry(entryID: entry.entryID,
                                          scoreTime: newScoreTime,
                                          tempo: entry.tempo,
                                          extras: entry.extras)
        }

        newEntries.sort()

        entries = newEntries
    }

    /// Quantizes entry score times to the nearest grid point defined by `quantizer`.
    ///
    /// Unlike `augment`/`diminish`/`move`/`reverse`, this never throws — an already-built
    /// ``ScoreQuantizer`` has already had its factors validated, so there is nothing left for
    /// this call to fail on, and snapping an entry to a grid point can never overflow the way a
    /// relative move can.
    ///
    /// - Parameter quantizer:   The quantizer whose grid to snap entry score times to.
    /// - Parameter entryIDs:    The identities of the entries to quantize, or `nil` to quantize
    ///                          every entry in the map.
    public mutating func quantize(using quantizer: ScoreQuantizer,
                                  entryIDs: Set<EntryID>? = nil) {
        guard !entries.isEmpty
        else { return }

        for (idx, entry) in entries.enumerated() {
            guard entryIDs?.contains(entry.entryID) ?? true
            else { continue }

            entries[idx] = StoredEntry(entryID: entry.entryID,
                                       scoreTime: quantizer.quantize(entry.scoreTime),
                                       tempo: entry.tempo,
                                       extras: entry.extras)
        }

        entries.sort()
    }

    /// Replaces this tempo map’s entries within a score-time range with another map’s, so that the
    /// range has the other map’s tempos and everything outside it keeps its own.
    ///
    /// The range takes the tempos `other` has over a stretch of the same length that begins at
    /// `start`, including any in effect there from an earlier entry or from its
    /// ``defaultTempo``. Entries of `other` within that stretch keep their extras, and get new
    /// identities. Entries of this map outside the range, including at its end, keep their
    /// identities and extras.
    ///
    /// So that no ramp crosses into or out of the range, an entry holding the tempo being left is
    /// added at each end of the range, just before the one holding the tempo being entered, and
    /// the speed steps there. Added entries carry no extras, and any that would change nothing
    /// are left out. Nothing is added before an entry at zero, where there’s no earlier tempo.
    /// A range from zero that changes anything always has an entry there, so that the opening
    /// tempo is stated and not only implied by the next entry.
    ///
    /// A ramp cut short keeps the exact shape of its first part. The rest of a ramp already under
    /// way, in `other` at `start` or in this map at the end of the range, becomes a fresh ease-in
    /// from the speed there to the ramp’s end, which is close to the original but not identical.
    ///
    /// Replacing tempos with the same ones, from an equal map at the same time, changes nothing.
    ///
    /// - Parameter range:  The score times whose tempos are replaced. An empty range changes
    ///                     nothing.
    /// - Parameter other:  The tempo map whose tempos take their place.
    /// - Parameter start:  The score time in `other` that lands on the start of `range`. `nil`
    ///                     resolves to the start of `range` itself.
    public mutating func replaceEntries(within range: Range<ScoreTime>,
                                        with other: Self,
                                        from start: ScoreTime? = nil) {
        let lower = range.lowerBound
        let upper = range.upperBound
        let otherLower = start ?? lower

        guard !range.isEmpty,
              otherLower != lower || other != self
        else { return }

        let otherUpper = otherLower + (upper - lower)

        var added: [EntryID] = []
        var newEntries = entries.filter { $0.scoreTime < lower }

        func add(_ tempo: Tempo,
                 at scoreTime: ScoreTime) {
            let entry = StoredEntry(scoreTime: scoreTime,
                                    tempo: tempo,
                                    extras: nil)

            added.append(entry.entryID)
            newEntries.append(entry)
        }

        if lower != .zero {
            add(_arrivingTempo(at: lower), at: lower)
        }

        //
        // Of several entries of `other` at its start, only the last is in effect from there on.
        //
        if let entry = other.entries.last(where: { $0.scoreTime == otherLower }) {
            newEntries.append(StoredEntry(scoreTime: lower,
                                          tempo: entry.tempo,
                                          extras: entry.extras))
        } else {
            add(other[otherLower], at: lower)
        }

        for entry in other.entries where entry.scoreTime > otherLower && entry.scoreTime < otherUpper {
            newEntries.append(StoredEntry(scoreTime: lower + (entry.scoreTime - otherLower),
                                          tempo: entry.tempo,
                                          extras: entry.extras))
        }

        add(other._arrivingTempo(at: otherUpper), at: upper)

        if !entries.contains(where: { $0.scoreTime == upper }) {
            add(self[upper], at: upper)
        }

        newEntries += entries.filter { $0.scoreTime >= upper }

        for entryID in added {
            if let index = newEntries.firstIndex(where: { $0.entryID == entryID }),
               _isRedundant(index, in: newEntries) {
                newEntries.remove(at: index)
            }
        }

        if lower == .zero,
           newEntries != entries,
           newEntries.first?.scoreTime != .zero {
            newEntries.insert(StoredEntry(scoreTime: .zero,
                                          tempo: other[otherLower],
                                          extras: nil),
                              at: 0)
        }

        entries = newEntries
        hasExtras = Self.hasExtras(in: newEntries)
    }

    /// Reverses the order of entries within a score-time range.
    ///
    /// Each entry’s score time is mirrored within the range, and entries that share a score time
    /// swap order, so a step keeps its flat segments on either side.
    ///
    /// A ramp is reversed by its endpoints only. Its curve isn’t flipped: the reversed ramp is
    /// interpolated just as a ramp written in that direction would be. That’s how a performer
    /// reads a score played backwards. An accelerando from 60 to 120 becomes a ritardando from
    /// 120 to 60, played as any ritardando from 120 to 60 is played, not as the accelerando run
    /// backwards in time.
    ///
    /// - Parameter scoreTimeRange:  The score-time range to mirror entry score times around. `nil`
    ///                              resolves to the map’s own score-time range, or — when
    ///                              `entryIDs` is non-`nil` — the selected entries’ own range.
    /// - Parameter entryIDs:        The identities of the entries to reverse, or `nil` to reverse
    ///                              every entry in the map.
    ///
    /// - Throws:   ``TempoMap/Error/invalidAnchor`` if `scoreTimeRange` does not contain the
    ///             score-time range of the entries being reversed; otherwise,
    ///             ``TempoMap/Error/reverseFailure(_:)`` if an entry cannot be reversed.
    public mutating func reverse(within scoreTimeRange: ClosedRange<ScoreTime>? = nil,
                                 entryIDs: Set<EntryID>? = nil) throws(Error) {
        guard !entries.isEmpty
        else { return }

        guard let selectedRange = _selectedScoreTimeRange(entryIDs: entryIDs)
        else { return }

        let anchorRange = try _resolvedRange(scoreTimeRange, containing: selectedRange)
        let hiScoreTime = anchorRange.upperBound
        let loScoreTime = anchorRange.lowerBound

        var newEntries = entries

        for (idx, entry) in entries.enumerated() {
            guard entryIDs?.contains(entry.entryID) ?? true
            else { continue }

            guard let dirDur = entry.scoreTime.duration(to: hiScoreTime),
                  let newScoreTime = loScoreTime.moved(by: dirDur)
            else { throw Error.reverseFailure(entry.scoreTime) }

            newEntries[idx] = StoredEntry(entryID: entry.entryID,
                                          scoreTime: newScoreTime,
                                          tempo: entry.tempo,
                                          extras: entry.extras)
        }

        //
        // Mirroring reverses the selected entries' order in score time, so reverse their order in the
        // array too. Entries that share a score time (a step: the old value, then the new) must swap
        // as well, or the step comes out backwards. The stable sort then merges them back in
        // among any unselected entries.
        //
        let selectedIndices = entries.indices.filter { entryIDs?.contains(entries[$0].entryID) ?? true }
        let reversedEntries = selectedIndices.reversed().map { newEntries[$0] }

        for (idx, entry) in zip(selectedIndices, reversedEntries) {
            newEntries[idx] = entry
        }

        newEntries.sort()

        entries = newEntries
    }

    /// Multiplies the unit of every tempo from a score time onward by a factor, keeping each rate.
    ///
    /// Use this after augmenting or diminishing the music from `anchor` by `factor`, to keep its
    /// sound: each tempo keeps its rate, and its speed in whole notes per minute scales with the
    /// music. For example, ♪ = 240 becomes ♩ = 240 when the music is augmented by 2.
    ///
    /// Nothing before `anchor` changes speed. Unless `anchor` is zero, an unscaled entry is first
    /// inserted at `anchor`, holding the tempo the music reaches there (the end of any ramp that
    /// runs into it). It comes before any entry already at `anchor`, so the speed steps there.
    /// Then every other entry at or after `anchor` has its unit scaled. If no entry was at
    /// `anchor`, a scaled entry holding the tempo in effect there is inserted as well. That
    /// includes ``defaultTempo``, when this tempo map is empty.
    ///
    /// Inserting an entry inside a ramp splits it. The first part keeps its exact shape; the
    /// second becomes a fresh ease-in from the speed at `anchor` to the ramp’s end, which is
    /// close to the original but not identical.
    ///
    /// - Parameter factor:   The factor to multiply each unit by.
    /// - Parameter anchor:   The score time from which units are scaled.
    ///
    /// - Precondition: `factor` is a positive rational number.
    public mutating func scaleUnits(by factor: Number,
                                    from anchor: ScoreTime) {
        precondition(factor.isRational && factor.isPositive,
                     "Invalid unit scaling factor: \(factor)")

        guard factor != 1
        else { return }

        let firstIndex = entries.firstIndex { $0.scoreTime >= anchor } ?? entries.endIndex
        let hasEntryAtAnchor = firstIndex < entries.endIndex && entries[firstIndex].scoreTime == anchor
        let arrivingTempo = hasEntryAtAnchor ? entries[firstIndex].tempo : self[anchor]

        var scaledEntries = Array(entries[..<firstIndex])

        if anchor != .zero {
            scaledEntries.append(StoredEntry(scoreTime: anchor,
                                             tempo: arrivingTempo,
                                             extras: nil))
        }

        if !hasEntryAtAnchor {
            scaledEntries.append(StoredEntry(scoreTime: anchor,
                                             tempo: _scaled(arrivingTempo, by: factor),
                                             extras: nil))
        }

        for entry in entries[firstIndex...] {
            scaledEntries.append(StoredEntry(entryID: entry.entryID,
                                             scoreTime: entry.scoreTime,
                                             tempo: _scaled(entry.tempo, by: factor),
                                             extras: entry.extras))
        }

        entries = scaledEntries
    }

    // MARK: Private Instance Methods

    //
    // The tempo the music reaches at `scoreTime`: the end of any ramp that runs into it, which is
    // the first of several entries there, where the subscript gives the last.
    //
    private func _arrivingTempo(at scoreTime: ScoreTime) -> Tempo {
        entries.first { $0.scoreTime == scoreTime }?.tempo ?? self[scoreTime]
    }

    //
    // Whether `entries`, as this map's, would give the same tempos everywhere without the one at
    // `index`: it repeats a neighbor at the same score time, or the tempo is flat on both sides of
    // it. Before the first entry the tempo is the first entry's, and after the last it's the
    // last's.
    //
    private func _isRedundant(_ index: Int,
                              in entries: [StoredEntry]) -> Bool {
        let entry = entries[index]
        let previous = index > 0 ? entries[index - 1] : nil
        let next = index + 1 < entries.count ? entries[index + 1] : nil
        let matchesPrevious = previous?.tempo == entry.tempo
        let matchesNext = next?.tempo == entry.tempo

        if matchesPrevious && previous?.scoreTime == entry.scoreTime
           || matchesNext && next?.scoreTime == entry.scoreTime {
            return true
        }

        switch (previous, next) {
        case (nil, nil):
            return entry.tempo == defaultTempo

        case (nil, _):
            return matchesNext

        case (_, nil):
            return matchesPrevious

        default:
            return matchesPrevious && matchesNext
        }
    }

    //
    // `nil` resolves to `containing` (the selected entries’ own range) — safe by construction,
    // since it's derived from the very entries being operated on. A caller-supplied anchor must be
    // no later than that range's low bound, or the stretch it pivots would be applied against
    // entries it doesn't actually bound.
    //
    private func _resolvedLowerBound(_ anchor: ScoreTime?,
                                     containing selectedRange: ClosedRange<ScoreTime>) throws(Error) -> ScoreTime {
        guard let anchor
        else { return selectedRange.lowerBound }

        guard anchor <= selectedRange.lowerBound
        else { throw Error.invalidAnchor }

        return anchor
    }

    //
    // `nil` resolves to `selectedRange` — safe by construction, since it's derived from the very
    // entries being operated on. A caller-supplied range must fully contain `selectedRange`, or
    // the mirror it pivots around would reflect entries it doesn't actually bound.
    //
    private func _resolvedRange(_ anchorRange: ClosedRange<ScoreTime>?,
                                containing selectedRange: ClosedRange<ScoreTime>) throws(Error) -> ClosedRange<ScoreTime> {
        guard let anchorRange
        else { return selectedRange }

        guard anchorRange.lowerBound <= selectedRange.lowerBound,
              anchorRange.upperBound >= selectedRange.upperBound
        else { throw Error.invalidAnchor }

        return anchorRange
    }

    private func _scaled(_ tempo: Tempo,
                         by factor: Number) -> Tempo {
        guard let scaled = tempo.scaled(unitBy: factor)
        else { preconditionFailure("Unable to scale tempo unit: \(tempo) by \(factor)") }

        return scaled
    }

    //
    // `entries` is always kept sorted by score time, so the first and last elements of any
    // (order-preserving) subsequence of it bound that subsequence's score-time range.
    //
    private func _selectedScoreTimeRange(entryIDs: Set<EntryID>?) -> ClosedRange<ScoreTime>? {
        let selected = entryIDs.map { ids in entries.filter { ids.contains($0.entryID) } } ?? entries

        guard let first = selected.first,
              let last = selected.last
        else { return nil }

        return first.scoreTime...last.scoreTime
    }
}
