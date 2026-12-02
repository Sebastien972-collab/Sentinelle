import Foundation

struct MoodTagCorrelation: Identifiable, Equatable {
    let id = UUID()
    let tag: String
    let dominantMood: MoodType
    let occurrences: Int
    let totalForTag: Int

    var share: Double {
        guard totalForTag > 0 else { return 0 }
        return Double(occurrences) / Double(totalForTag)
    }

    var sharePercent: Int { Int(round(share * 100)) }
}
