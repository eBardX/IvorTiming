// © 2025–2026 John Gary Pusey (see LICENSE.md)

// swiftlint:disable file_length

@testable import IvorTiming
import Testing
import XestiNumbers
import XestiTools

struct TempoMapTransformTests {
}

// MARK: -

extension TempoMapTransformTests {
    @Test
    func augment_anchorBeforeFirstEntry() throws {
        var map = TempoMap()

        map.insert(beatTime: 2, tempo: .default)
        map.insert(beatTime: 3, tempo: Tempo(120))

        try map.augment(by: 2, anchor: 1)

        #expect(map.map(\.beatTime) == [3, 5])
    }

    @Test
    func augment_emptyMapIsNoOp() throws {
        var map = TempoMap()

        try map.augment(by: Number(2))

        #expect(map.isEmpty)
    }

    @Test
    func augment_entryIDsRestrictsAffectedEntries() throws {
        var map = TempoMap()
        let t120 = Tempo(120)

        let entryID1 = map.insert(beatTime: 0, tempo: .default).entryID

        map.insert(beatTime: 4, tempo: t120)

        try map.augment(by: Number(2), entryIDs: [entryID1])

        var beatTimes: [BeatTime] = []

        for entry in map {
            beatTimes.append(entry.beatTime)
        }

        #expect(beatTimes.sorted() == [0, 4])
    }

    @Test
    func augment_factorOneIsNoOp() throws {
        var map = TempoMap()

        map.insert(beatTime: 1, tempo: .default)
        map.insert(beatTime: 3, tempo: Tempo(120))

        let original = map

        try map.augment(by: Number(1))

        #expect(map == original)
    }

    @Test
    func augment_failureLeavesMapUnchanged() {
        let beatTime = BeatTime(Number(1e10))
        var map = TempoMap()

        map.insert(beatTime: 1, tempo: Tempo(120))
        map.insert(beatTime: beatTime, tempo: .default)

        let original = map

        // The first entry can be augmented this far, but the second can’t.
        #expect(throws: TempoMap.Error.augmentFailure(beatTime)) {
            try map.augment(by: Number(1e300), anchor: 0)
        }

        #expect(map == original)
    }

    @Test
    func augment_invalidAnchorThrows() {
        var map = TempoMap()

        map.insert(beatTime: 2, tempo: .default)

        #expect(throws: TempoMap.Error.invalidAnchor) {
            try map.augment(by: Number(2), anchor: 3)
        }
    }

    @Test
    func augment_invalidFactor() {
        var map = TempoMap()

        for factor in [0, -2, frac(1, 2), .positiveInfinity] {
            #expect(throws: TempoMap.Error.invalidAugmentationFactor(factor)) {
                try map.augment(by: factor)
            }
        }
    }

    @Test
    func augment_keepsIdentityTempoAndExtras() throws {
        var map = TempoMap()

        let firstID = map.insert(beatTime: 2, tempo: Tempo(90), extras: extras()).entryID
        let lastID = map.insert(beatTime: 6, tempo: Tempo(120)).entryID

        try map.augment(by: 2)

        #expect(map.map(\.entryID) == [firstID, lastID])
        #expect(map.map(\.tempo) == [Tempo(90), Tempo(120)])
        #expect(map.map(\.extras) == [extras(), nil])
        #expect(map.hasExtras)
    }

    @Test
    func augment_nilAnchorWithEntryIDsUsesSelectedRange() throws {
        var map = TempoMap()
        let t120 = Tempo(120)
        let t140 = Tempo(140)

        map.insert(beatTime: 0, tempo: .default)

        let entryID10 = map.insert(beatTime: 10, tempo: t120).entryID
        let entryID14 = map.insert(beatTime: 14, tempo: t140).entryID

        try map.augment(by: Number(2), entryIDs: [entryID10, entryID14])

        var beatTime10: BeatTime?
        var beatTime14: BeatTime?

        for entry in map {
            if entry.entryID == entryID10 {
                beatTime10 = entry.beatTime
            }

            if entry.entryID == entryID14 {
                beatTime14 = entry.beatTime
            }
        }

        //
        // Anchored to the selected entries' own low bound (10), not the whole map's
        // (0), so the selected entry at 10 stays put while the one at 14 stretches
        // relative to it:
        //
        #expect(beatTime10 == 10)
        #expect(beatTime14 == 18)
    }

    @Test
    func augment_noSelectedEntriesIsNoOp() throws {
        var map = TempoMap()

        map.insert(beatTime: 1, tempo: .default)
        map.insert(beatTime: 3, tempo: Tempo(120))

        let original = map

        try map.augment(by: Number(2), entryIDs: [TempoMap.EntryID()])

        #expect(map == original)
    }

    @Test
    func augment_overflowThrows() {
        let beatTime = BeatTime(Number(1e10))
        var map = TempoMap()

        map.insert(beatTime: beatTime, tempo: .default)

        #expect(throws: TempoMap.Error.augmentFailure(beatTime)) {
            try map.augment(by: Number(1e300), anchor: 0)
        }
    }

    @Test
    func augment_resortsEntries() throws {
        var map = TempoMap()

        let firstID = map.insert(beatTime: 1, tempo: .default).entryID
        let middleID = map.insert(beatTime: 2, tempo: Tempo(90)).entryID
        let lastID = map.insert(beatTime: 3, tempo: Tempo(120)).entryID

        // The middle entry lands after the last one, which isn’t selected.
        try map.augment(by: 4, entryIDs: [firstID, middleID])

        #expect(map.map(\.beatTime) == [1, 3, 5])
        #expect(map.map(\.entryID) == [firstID, lastID, middleID])
    }

    @Test
    func augment_scalesBeatTimes() throws {
        var map = TempoMap()
        let t120 = Tempo(120)
        let t140 = Tempo(140)

        map.insert(beatTime: 1, tempo: t120)
        map.insert(beatTime: 3, tempo: t140)

        try map.augment(by: Number(2))

        var beatTimes: [BeatTime] = []

        for entry in map {
            beatTimes.append(entry.beatTime)
        }

        #expect(beatTimes.sorted() == [1, 5])
    }

    @Test
    func augment_validAnchorDoesNotThrow() throws {
        var map = TempoMap()

        map.insert(beatTime: 2, tempo: .default)

        try map.augment(by: Number(2), anchor: 2)

        var beatTimes: [BeatTime] = []

        for entry in map {
            beatTimes.append(entry.beatTime)
        }

        #expect(beatTimes == [2])
    }

    @Test
    func diminish_emptyMapIsNoOp() throws {
        var map = TempoMap()

        try map.diminish(by: Number(2))

        #expect(map.isEmpty)
    }

    @Test
    func diminish_entryIDsRestrictsAffectedEntries() throws {
        var map = TempoMap()

        let entryID2 = map.insert(beatTime: 2, tempo: .default).entryID
        let entryID8 = map.insert(beatTime: 8, tempo: Tempo(120)).entryID

        try map.diminish(by: Number(2), anchor: 0, entryIDs: [entryID8])

        let beatTimes = Dictionary(uniqueKeysWithValues: map.map { ($0.entryID, $0.beatTime) })

        #expect(beatTimes[entryID2] == 2)
        #expect(beatTimes[entryID8] == 4)
    }

    @Test
    func diminish_factorOneIsNoOp() throws {
        var map = TempoMap()

        map.insert(beatTime: 1, tempo: .default)
        map.insert(beatTime: 3, tempo: Tempo(120))

        let original = map

        try map.diminish(by: Number(1))

        #expect(map == original)
    }

    @Test
    func diminish_invalidAnchorThrows() {
        var map = TempoMap()

        map.insert(beatTime: 2, tempo: .default)

        #expect(throws: TempoMap.Error.invalidAnchor) {
            try map.diminish(by: Number(2), anchor: 3)
        }
    }

    @Test
    func diminish_invalidFactor() {
        var map = TempoMap()

        for factor in [0, -2, frac(1, 2), .positiveInfinity] {
            #expect(throws: TempoMap.Error.invalidDiminutionFactor(factor)) {
                try map.diminish(by: factor)
            }
        }
    }

    @Test
    func diminish_keepsIdentityTempoAndExtras() throws {
        var map = TempoMap()

        let firstID = map.insert(beatTime: 2, tempo: Tempo(90), extras: extras()).entryID
        let lastID = map.insert(beatTime: 6, tempo: Tempo(120)).entryID

        try map.diminish(by: 2)

        #expect(map.map(\.entryID) == [firstID, lastID])
        #expect(map.map(\.tempo) == [Tempo(90), Tempo(120)])
        #expect(map.map(\.extras) == [extras(), nil])
        #expect(map.hasExtras)
    }

    @Test
    func diminish_noSelectedEntriesIsNoOp() throws {
        var map = TempoMap()

        map.insert(beatTime: 1, tempo: .default)
        map.insert(beatTime: 3, tempo: Tempo(120))

        let original = map

        try map.diminish(by: Number(2), entryIDs: [TempoMap.EntryID()])

        #expect(map == original)
    }

    @Test
    func diminish_resortsEntries() throws {
        var map = TempoMap()

        let firstID = map.insert(beatTime: 1, tempo: .default).entryID
        let middleID = map.insert(beatTime: 5, tempo: Tempo(90)).entryID
        let lastID = map.insert(beatTime: 9, tempo: Tempo(120)).entryID

        // The last entry lands before the middle one, which isn’t selected.
        try map.diminish(by: 4, entryIDs: [firstID, lastID])

        #expect(map.map(\.beatTime) == [1, 3, 5])
        #expect(map.map(\.entryID) == [firstID, lastID, middleID])
    }

    @Test
    func diminish_scalesBeatTimes() throws {
        var map = TempoMap()
        let t120 = Tempo(120)
        let t140 = Tempo(140)

        map.insert(beatTime: 2, tempo: t120)
        map.insert(beatTime: 6, tempo: t140)

        try map.diminish(by: Number(2))

        var beatTimes: [BeatTime] = []

        for entry in map {
            beatTimes.append(entry.beatTime)
        }

        #expect(beatTimes.sorted() == [2, 4])
    }

    @Test
    func move_backwardPastZeroThrows() {
        var map = TempoMap()

        map.insert(beatTime: 1, tempo: .default)

        let directedDuration = DirectedDuration(duration: BeatDuration(2),
                                                direction: .backward)

        #expect(throws: TempoMap.Error.moveFailure(1)) {
            try map.move(by: directedDuration)
        }
    }

    @Test
    func move_emptyMapIsNoOp() throws {
        var map = TempoMap()

        try map.move(by: DirectedDuration(duration: BeatDuration(1),
                                          direction: .forward))

        #expect(map.isEmpty)
    }

    @Test
    func move_entryIDsRestrictsAffectedEntries() throws {
        var map = TempoMap()
        let t120 = Tempo(120)

        let entryID1 = map.insert(beatTime: 0, tempo: .default).entryID

        map.insert(beatTime: 4, tempo: t120)

        let directedDuration = try #require(BeatTime(0).duration(to: 2))

        try map.move(by: directedDuration, entryIDs: [entryID1])

        var beatTimes: [BeatTime] = []

        for entry in map {
            beatTimes.append(entry.beatTime)
        }

        #expect(beatTimes.sorted() == [2, 4])
    }

    @Test
    func move_keepsIdentityTempoAndExtras() throws {
        var map = TempoMap()

        let firstID = map.insert(beatTime: 2, tempo: Tempo(90), extras: extras()).entryID
        let lastID = map.insert(beatTime: 6, tempo: Tempo(120)).entryID

        try map.move(by: DirectedDuration(duration: BeatDuration(1),
                                          direction: .forward))

        #expect(map.map(\.entryID) == [firstID, lastID])
        #expect(map.map(\.tempo) == [Tempo(90), Tempo(120)])
        #expect(map.map(\.extras) == [extras(), nil])
        #expect(map.hasExtras)
    }

    @Test
    func move_resortsEntries() throws {
        var map = TempoMap()

        let firstID = map.insert(beatTime: 1, tempo: .default).entryID
        let lastID = map.insert(beatTime: 2, tempo: Tempo(120)).entryID

        try map.move(by: DirectedDuration(duration: BeatDuration(4),
                                          direction: .forward),
                     entryIDs: [firstID])

        #expect(map.map(\.beatTime) == [2, 5])
        #expect(map.map(\.entryID) == [lastID, firstID])
    }

    @Test
    func move_shiftsBeatTimes() throws {
        var map = TempoMap()

        map.insert(beatTime: 0, tempo: .default)

        let directedDuration = try #require(BeatTime(0).duration(to: 2))

        try map.move(by: directedDuration)

        var beatTimes: [BeatTime] = []

        for entry in map {
            beatTimes.append(entry.beatTime)
        }

        #expect(beatTimes == [2])
    }

    @Test
    func move_zeroDurationIsNoOp() throws {
        var map = TempoMap()

        map.insert(beatTime: 1, tempo: .default)

        let original = map

        try map.move(by: DirectedDuration(duration: .zero,
                                          direction: .same))

        #expect(map == original)
    }

    @Test
    func quantize_emptyMapIsNoOp() throws {
        var map = TempoMap()
        let quantizer = try BeatQuantizer(factors: [4])

        map.quantize(using: quantizer)

        #expect(map.isEmpty)
    }

    @Test
    func quantize_entryIDsRestrictsAffectedEntries() throws {
        var map = TempoMap()
        let t120 = Tempo(120)
        let t140 = Tempo(140)

        let entryID1 = map.insert(beatTime: BeatTime(0.49), tempo: t120).entryID
        let entryID2 = map.insert(beatTime: BeatTime(4.49), tempo: t140).entryID

        let quantizer = try BeatQuantizer(factors: [1])

        map.quantize(using: quantizer, entryIDs: [entryID1])

        var beatTimesByID: [TempoMap.EntryID: BeatTime] = [:]

        for entry in map {
            beatTimesByID[entry.entryID] = entry.beatTime
        }

        #expect(beatTimesByID[entryID1] == 0)
        #expect(beatTimesByID[entryID2] == BeatTime(4.49))
    }

    @Test
    func quantize_keepsIdentityTempoAndExtras() throws {
        var map = TempoMap()

        let firstID = map.insert(beatTime: 2, tempo: Tempo(90), extras: extras()).entryID
        let lastID = map.insert(beatTime: 6, tempo: Tempo(120)).entryID

        try map.quantize(using: BeatQuantizer(factors: [4]))

        #expect(map.map(\.entryID) == [firstID, lastID])
        #expect(map.map(\.tempo) == [Tempo(90), Tempo(120)])
        #expect(map.map(\.extras) == [extras(), nil])
        #expect(map.hasExtras)
    }

    @Test
    func quantize_resortsEntries() throws {
        var map = TempoMap()

        let firstID = map.insert(beatTime: beat(3, 5), tempo: .default).entryID
        let lastID = map.insert(beatTime: beat(4, 5), tempo: Tempo(120)).entryID

        // The first entry snaps forward, past the last one, which isn’t selected.
        try map.quantize(using: BeatQuantizer(factors: [1]),
                         entryIDs: [firstID])

        #expect(map.map(\.beatTime) == [beat(4, 5), 1])
        #expect(map.map(\.entryID) == [lastID, firstID])
    }

    @Test
    func quantize_snapsBeatTimesToGrid() throws {
        var map = TempoMap()
        let t120 = Tempo(120)
        let t140 = Tempo(140)

        map.insert(beatTime: BeatTime(0.49), tempo: t120)
        map.insert(beatTime: BeatTime(3.6), tempo: t140)

        let quantizer = try BeatQuantizer(factors: [1])

        map.quantize(using: quantizer)

        var beatTimes: [BeatTime] = []

        for entry in map {
            beatTimes.append(entry.beatTime)
        }

        #expect(beatTimes.sorted() == [0, 4])
    }

    @Test
    func replaceEntries_cutsRampsAtTheEnds() {
        var map = TempoMap()
        var other = TempoMap()

        map.insert(beatTime: 0, tempo: Tempo(60))
        map.insert(beatTime: 8, tempo: Tempo(120))
        other.insert(beatTime: 0, tempo: Tempo(100))
        other.insert(beatTime: 8, tempo: Tempo(200))

        let original = map

        map.replaceEntries(within: 2..<4, with: other)

        //
        // The first part of each cut ramp keeps its shape; what's left of it keeps its ends.
        //
        #expect(map[1] == original[1])
        #expect(map.filter { $0.beatTime == 2 }.map(\.tempo) == [original[2], other[2]])
        #expect(map.filter { $0.beatTime == 4 }.map(\.tempo) == [other[4], original[4]])
        #expect(map[8] == Tempo(120))
        #expect(map.count == 6)
    }

    @Test
    func replaceEntries_emptyMapGoesBackToItsDefault() {
        var map = TempoMap(defaultTempo: Tempo(72))
        var other = TempoMap()

        other.insert(beatTime: 0, tempo: Tempo(120))

        map.replaceEntries(within: 4..<8, with: other)

        #expect(map.map(\.beatTime) == [4, 4, 8, 8])
        #expect(map.map(\.tempo) == [Tempo(72), Tempo(120), Tempo(120), Tempo(72)])
        #expect(map[2] == Tempo(72))
        #expect(map[6] == Tempo(120))
        #expect(map[20] == Tempo(72))
    }

    @Test
    func replaceEntries_emptyOtherGivesItsDefault() {
        var map = TempoMap()

        map.insert(beatTime: 0, tempo: Tempo(120))

        map.replaceEntries(within: 4..<8, with: TempoMap(defaultTempo: Tempo(90)))

        #expect(map[3] == Tempo(120))
        #expect(map[4] == Tempo(90))
        #expect(map[7] == Tempo(90))
        #expect(map[8] == Tempo(120))
    }

    @Test
    func replaceEntries_emptyRangeIsNoOp() {
        var map = TempoMap()
        var other = TempoMap()

        map.insert(beatTime: 4, tempo: Tempo(60))
        other.insert(beatTime: 4, tempo: Tempo(120))

        let original = map

        map.replaceEntries(within: 4..<4, with: other)

        #expect(map == original)
    }

    @Test
    func replaceEntries_fromAnotherTime() {
        //
        // 8 to 12 of `other`, with a ramp under way at 8, lands earlier, at 1 to 5.
        //
        var map = TempoMap()
        var other = TempoMap()

        map.insert(beatTime: 0, tempo: Tempo(60))
        other.insert(beatTime: 6, tempo: Tempo(100))
        other.insert(beatTime: 10, tempo: Tempo(140))

        map.replaceEntries(within: 1..<5, with: other, from: 8)

        #expect(map.map(\.beatTime) == [0, 1, 1, 3, 5, 5])
        #expect(map.map(\.tempo) == [Tempo(60), Tempo(60), Tempo(110), Tempo(140), Tempo(140), Tempo(60)])
    }

    @Test
    func replaceEntries_fromZeroAddsNothingBefore() {
        var map = TempoMap()
        var other = TempoMap()

        map.insert(beatTime: 0, tempo: Tempo(60))
        other.insert(beatTime: 0, tempo: Tempo(120))

        map.replaceEntries(within: 0..<4, with: other)

        #expect(map.map(\.beatTime) == [0, 4, 4])
        #expect(map.map(\.tempo) == [Tempo(120), Tempo(120), Tempo(60)])
    }

    @Test
    func replaceEntries_fromZeroAlwaysStatesTheOpeningTempo() {
        var map = TempoMap()
        var other = TempoMap()
        var same = TempoMap()

        other.insert(beatTime: 0, tempo: Tempo(120))
        same.insert(beatTime: 8, tempo: Tempo(120))

        let original = same

        map.replaceEntries(within: 0..<4, with: other, from: 2)
        same.replaceEntries(within: 0..<4, with: other, from: 2)

        #expect(map.map(\.beatTime) == [0, 4, 4])
        #expect(map.map(\.tempo) == [Tempo(120), Tempo(120), Tempo(60)])
        #expect(same == original)
    }

    @Test
    func replaceEntries_keepsEntriesOutsideAndRenewsThoseInside() {
        let extras = Extras(elements: [Extra(name: "tag")])
        var map = TempoMap()
        var other = TempoMap()

        let beforeID = map.insert(beatTime: 0, tempo: Tempo(60), extras: extras).entryID

        map.insert(beatTime: 5, tempo: Tempo(66), extras: extras)

        let atEndID = map.insert(beatTime: 8, tempo: Tempo(72), extras: extras).entryID
        let otherID = other.insert(beatTime: 6, tempo: Tempo(120), extras: extras).entryID

        map.replaceEntries(within: 4..<8, with: other)

        let marked = map.filter { $0.extras != nil }

        #expect(map.hasExtras)
        #expect(marked.map(\.beatTime) == [0, 6, 8])
        #expect(marked[0].entryID == beforeID)
        #expect(marked[1].entryID != otherID)
        #expect(marked[1].extras == extras)
        #expect(marked[2].entryID == atEndID)
        #expect(map[8] == Tempo(72))
    }

    @Test
    func replaceEntries_removingTheOnlyExtrasClearsHasExtras() {
        var map = TempoMap()

        map.insert(beatTime: 5, tempo: Tempo(66), extras: Extras(elements: [Extra(name: "tag")]))
        map.replaceEntries(within: 4..<8, with: TempoMap())

        #expect(!map.hasExtras)
    }

    @Test
    func replaceEntries_sameMapAndTimeKeepsRampsWhole() {
        var map = TempoMap()

        map.insert(beatTime: 0, tempo: Tempo(60))
        map.insert(beatTime: 8, tempo: Tempo(120))

        let original = map

        map.replaceEntries(within: 2..<4, with: original)

        #expect(map == original)

        map.replaceEntries(within: 2..<4, with: original, from: 3)

        #expect(map != original)
    }

    @Test
    func replaceEntries_sameTempoAddsNothing() {
        var empty = TempoMap()
        var map = TempoMap()

        map.insert(beatTime: 0, tempo: Tempo(96))

        let original = map

        //
        // Starting from another time gets past the check for an equal map at the same time:
        //
        map.replaceEntries(within: 4..<8, with: original, from: 1)
        empty.replaceEntries(within: 4..<8, with: TempoMap(), from: 1)

        #expect(map == original)
        #expect(empty.isEmpty)
    }

    @Test
    func replaceEntries_stepsAtTheEnds() {
        //
        // A step in `other` at its start enters with its second tempo, and one at its end is left
        // with its first. A step in the map works the other way around.
        //
        var map = TempoMap()
        var other = TempoMap()

        for (beatTime, first, second) in [(4, 50, 55), (8, 60, 65)] as [(BeatTime, UInt, UInt)] {
            map.insert(beatTime: beatTime, tempo: Tempo(first))
            map.insert(beatTime: beatTime, tempo: Tempo(second))
            other.insert(beatTime: beatTime, tempo: Tempo(first + 100))
            other.insert(beatTime: beatTime, tempo: Tempo(second + 100))
        }

        map.replaceEntries(within: 4..<8, with: other)

        #expect(map.filter { $0.beatTime == 4 }.map(\.tempo) == [Tempo(50), Tempo(155)])
        #expect(map.filter { $0.beatTime == 8 }.map(\.tempo) == [Tempo(160), Tempo(60), Tempo(65)])
    }

    @Test
    func reverse_emptyMapIsNoOp() throws {
        var map = TempoMap()

        try map.reverse()

        #expect(map.isEmpty)
    }

    @Test
    func reverse_entryIDsSelectionIsSelfContained() throws {
        var map = TempoMap()
        let t120 = Tempo(120)
        let t140 = Tempo(140)

        map.insert(beatTime: 0, tempo: .default)

        let phraseID1 = map.insert(beatTime: 10, tempo: t120).entryID
        let phraseID2 = map.insert(beatTime: 12, tempo: t140).entryID

        map.insert(beatTime: 20, tempo: .default)

        try map.reverse(entryIDs: [phraseID1, phraseID2])

        var phraseBeatTimes: [BeatTime] = []

        for entry in map {
            if entry.entryID == phraseID1 || entry.entryID == phraseID2 {
                phraseBeatTimes.append(entry.beatTime)
            }
        }

        //
        // Mirrored around its own bounds (10...12), not the whole map's (0...20), so
        // the phrase lands back within its own span rather than somewhere else
        // entirely:
        //
        #expect(phraseBeatTimes.sorted() == [10, 12])

        var allBeatTimes: [BeatTime] = []

        for entry in map {
            allBeatTimes.append(entry.beatTime)
        }

        //
        // The entries outside the selection are untouched:
        //
        #expect(allBeatTimes.sorted() == [0, 10, 12, 20])
    }

    @Test
    func reverse_invalidAnchorThrows() throws {
        var map = TempoMap()
        let t120 = Tempo(120)

        map.insert(beatTime: 0, tempo: .default)
        map.insert(beatTime: 2, tempo: t120)

        #expect(throws: TempoMap.Error.invalidAnchor) {
            try map.reverse(within: BeatTime(1)...3)
        }
    }

    @Test
    func reverse_keepsIdentityTempoAndExtras() throws {
        var map = TempoMap()

        let firstID = map.insert(beatTime: 2, tempo: Tempo(90), extras: extras()).entryID
        let lastID = map.insert(beatTime: 6, tempo: Tempo(120)).entryID

        try map.reverse()

        #expect(map.map(\.entryID) == [lastID, firstID])
        #expect(map.map(\.tempo) == [Tempo(120), Tempo(90)])
        #expect(map.map(\.extras) == [nil, extras()])
        #expect(map.hasExtras)
    }

    @Test
    func reverse_mirrorsBeatTimes() throws {
        var map = TempoMap()
        let t120 = Tempo(120)

        map.insert(beatTime: 0, tempo: .default)
        map.insert(beatTime: 2, tempo: t120)

        try map.reverse()

        var beatTimes: [BeatTime] = []

        for entry in map {
            beatTimes.append(entry.beatTime)
        }

        #expect(beatTimes.sorted() == [0, 2])
    }

    @Test
    func reverse_noSelectedEntriesIsNoOp() throws {
        var map = TempoMap()

        map.insert(beatTime: 1, tempo: .default)
        map.insert(beatTime: 3, tempo: Tempo(120))

        let original = map

        try map.reverse(entryIDs: [TempoMap.EntryID()])

        #expect(map == original)
    }

    @Test
    func reverse_rampPlaysAsForwardRamp() throws {
        //
        // A reversed accelerando is a ritardando, played with the same curve as one written
        // forwards: 60→120 over 0–4, reversed, must read at every beat exactly like 120→60
        // over 0–4. It is deliberately *not* the original curve run backwards in time.
        //
        let t60 = Tempo(60)
        let t120 = Tempo(120)

        var reversed = TempoMap()

        reversed.insert(beatTime: 0, tempo: t60)
        reversed.insert(beatTime: 4, tempo: t120)

        try reversed.reverse()

        var forward = TempoMap()

        forward.insert(beatTime: 0, tempo: t120)
        forward.insert(beatTime: 4, tempo: t60)

        let beatTimes: [BeatTime] = [0, 1, 2, 3, 4]

        #expect(beatTimes.map { reversed[$0] } == beatTimes.map { forward[$0] })

        //
        // The ritardando eases in, as the accelerando did: 105 at beat 2, not the 75 that the
        // original curve run backwards would give.
        //
        #expect(reversed[2] == Tempo(105))
    }

    @Test
    func reverse_rangeWiderThanEntries() throws {
        var map = TempoMap()

        map.insert(beatTime: 2, tempo: Tempo(90))
        map.insert(beatTime: 3, tempo: Tempo(120))

        // Mirrored around the middle of the range, 5, not of the entries.
        try map.reverse(within: BeatTime(1)...9)

        #expect(map.map(\.beatTime) == [7, 8])
        #expect(map.map(\.tempo) == [Tempo(120), Tempo(90)])
    }

    @Test
    func reverse_stepPairReversesWithItsSegments() throws {
        //
        // A step is two entries at the same beat time: the old tempo, then the new
        // one (the last entry at a beat time wins). Reversing 60 for 0–4, 120 for
        // 4–8 must give 120 for 0–4, 60 for 4–8: the pair at 4 swaps order, and
        // both segments stay flat rather than turning into ramps.
        //
        let t60 = Tempo(60)
        let t120 = Tempo(120)

        var map = TempoMap()

        map.insert(beatTime: 0, tempo: t60)
        map.insert(beatTime: 4, tempo: t60)
        map.insert(beatTime: 4, tempo: t120)
        map.insert(beatTime: 8, tempo: t120)

        try map.reverse()

        var beatTimes: [BeatTime] = []
        var tempos: [Tempo] = []

        for entry in map {
            beatTimes.append(entry.beatTime)
            tempos.append(entry.tempo)
        }

        #expect(beatTimes == [0, 4, 4, 8])
        #expect(tempos == [t120, t120, t60, t60])
        #expect(map[2] == t120)
        #expect(map[4] == t60)
        #expect(map[6] == t60)
    }

    @Test
    func reverse_validAnchorDoesNotThrow() throws {
        var map = TempoMap()
        let t120 = Tempo(120)

        map.insert(beatTime: 0, tempo: .default)
        map.insert(beatTime: 2, tempo: t120)

        try map.reverse(within: BeatTime(0)...2)

        var beatTimes: [BeatTime] = []

        for entry in map {
            beatTimes.append(entry.beatTime)
        }

        #expect(beatTimes.sorted() == [0, 2])
    }

    @Test
    func scaleUnits_anchorAtZero() {
        var tmap = TempoMap()

        tmap.insert(beatTime: BeatTime(0), tempo: Tempo(240, unit: dur(1, 8)))
        tmap.insert(beatTime: BeatTime(1), tempo: Tempo(120, unit: dur(1, 8)))

        tmap.scaleUnits(by: 2, from: .zero)

        #expect(tmap.map(\.beatTime) == [BeatTime(0), BeatTime(1)])
        #expect(tmap.map(\.tempo) == [Tempo(240), Tempo(120)])
    }

    @Test
    func scaleUnits_anchorBeforeFirstEntry() {
        var tmap = TempoMap()

        tmap.insert(beatTime: BeatTime(2), tempo: Tempo(120))

        let before = TimeConverter(tempoMap: tmap)

        tmap.scaleUnits(by: 2, from: BeatTime(1))

        // The unscaled entry at the anchor keeps ♩ = 120 governing everything before it.
        #expect(tmap.map(\.beatTime) == [BeatTime(1), BeatTime(1), BeatTime(2)])
        #expect(tmap.map(\.tempo) == [Tempo(120), Tempo(120, unit: dur(1, 2)), Tempo(120, unit: dur(1, 2))])

        let after = TimeConverter(tempoMap: tmap)

        #expect(after.wallTime(at: beat(1, 2)) == before.wallTime(at: beat(1, 2)))
        #expect(after.wallTime(at: BeatTime(1)) == WallTime(2_000_000))
        #expect(after.wallTime(at: BeatTime(2)) == WallTime(3_000_000))
    }

    @Test
    func scaleUnits_anchorInsideRamp() {
        var tmap = TempoMap()

        tmap.insert(beatTime: BeatTime(0), tempo: Tempo(60))
        tmap.insert(beatTime: BeatTime(2), tempo: Tempo(120))

        let rampBefore = tmap[beat(1, 2)]
        let wallBefore = TimeConverter(tempoMap: tmap).wallTime(at: BeatTime(1))

        tmap.scaleUnits(by: 2, from: BeatTime(1))

        // Halfway through the ramp, the speed is ♩ = 75: kept, then stepped to 𝅗 = 75.
        #expect(tmap.map(\.beatTime) == [BeatTime(0), BeatTime(1), BeatTime(1), BeatTime(2)])
        #expect(tmap.map(\.tempo) == [Tempo(60), Tempo(75), Tempo(75, unit: dur(1, 2)), Tempo(120, unit: dur(1, 2))])

        // The first half of the ramp keeps its exact shape.
        #expect(tmap[beat(1, 2)] == rampBefore)

        let wallAfter = TimeConverter(tempoMap: tmap).wallTime(at: BeatTime(1))

        #expect(abs(wallAfter.doubleValue - wallBefore.doubleValue) < 0.000002)
    }

    @Test
    func scaleUnits_diminish() {
        var tmap = TempoMap()

        tmap.insert(beatTime: BeatTime(0), tempo: dottedQuarter(90))

        tmap.scaleUnits(by: frac(1, 3), from: .zero)

        #expect(tmap.map(\.tempo) == [Tempo(90, unit: dur(1, 8))])
    }

    @Test
    func scaleUnits_emptyMap() {
        var tmap = TempoMap()

        tmap.scaleUnits(by: 2, from: .zero)

        #expect(tmap.map(\.beatTime) == [BeatTime(0)])
        #expect(tmap.map(\.tempo) == [Tempo(60, unit: dur(1, 2))])
    }

    @Test
    func scaleUnits_emptyMap_anchorAfterZero() {
        var tmap = TempoMap(defaultTempo: Tempo(120))

        tmap.scaleUnits(by: 2, from: BeatTime(1))

        #expect(tmap.map(\.beatTime) == [BeatTime(1), BeatTime(1)])
        #expect(tmap.map(\.tempo) == [Tempo(120), Tempo(120, unit: dur(1, 2))])

        let tconv = TimeConverter(tempoMap: tmap)

        #expect(tconv.wallTime(at: BeatTime(1)) == WallTime(2_000_000))
        #expect(tconv.wallTime(at: BeatTime(3)) == WallTime(4_000_000))
    }

    @Test
    func scaleUnits_entryAtAnchor() {
        var tmap = TempoMap()

        tmap.insert(beatTime: BeatTime(0), tempo: Tempo(60))

        let (entryID, _) = tmap.insert(beatTime: BeatTime(1), tempo: Tempo(60), extras: extras())

        tmap.scaleUnits(by: 2, from: BeatTime(1))

        // Without the unscaled copy, [0, 1) would ramp from 15 to 30 whole notes per minute.
        #expect(tmap.map(\.beatTime) == [BeatTime(0), BeatTime(1), BeatTime(1)])
        #expect(tmap.map(\.tempo) == [Tempo(60), Tempo(60), Tempo(60, unit: dur(1, 2))])
        #expect(tmap[beat(1, 2)] == Tempo(60))

        // The original entry keeps its identity and extras; the inserted copy has none.
        let scaled = tmap[tmap.index(tmap.startIndex, offsetBy: 2)]

        #expect(scaled.entryID == entryID)
        #expect(scaled.extras == extras())
        #expect(tmap[tmap.index(after: tmap.startIndex)].extras == nil)
    }

    @Test
    func scaleUnits_factorOneIsNoOp() {
        var tmap = TempoMap()

        tmap.insert(beatTime: BeatTime(1), tempo: Tempo(60))

        let original = tmap

        tmap.scaleUnits(by: 1, from: beat(1, 2))

        #expect(tmap == original)
    }

    @Test
    func scaleUnits_invalidFactor_traps() async {
        await #expect(processExitsWith: .failure) {
            var map = TempoMap()

            map.scaleUnits(by: 0, from: 0)
        }
    }

    @Test
    func scaleUnits_keepsSoundAfterAugment() throws {
        var tmap = TempoMap()

        tmap.insert(beatTime: BeatTime(0), tempo: Tempo(240, unit: dur(1, 8)))
        tmap.insert(beatTime: beat(3, 8), tempo: Tempo(120, unit: dur(1, 8)))

        let before = TimeConverter(tempoMap: tmap)

        try tmap.augment(by: 2, anchor: .zero)
        tmap.scaleUnits(by: 2, from: .zero)

        let after = TimeConverter(tempoMap: tmap)

        // 3/8 at ♪ = 240, × 2 → 3/4 at ♩ = 240.
        #expect(tmap.first?.tempo == Tempo(240))
        #expect(abs(after.wallTime(at: beat(3, 4)).doubleValue - before.wallTime(at: beat(3, 8)).doubleValue) < 0.000002)
        #expect(abs(after.wallTime(at: beat(3, 2)).doubleValue - before.wallTime(at: beat(3, 4)).doubleValue) < 0.000002)
    }
}

// swiftlint:enable file_length
