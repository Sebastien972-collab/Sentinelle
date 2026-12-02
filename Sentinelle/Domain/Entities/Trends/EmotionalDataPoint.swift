import Foundation

struct EmotionalDataPoint: Identifiable, Equatable {
    let id = UUID()
    let date: Date
    let averageScore: Double
    let entryCount: Int

    var hasEntry: Bool { entryCount > 0 }
}
