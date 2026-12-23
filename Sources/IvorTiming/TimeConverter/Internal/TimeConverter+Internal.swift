// © 2026 John Gary Pusey (see LICENSE.md)

private import XestiNumbers
private import XestiTools

extension TimeConverter {

    // MARK: Internal Instance Methods

    internal func floorIndex(for scoreTime: ScoreTime) -> Int {
        guard let idx = entries.firstIndex(where: { scoreTime < $0.scoreTime })
        else { return entries.count - 1 }

        return idx - 1
    }

    internal func floorIndex(for wallTime: WallTime) -> Int {
        guard let idx = entries.firstIndex(where: { wallTime < $0.wallTime })
        else { return entries.count - 1 }

        return idx - 1
    }

    internal mutating func updateDerivedProperties() {
        guard !entries.isEmpty
        else { return }

        let secondsPerMinute: Number = 60

        for index in entries.indices {
            let startTempo = entries[index].tempo.numberValue

            let scoreDuration: ScoreDuration
            let tempoChange: Number

            if index < entries.count - 1 {
                scoreDuration = entries[index + 1].scoreTime - entries[index].scoreTime
                tempoChange = entries[index + 1].tempo.numberValue - startTempo
            } else {
                scoreDuration = 1
                tempoChange = 0
            }

            let scoreLength = scoreDuration.numberValue
            let wallDuration: WallDuration

            if tempoChange < 0 {
                let scale = sqrt(-tempoChange / startTempo)

                wallDuration = WallDuration(seconds: (scoreLength * secondsPerMinute / sqrt(startTempo * -tempoChange) * atanh(scale)).doubleValue)
            } else if tempoChange > 0 {
                let scale = sqrt(tempoChange / startTempo)

                wallDuration = WallDuration(seconds: (scoreLength * secondsPerMinute / sqrt(startTempo * tempoChange) * atan(scale)).doubleValue)
            } else {
                wallDuration = WallDuration(seconds: (scoreLength * secondsPerMinute / startTempo).doubleValue)
            }

            let wallTime: WallTime = if index == 0 {
                WallTime(seconds: (entries[0].scoreTime.numberValue * secondsPerMinute / startTempo).doubleValue)
            } else {
                entries[index - 1].wallTime + entries[index - 1].wallDuration
            }

            entries[index].scoreDuration = scoreDuration
            entries[index].tempoChange = tempoChange
            entries[index].wallDuration = wallDuration
            entries[index].wallTime = wallTime
        }
    }
}
