// © 2025–2026 John Gary Pusey (see LICENSE.md)

// swiftlint:disable file_length

import Foundation
@testable import IvorTiming
import Testing
import XestiNumbers
import XestiTools

struct TempoMapTests {
}

// MARK: -

extension TempoMapTests {
    @Test
    func codable() throws {
        let t120 = Tempo(120)
        var original = TempoMap()

        original.insert(scoreTime: ScoreTime(1), tempo: t120)

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(TempoMap.self, from: data)

        #expect(decoded[ScoreTime(1)] == t120)
        #expect(decoded.defaultTempo == original.defaultTempo)
    }

    @Test
    func codable_decodeDeduplicatesLegacyDuplicates() throws {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        // Simulates a document saved before `insert`'s dedup rule existed: nothing
        // about `Codable` itself enforces uniqueness, so two exact-duplicate entries
        // can land in `entries` directly, bypassing `insert`'s own guard.
        tmap.entries = [TempoMap.StoredEntry(scoreTime: ScoreTime(1), tempo: t120, extras: nil),
                        TempoMap.StoredEntry(scoreTime: ScoreTime(1), tempo: t120, extras: nil)]

        let data = try JSONEncoder().encode(tmap)
        let decoded = try JSONDecoder().decode(TempoMap.self, from: data)
        var count = 0

        for _ in decoded {
            count += 1
        }

        #expect(count == 1)
    }

    @Test
    func codable_keepsExtras() throws {
        var original = TempoMap(defaultTempo: Tempo(72))

        original.insert(scoreTime: 1, tempo: Tempo(120), extras: extras())
        original.insert(scoreTime: 2, tempo: Tempo(90))

        let decoded = try codingRoundTrip(original)

        #expect(decoded == original)
        #expect(decoded.map(\.extras) == [extras(), nil])
        #expect(decoded.hasExtras)
    }

    @Test
    func codable_renewsIdentities() throws {
        var original = TempoMap()

        let entryID = original.insert(scoreTime: 1, tempo: Tempo(120)).entryID
        let decoded = try codingRoundTrip(original)

        #expect(decoded.count == 1)
        #expect(decoded.first?.entryID != entryID)
    }

    @Test
    func collection_empty() {
        let map = TempoMap()

        #expect(map.isEmpty)
        #expect(map.startIndex == map.endIndex)
        #expect(map.first == nil)
        #expect(map.last == nil)
    }

    @Test
    func collection_iteratesEntriesInTimeOrder() {
        let t120 = Tempo(120)
        let t90  = Tempo(90)
        var map = TempoMap()

        let later = map.insert(scoreTime: 2,
                               tempo: t120)
        let earlier = map.insert(scoreTime: 1,
                                 tempo: t90)

        #expect(map.count == 2)
        #expect(map.map(\.entryID) == [earlier.entryID, later.entryID])
        #expect(map.map(\.scoreTime) == [1, 2])
        #expect(map.first?.tempo == t90)
        #expect(map[map.index(after: map.startIndex)].tempo == t120)
        #expect(map.index(map.startIndex, offsetBy: 2) == map.endIndex)
        #expect(map.distance(from: map.endIndex, to: map.startIndex) == -2)
        #expect(map.index(before: map.endIndex) == map.index(after: map.startIndex))
    }

    @Test
    func defaultTempo() {
        let tmap = TempoMap()

        #expect(tmap.defaultTempo == .default)
    }

    @Test
    func defaultTempo_override() {
        let t90  = Tempo(90)
        let tmap = TempoMap(defaultTempo: t90)

        #expect(tmap.defaultTempo == t90)
    }

    @Test
    func equality() {
        let t120 = Tempo(120)
        let t90  = Tempo(90)
        var tmap1 = TempoMap()
        var tmap2 = TempoMap()
        var tmap3 = TempoMap()
        var tmap4 = TempoMap(defaultTempo: t90)

        tmap1.insert(scoreTime: ScoreTime(1), tempo: t120)
        tmap2.insert(scoreTime: ScoreTime(1), tempo: t120)
        tmap3.insert(scoreTime: ScoreTime(1), tempo: t90)
        tmap4.insert(scoreTime: ScoreTime(1), tempo: t120)

        #expect(tmap1 == tmap2)
        #expect(tmap1 != tmap3)
        #expect(tmap1 != tmap4)
    }

    @Test
    func forEach() {
        let t120 = Tempo(120)
        let t90  = Tempo(90)
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)
        tmap.insert(scoreTime: ScoreTime(2), tempo: t90)

        var visited: [(ScoreTime, Tempo)] = []
        var ids: [TempoMap.EntryID] = []

        for entry in tmap {
            ids.append(entry.entryID)
            visited.append((entry.scoreTime, entry.tempo))
        }

        #expect(visited.count == 2)
        #expect(visited[0].0 == ScoreTime(1))
        #expect(visited[0].1 == t120)
        #expect(visited[1].0 == ScoreTime(2))
        #expect(visited[1].1 == t90)
        #expect(Set(ids).count == 2)
    }

    @Test
    func hasExtras() {
        let t120   = Tempo(120)
        let extras = Extras(elements: [Extra(name: "tag")])
        var with = TempoMap()
        var without = TempoMap()

        with.insert(scoreTime: ScoreTime(1), tempo: t120, extras: extras)
        without.insert(scoreTime: ScoreTime(1), tempo: t120)

        #expect(with.hasExtras)
        #expect(!without.hasExtras)
    }

    @Test
    func hasExtras_updatedOnRemove() {
        let t120   = Tempo(120)
        let extras = Extras(elements: [Extra(name: "tag")])
        var tmap = TempoMap()

        let inserted = tmap.insert(scoreTime: ScoreTime(1), tempo: t120, extras: extras)

        tmap.remove(entryID: inserted.entryID)

        #expect(!tmap.hasExtras)
    }

    @Test
    func hasExtras_updatedOnUpdate() {
        var tmap = TempoMap()

        let inserted = tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(120))

        tmap.update(entryID: inserted.entryID, tempo: Tempo(120), extras: extras())

        #expect(tmap.hasExtras)

        tmap.update(entryID: inserted.entryID, tempo: Tempo(120))

        #expect(!tmap.hasExtras)
    }

    @Test
    func insert_duplicate() {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        let first = tmap.insert(scoreTime: ScoreTime(1), tempo: t120)
        let second = tmap.insert(scoreTime: ScoreTime(1), tempo: t120)

        #expect(first.inserted)
        #expect(!second.inserted)
        #expect(second.entryID == first.entryID)
    }

    @Test
    func insert_new() {
        let t120 = Tempo(120)
        let t90  = Tempo(90)
        var tmap = TempoMap()

        let first = tmap.insert(scoreTime: ScoreTime(1), tempo: t120)
        let second = tmap.insert(scoreTime: ScoreTime(2), tempo: t90)

        #expect(first.inserted)
        #expect(second.inserted)
        #expect(second.entryID != first.entryID)
    }

    @Test
    func insert_sameScoreTime_makesStep() {
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(0), tempo: Tempo(60))
        tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(60))
        tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(120))

        // The tempo is flat right up to the step, and the last entry there takes effect at it.
        #expect(tmap.map(\.tempo) == [Tempo(60), Tempo(60), Tempo(120)])
        #expect(tmap[scoreTime(99, 100)] == Tempo(60))
        #expect(tmap[ScoreTime(1)] == Tempo(120))
    }

    @Test
    func isEmpty() {
        var tmap = TempoMap()

        #expect(tmap.isEmpty)

        tmap.insert(scoreTime: .zero,
                    tempo: .default)

        #expect(!tmap.isEmpty)
    }

    @Test
    func last_empty() {
        #expect(TempoMap().last == nil)
    }

    @Test
    func last_returnsLastEntryInScoreTimeOrder() throws {
        let t120   = Tempo(120)
        let t90    = Tempo(90)
        let extras = Extras(elements: [Extra(name: "tag")])
        var tmap = TempoMap()

        let later = tmap.insert(scoreTime: ScoreTime(2), tempo: t90, extras: extras)

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)

        let last = try #require(tmap.last)

        #expect(last.entryID == later.entryID)
        #expect(last.scoreTime == ScoreTime(2))
        #expect(last.tempo == t90)
        #expect(last.extras == extras)
    }

    @Test
    func merge() {
        let t120 = Tempo(120)
        let t90  = Tempo(90)
        var tmap = TempoMap()
        var other = TempoMap()

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)
        other.insert(scoreTime: ScoreTime(2), tempo: t90)

        tmap.merge(with: other)

        #expect(tmap[ScoreTime(1)] == t120)
        #expect(tmap[ScoreTime(2)] == t90)
    }

    @Test
    func merge_collapsesDuplicates() throws {
        var tmap = TempoMap()
        var other = TempoMap()

        let kept = tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(120))

        other.insert(scoreTime: ScoreTime(1), tempo: Tempo(120))

        let added = other.insert(scoreTime: ScoreTime(2), tempo: Tempo(90))

        tmap.merge(with: other)

        #expect(tmap.map(\.entryID) == [kept.entryID, added.entryID])
        #expect(try codingRoundTrip(tmap) == tmap)

        let merged = tmap

        tmap.merge(with: merged)

        #expect(Array(tmap) == Array(merged))
    }

    @Test
    func merge_combinesExtras() {
        var tmap = TempoMap()
        var other = TempoMap()

        tmap.insert(scoreTime: ScoreTime(2), tempo: Tempo(120))
        other.insert(scoreTime: ScoreTime(1), tempo: Tempo(90), extras: extras())

        tmap.merge(with: other)

        #expect(tmap.hasExtras)
        #expect(tmap.map(\.scoreTime) == [1, 2])
        #expect(tmap.map(\.extras) == [extras(), nil])
    }

    @Test
    func merge_intoEmpty() {
        var tmap = TempoMap(defaultTempo: Tempo(100))
        var other = TempoMap()

        other.insert(scoreTime: ScoreTime(2), tempo: Tempo(90), extras: extras())

        tmap.merge(with: other)

        #expect(Array(tmap) == Array(other))
        #expect(tmap.hasExtras)
    }

    @Test
    func merge_intoEmpty_keepsDefaultTempo() {
        var tmap = TempoMap(defaultTempo: Tempo(100))
        var other = TempoMap(defaultTempo: Tempo(80))

        other.insert(scoreTime: ScoreTime(2), tempo: Tempo(90))

        tmap.merge(with: other)

        #expect(tmap.defaultTempo == Tempo(100))
    }

    @Test
    func merge_keepsDefaultTempo() {
        var tmap = TempoMap(defaultTempo: Tempo(100))
        var other = TempoMap(defaultTempo: Tempo(80))

        tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(120))
        other.insert(scoreTime: ScoreTime(2), tempo: Tempo(90))

        tmap.merge(with: other)

        #expect(tmap.defaultTempo == Tempo(100))
    }

    @Test
    func merge_renewsClashingIdentities() {
        var tmap = TempoMap()

        let original = tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(120))
        var edited = tmap

        edited.update(entryID: original.entryID, tempo: Tempo(90))
        tmap.merge(with: edited)

        #expect(tmap.map(\.tempo) == [Tempo(120), Tempo(90)])
        #expect(tmap.first?.entryID == original.entryID)
        #expect(Set(tmap.map(\.entryID)).count == 2)
    }

    @Test
    func merge_withEmpty() {
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(120))

        let original = tmap

        tmap.merge(with: TempoMap())

        #expect(tmap == original)
    }

    @Test
    func move_found() throws {
        let t120 = Tempo(120)
        var tmap = TempoMap()
        var movedID: TempoMap.EntryID?

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)

        for entry in tmap where entry.scoreTime == ScoreTime(1) {
            movedID = entry.entryID
        }

        let entryID = try #require(movedID)
        let newID = tmap.move(entryID: entryID, to: ScoreTime(5))
        var scoreTimes: [ScoreTime] = []

        for entry in tmap {
            scoreTimes.append(entry.scoreTime)
        }

        #expect(newID == entryID)
        #expect(scoreTimes == [ScoreTime(5)])
        #expect(tmap[ScoreTime(5)] == t120)
    }

    @Test
    func move_keepsExtrasAndReorders() {
        var tmap = TempoMap()

        let moved = tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(120), extras: extras())
        let other = tmap.insert(scoreTime: ScoreTime(2), tempo: Tempo(90))

        tmap.move(entryID: moved.entryID, to: ScoreTime(3))

        #expect(tmap.map(\.entryID) == [other.entryID, moved.entryID])
        #expect(tmap.last?.extras == extras())
        #expect(tmap.hasExtras)
    }

    @Test
    func move_mergesIntoExistingDuplicate() throws {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)
        tmap.insert(scoreTime: ScoreTime(5), tempo: t120)

        var movingID: TempoMap.EntryID?
        var survivorID: TempoMap.EntryID?

        for entry in tmap {
            if entry.scoreTime == ScoreTime(1) {
                movingID = entry.entryID
            } else {
                survivorID = entry.entryID
            }
        }

        let entryID = try #require(movingID)
        let expectedSurvivor = try #require(survivorID)
        let newID = tmap.move(entryID: entryID, to: ScoreTime(5))

        #expect(newID == expectedSurvivor)
        #expect(newID != entryID)

        var count = 0

        for _ in tmap {
            count += 1
        }

        #expect(count == 1)
    }

    @Test
    func move_notFound() {
        var tmap = TempoMap()

        #expect(tmap.move(entryID: TempoMap.EntryID(), to: ScoreTime(1)) == nil)
    }

    @Test
    func remove_entryID_found() throws {
        let t120 = Tempo(120)
        var tmap = TempoMap()
        var removedID: TempoMap.EntryID?

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)

        for entry in tmap {
            removedID = entry.entryID
        }

        let entryID = try #require(removedID)
        let removed = tmap.remove(entryID: entryID)

        #expect(removed)
        #expect(tmap.isEmpty)
    }

    @Test
    func remove_entryID_notFound() {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)

        let removed = tmap.remove(entryID: TempoMap.EntryID())

        #expect(!removed)
        #expect(!tmap.isEmpty)
    }

    @Test
    func subscript_defaultWhenEmpty() {
        let tmap = TempoMap()

        #expect(tmap[ScoreTime(5)] == .default)
    }

    @Test
    func subscript_integerLiteral_isTime() {
        let t120 = Tempo(120)
        let t90  = Tempo(90)
        var map = TempoMap()

        map.insert(scoreTime: 0,
                   tempo: t90)
        map.insert(scoreTime: 1,
                   tempo: t120)

        //
        // `1` must resolve to the scoreTime subscript, not a position — positions are an opaque
        // `Index` precisely so an integer literal can’t select them:
        //
        let value = map[1]

        #expect(value == t120)
    }

    @Test
    func subscript_interpolated() {
        let t60      = Tempo(60)
        let t120     = Tempo(120)
        let t75      = Tempo(75)
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(0), tempo: t60)
        tmap.insert(scoreTime: ScoreTime(2), tempo: t120)

        // Polynomial n=2: T(u) = T₀ + (T₁−T₀)·u²
        // At u=0.5: 60 + (120−60)·0.25 = 75
        #expect(tmap[ScoreTime(1)] == t75)
    }

    @Test
    func subscript_interpolated_exact() {
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(0), tempo: Tempo(60))
        tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(75))

        // Halfway, the speed is 15 + (75/4 − 15)·1/4 = 255/16 whole notes per minute — ♩ = 63¾,
        // kept exact (the old subscript rounded it to 64).
        let tempo = tmap[scoreTime(1, 2)]

        #expect(tempo.numberValue == frac(255, 16))
        #expect(tempo.rate == frac(255, 4))
        #expect(tempo.unit == .quarter)
    }

    @Test
    func subscript_interpolated_inStartingUnit() {
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(0), tempo: dottedQuarter(90))
        tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(300, unit: dur(1, 8)))

        // Speeds 135/4 → 75/2; halfway: 135/4 + (15/4)·1/4 = 555/16, in ♩. → rate 185/2.
        let tempo = tmap[scoreTime(1, 2)]

        #expect(tempo.numberValue == frac(555, 16))
        #expect(tempo == Tempo(rate: frac(185, 2), unit: dur(3, 8)))
    }

    @Test
    func subscript_noClamp() {
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(0), tempo: Tempo(1))
        tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(2))

        // The old subscript clamped to a minimum of 1 BPM and rounded to whole BPM.
        #expect(tmap[scoreTime(1, 2)] == Tempo(rate: frac(5, 4)))
    }

    @Test
    func update_collapsesIntoDuplicate() throws {
        let t120 = Tempo(120)
        let t90  = Tempo(90)
        var tmap = TempoMap()
        var ids: [TempoMap.EntryID] = []

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)
        tmap.insert(scoreTime: ScoreTime(1), tempo: t90)

        for entry in tmap {
            ids.append(entry.entryID)
        }

        // Editing the second entry back to `t120` makes it an exact duplicate
        // of the first, so it should be dropped rather than left in place.
        let result = try tmap.update(entryID: #require(ids.last), tempo: t120)

        #expect(result.updated)
        #expect(result.removedEntryID == ids.first)

        var remaining: [TempoMap.EntryID] = []

        for entry in tmap {
            remaining.append(entry.entryID)
        }

        #expect(remaining == [ids.last])
    }

    @Test
    func update_found() throws {
        let t120 = Tempo(120)
        let t90  = Tempo(90)
        var tmap = TempoMap()
        var foundEntryID: TempoMap.EntryID?

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)

        for entry in tmap {
            foundEntryID = entry.entryID
        }

        let result = try tmap.update(entryID: #require(foundEntryID), tempo: t90)

        #expect(result.updated)
        #expect(result.removedEntryID == nil)
        #expect(tmap[ScoreTime(1)] == t90)
    }

    @Test
    func update_keepsOrderAmongTies() {
        var tmap = TempoMap()

        let first = tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(120))
        let second = tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(90))

        tmap.update(entryID: first.entryID, tempo: Tempo(100))

        #expect(tmap.map(\.entryID) == [first.entryID, second.entryID])
        #expect(tmap.map(\.tempo) == [Tempo(100), Tempo(90)])
    }

    @Test
    func update_notFound() {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        let result = tmap.update(entryID: TempoMap.EntryID(), tempo: t120)

        #expect(!result.updated)
        #expect(result.removedEntryID == nil)
        #expect(tmap.isEmpty)
    }
}

// swiftlint:enable file_length
