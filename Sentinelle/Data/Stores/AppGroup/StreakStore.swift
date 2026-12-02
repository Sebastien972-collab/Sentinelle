//
//  StreakStore.swift
//  Sentinelle
//

import Foundation
import WidgetKit

/// Clés partagées avec l'extension widget via l'App Group.
/// Attention : ces valeurs sont dupliquées dans SentinelleWidget/StreakWidget.swift.
enum StreakSharedDefaults {
    static let suiteName = "group.com.sebastiendaguin.-MySentry"
    static let currentStreakKey = "streak.current"
    static let longestStreakKey = "streak.longest"
    static let lastEntryDayKey = "streak.lastEntryDay"
    static let widgetKind = "SentinelleStreakWidget"
}

/// Calcule la série de jours d'écriture consécutifs et la publie pour le widget.
final class StreakStore {
    private let calendar = Calendar.current

    func update(entryDates: [Date]) {
        let today = calendar.startOfDay(for: .now)
        // Jours uniques, passés ou présents, du plus récent au plus ancien.
        let days = Set(entryDates.map { calendar.startOfDay(for: $0) })
            .filter { $0 <= today }
            .sorted(by: >)

        guard let defaults = UserDefaults(suiteName: StreakSharedDefaults.suiteName) else { return }
        defaults.set(currentStreak(days: days, today: today), forKey: StreakSharedDefaults.currentStreakKey)
        defaults.set(longestStreak(days: days), forKey: StreakSharedDefaults.longestStreakKey)
        if let mostRecent = days.first {
            defaults.set(mostRecent.timeIntervalSinceReferenceDate, forKey: StreakSharedDefaults.lastEntryDayKey)
        } else {
            defaults.removeObject(forKey: StreakSharedDefaults.lastEntryDayKey)
        }

        WidgetCenter.shared.reloadTimelines(ofKind: StreakSharedDefaults.widgetKind)
    }

    /// Série en cours : jours consécutifs se terminant aujourd'hui, ou hier si rien n'a encore été écrit aujourd'hui.
    private func currentStreak(days: [Date], today: Date) -> Int {
        guard let mostRecent = days.first,
              let yesterday = calendar.date(byAdding: .day, value: -1, to: today),
              mostRecent == today || mostRecent == yesterday else { return 0 }

        var streak = 1
        var cursor = mostRecent
        for day in days.dropFirst() {
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor), day == previous else { break }
            streak += 1
            cursor = day
        }
        return streak
    }

    private func longestStreak(days: [Date]) -> Int {
        var longest = 0
        var run = 0
        var previous: Date?
        for day in days.sorted() {
            if let previous, calendar.date(byAdding: .day, value: 1, to: previous) == day {
                run += 1
            } else {
                run = 1
            }
            longest = max(longest, run)
            previous = day
        }
        return longest
    }
}
