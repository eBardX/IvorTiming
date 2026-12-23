// © 2025–2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTiming
import Testing
import XestiNumbers
import XestiTools

struct TempoMapInternalTests {
}

// MARK: -

extension TempoMapInternalTests {
    @Test
    func deduplicated_empty() {
        #expect(TempoMap.deduplicated([]).isEmpty)
    }

    @Test
    func deduplicated_keepsFirstOccurrence() {
        let t120 = Tempo(120)
        let t90  = Tempo(90)
        let first = TempoMap.StoredEntry(scoreTime: ScoreTime(1), tempo: t120, extras: nil)
        let duplicate = TempoMap.StoredEntry(scoreTime: ScoreTime(1), tempo: t120, extras: nil)
        let distinct = TempoMap.StoredEntry(scoreTime: ScoreTime(2), tempo: t90, extras: nil)
        let result = TempoMap.deduplicated([first, duplicate, distinct])

        #expect(result.count == 2)
        #expect(result[0].entryID == first.entryID)
        #expect(result[1].entryID == distinct.entryID)
    }

    @Test
    func firstIndex_entryID_found() throws {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)

        var foundEntryID: TempoMap.EntryID?

        for entry in tmap {
            foundEntryID = entry.entryID
        }

        #expect(try tmap.firstIndex(entryID: #require(foundEntryID)) == 0)
    }

    @Test
    func firstIndex_entryID_notFound() {
        let tmap = TempoMap()
        let position = tmap.firstIndex(entryID: TempoMap.EntryID())

        #expect(position == nil)
    }

    @Test
    func firstIndex_found() {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)

        #expect(tmap.firstIndex(scoreTime: ScoreTime(1), tempo: t120, extras: nil) == 0)
    }

    @Test
    func firstIndex_notFound() {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)

        let index = tmap.firstIndex(scoreTime: ScoreTime(2), tempo: t120, extras: nil)

        #expect(index == nil)
    }

    @Test
    func hasExtras_empty() {
        #expect(!TempoMap.hasExtras(in: []))
    }

    @Test
    func hasExtras_withExtras() {
        let t120 = Tempo(120)
        let entry = TempoMap.StoredEntry(scoreTime: ScoreTime(1),
                                         tempo: t120,
                                         extras: Extras(elements: [Extra(name: "tag")]))

        #expect(TempoMap.hasExtras(in: [entry]))
    }

    @Test
    func hasExtras_withoutExtras() {
        let t120 = Tempo(120)
        let entry = TempoMap.StoredEntry(scoreTime: ScoreTime(1), tempo: t120, extras: nil)

        #expect(!TempoMap.hasExtras(in: [entry]))
    }

    @Test
    func insertionIndex_afterEqualScoreTimes() {
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(60))
        tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(120))
        tmap.insert(scoreTime: ScoreTime(3), tempo: Tempo(90))

        #expect(tmap.insertionIndex(for: ScoreTime(1)) == 2)
    }

    @Test
    func insertionIndex_empty() {
        let tmap = TempoMap()

        #expect(tmap.insertionIndex(for: ScoreTime(1)) == 0)
    }

    @Test
    func insertionIndex_end() {
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(1), tempo: Tempo(120))

        #expect(tmap.insertionIndex(for: ScoreTime(2)) == 1)
    }

    @Test
    func insertionIndex_middle() {
        let t120 = Tempo(120)
        var tmap = TempoMap()

        tmap.insert(scoreTime: ScoreTime(1), tempo: t120)
        tmap.insert(scoreTime: ScoreTime(3), tempo: t120)

        #expect(tmap.insertionIndex(for: ScoreTime(2)) == 1)
    }
}
