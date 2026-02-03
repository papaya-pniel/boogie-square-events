import Foundation

struct GridPattern: Codable, Equatable {
    let id: String
    let activeIndices: [Int]
    let duration: TimeInterval
}

struct PatternSequencer {
    static func defaultPatterns() -> [GridPattern] {
        [
            GridPattern(id: "all", activeIndices: Array(0..<16), duration: 2.0),
            GridPattern(id: "checker", activeIndices: [0, 2, 5, 7, 8, 10, 13, 15], duration: 2.0),
            GridPattern(id: "corners", activeIndices: [0, 3, 12, 15], duration: 2.0),
            GridPattern(id: "center", activeIndices: [5, 6, 9, 10], duration: 2.0),
            GridPattern(id: "rowWave", activeIndices: [0, 1, 2, 3], duration: 1.5),
            GridPattern(id: "rowWave2", activeIndices: [4, 5, 6, 7], duration: 1.5),
            GridPattern(id: "rowWave3", activeIndices: [8, 9, 10, 11], duration: 1.5),
            GridPattern(id: "rowWave4", activeIndices: [12, 13, 14, 15], duration: 1.5)
        ]
    }
}
