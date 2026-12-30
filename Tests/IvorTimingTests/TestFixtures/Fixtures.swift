// © 2026 John Gary Pusey (see LICENSE.md)

import XestiNumbers

internal enum Fixtures {
    internal static let pulseCases: [PulseCase] = [PulseCase(plain: "4/4", pulse: Array(repeating: frac(1, 4), count: 4), barLength: 1),
                                                   PulseCase(plain: "3/4+3/8",
                                                             pulse: [frac(1, 4), frac(1, 4), frac(1, 4), frac(3, 8)],
                                                             barLength: frac(9, 8)),
                                                   PulseCase(plain: "3+2/8+1/4", pulse: [frac(3, 8), frac(1, 4), frac(1, 4)], barLength: frac(7, 8)),
                                                   PulseCase(plain: "3/4", pulse: Array(repeating: frac(1, 4), count: 3), barLength: frac(3, 4)),
                                                   PulseCase(plain: "2/2", pulse: Array(repeating: frac(1, 2), count: 2), barLength: 1),
                                                   PulseCase(plain: "3/2", pulse: Array(repeating: frac(1, 2), count: 3), barLength: frac(3, 2)),
                                                   PulseCase(plain: "6/8", pulse: Array(repeating: frac(3, 8), count: 2), barLength: frac(3, 4)),
                                                   PulseCase(plain: "9/8", pulse: Array(repeating: frac(3, 8), count: 3), barLength: frac(9, 8)),
                                                   PulseCase(plain: "12/8", pulse: Array(repeating: frac(3, 8), count: 4), barLength: frac(3, 2)),
                                                   PulseCase(plain: "3/8", pulse: [frac(3, 8)], barLength: frac(3, 8)),
                                                   PulseCase(plain: "3/16", pulse: [frac(3, 16)], barLength: frac(3, 16)),
                                                   PulseCase(plain: "5/8", pulse: Array(repeating: frac(1, 8), count: 5), barLength: frac(5, 8)),
                                                   PulseCase(plain: "6/4", pulse: Array(repeating: frac(3, 4), count: 2), barLength: frac(3, 2)),
                                                   PulseCase(plain: "9/16", pulse: Array(repeating: frac(3, 16), count: 3), barLength: frac(9, 16)),
                                                   PulseCase(plain: "6/12", pulse: Array(repeating: frac(1, 4), count: 2), barLength: frac(1, 2)),
                                                   PulseCase(plain: "3/12", pulse: [frac(1, 4)], barLength: frac(1, 4)),
                                                   PulseCase(plain: "4/3", pulse: Array(repeating: frac(1, 3), count: 4), barLength: frac(4, 3)),
                                                   PulseCase(plain: "7/12", pulse: Array(repeating: frac(1, 12), count: 7), barLength: frac(7, 12)),
                                                   PulseCase(plain: "2+2+3/8", pulse: [frac(1, 4), frac(1, 4), frac(3, 8)], barLength: frac(7, 8)),
                                                   PulseCase(plain: "3+2/8", pulse: [frac(3, 8), frac(1, 4)], barLength: frac(5, 8)),
                                                   PulseCase(plain: "free", pulse: [], barLength: nil)]

    internal static let scalingCases: [ScalingCase] = [("3/4", ["3/2", "9/8", "3/3", "3/8", "3/12"]),
                                                       ("6/8", ["6/4", "18/16", "6/6", "6/16", "6/24"]),
                                                       ("3/4+3/8", ["3/2+3/4", "9/8+9/16", "3/3+3/6", "3/8+3/16", "3/12+3/24"]),
                                                       ("2+2+3/8",
                                                        ["2+2+3/4", "6+6+9/16", "2+2+3/6", "2+2+3/16", "2+2+3/24"])].flatMap { plain, expected in
        zip([2, frac(3, 2), frac(4, 3), frac(1, 2), frac(1, 3)], expected).map {
            ScalingCase(plain: plain, factor: $0, expected: $1)
        }
    }
}
