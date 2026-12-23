// © 2025–2026 John Gary Pusey (see LICENSE.md)

internal import XestiTools

extension TempoMap {

    // MARK: Internal Type Methods

    //
    // Keeps the first occurrence of each exact duplicate (same score time, tempo, and
    // extras — `StoredEntry`'s own `==` already excludes identity) and drops the rest,
    // matching the rule `insert(scoreTime:tempo:extras:)` applies to a live tempo map.
    //
    internal static func deduplicated(_ entries: [StoredEntry]) -> [StoredEntry] {
        var result: [StoredEntry] = []

        for entry in entries where !result.contains(entry) {
            result.append(entry)
        }

        return result
    }

    internal static func hasExtras(in entries: [StoredEntry]) -> Bool {
        entries.contains { $0.extras != nil }
    }

    // MARK: Internal Instance Methods

    internal func firstIndex(scoreTime: ScoreTime,
                             tempo: Tempo,
                             extras: Extras?) -> Int? {
        entries.firstIndex {
            (scoreTime, tempo, extras) == ($0.scoreTime, $0.tempo, $0.extras)
        }
    }

    internal func firstIndex(entryID: EntryID) -> Int? {
        entries.firstIndex { $0.entryID == entryID }
    }

    internal func insertionIndex(for scoreTime: ScoreTime) -> Int {
        entries.firstIndex { scoreTime < $0.scoreTime } ?? entries.endIndex
    }
}
