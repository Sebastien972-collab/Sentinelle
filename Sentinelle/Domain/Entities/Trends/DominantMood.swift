import Foundation

struct DominantMood: Identifiable, Equatable {
    let id = UUID()
    let moodType: MoodType
    let count: Int
    let share: Double

    var sharePercent: Int { Int(round(share * 100)) }
}
