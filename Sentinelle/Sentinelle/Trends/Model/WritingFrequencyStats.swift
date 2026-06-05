import Foundation

struct WritingFrequencyStats: Equatable {
    let totalEntries: Int
    let activeDays: Int
    let totalDays: Int
    let longestStreak: Int

    var inactiveDays: Int { max(totalDays - activeDays, 0) }

    var regularityRatio: Double {
        guard totalDays > 0 else { return 0 }
        return Double(activeDays) / Double(totalDays)
    }

    var regularityLabel: String {
        switch regularityRatio {
        case 0:           return "Aucune entrée pour l'instant"
        case 0..<0.20:    return "Rythme très espacé"
        case 0.20..<0.45: return "Rythme occasionnel"
        case 0.45..<0.70: return "Rythme régulier"
        default:          return "Rythme très régulier"
        }
    }

    static let empty = WritingFrequencyStats(
        totalEntries: 0,
        activeDays: 0,
        totalDays: 0,
        longestStreak: 0
    )
}
