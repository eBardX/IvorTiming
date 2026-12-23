// © 2026 John Gary Pusey (see LICENSE.md)

private import XestiNumbers
private import XestiTools

/// A type that converts between score time and wall time.
///
/// Create a `TimeConverter` from a ``TempoMap`` and use it to convert times.
/// The converter captures the tempo map’s state at the moment of creation and
/// is unaffected by subsequent changes to the source map.
///
/// At a steady tempo, a length of score time lasts its length × 60 /
/// ``Tempo/numberValue`` seconds. At ♩ = 60 (15 whole notes per minute), for
/// example, a whole note lasts 4 seconds.
public struct TimeConverter {

    // MARK: Public Initializers

    /// Creates a time converter from the given tempo map.
    ///
    /// - Parameter tempoMap:   The tempo map to snapshot.
    public init(tempoMap: TempoMap) {
        self.defaultTempo = tempoMap.defaultTempo
        self.entries = tempoMap.entries.map {
            Entry(scoreTime: $0.scoreTime,
                  tempo: $0.tempo)
        }

        updateDerivedProperties()
    }

    // MARK: Internal Instance Properties

    internal var entries: [Entry]

    // MARK: Private Instance Properties

    private let defaultTempo: Tempo
}

// MARK: -

extension TimeConverter {

    // MARK: Public Instance Methods

    /// Returns the score time corresponding to the given wall time.
    ///
    /// - Parameter wallTime:   The wall time to convert.
    ///
    /// - Returns:  The ``ScoreTime`` corresponding to `wallTime`.
    public func scoreTime(at wallTime: WallTime) -> ScoreTime {
        guard !entries.isEmpty
        else { return ScoreTime(wallTime.numberValue * (defaultTempo.numberValue / 60)) }

        if wallTime < entries[0].wallTime {
            return ScoreTime(wallTime.numberValue * entries[0].tempo.numberValue / 60)
        }

        let entry = entries[floorIndex(for: wallTime)]
        let tempoChange = entry.tempoChange
        let wallFraction = Number((wallTime - entry.wallTime).doubleValue / entry.wallDuration.doubleValue)

        if tempoChange < 0 {
            let scale = sqrt(-tempoChange / entry.tempo.numberValue)
            let fraction = tanh(wallFraction * atanh(scale)) / scale

            return entry.scoreTime + entry.scoreDuration * fraction
        }

        if tempoChange > 0 {
            let scale = sqrt(tempoChange / entry.tempo.numberValue)
            let fraction = tan(wallFraction * atan(scale)) / scale

            return entry.scoreTime + entry.scoreDuration * fraction
        }

        return entry.scoreTime + entry.scoreDuration * wallFraction
    }

    /// Returns the wall time corresponding to the given score time.
    ///
    /// - Parameter scoreTime:  The score time to convert.
    ///
    /// - Returns:  The ``WallTime`` corresponding to `scoreTime`.
    public func wallTime(at scoreTime: ScoreTime) -> WallTime {
        guard !entries.isEmpty
        else { return WallTime(seconds: (scoreTime.numberValue * (60 / defaultTempo.numberValue)).doubleValue) }

        if scoreTime < entries[0].scoreTime {
            return WallTime(seconds: (scoreTime.numberValue * 60 / entries[0].tempo.numberValue).doubleValue)
        }

        let entry = entries[floorIndex(for: scoreTime)]
        let tempoChange = entry.tempoChange
        let scoreFraction = (scoreTime - entry.scoreTime).numberValue / entry.scoreDuration.numberValue

        if tempoChange < 0 {
            let scale = sqrt(-tempoChange / entry.tempo.numberValue)
            let fraction = atanh(scoreFraction * scale) / atanh(scale)

            return entry.wallTime + entry.wallDuration * fraction
        }

        if tempoChange > 0 {
            let scale = sqrt(tempoChange / entry.tempo.numberValue)
            let fraction = atan(scoreFraction * scale) / atan(scale)

            return entry.wallTime + entry.wallDuration * fraction
        }

        return entry.wallTime + entry.wallDuration * scoreFraction
    }
}

// MARK: - Sendable

extension TimeConverter: Sendable {
}
