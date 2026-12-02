import Foundation

enum TrendsPeriod: Int, CaseIterable, Identifiable, Hashable {
    case thirtyDays = 30
    case ninetyDays = 90

    var id: Int { rawValue }

    var days: Int { rawValue }

    var shortLabel: String {
        switch self {
        case .thirtyDays: return "30 j"
        case .ninetyDays: return "90 j"
        }
    }

    var longLabel: String {
        switch self {
        case .thirtyDays: return "30 derniers jours"
        case .ninetyDays: return "90 derniers jours"
        }
    }

    func startDate(from reference: Date = .now, calendar: Calendar = .current) -> Date {
        let start = calendar.startOfDay(for: reference)
        return calendar.date(byAdding: .day, value: -(days - 1), to: start) ?? start
    }
}
