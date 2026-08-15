//
//  StreakWidget.swift
//  SentinelleWidget
//

import SwiftUI
import WidgetKit

/// Clés partagées avec l'app via l'App Group.
/// Attention : ces valeurs sont dupliquées dans Sentinelle/Shared/Streak/StreakStore.swift.
private enum StreakSharedDefaults {
    static let suiteName = "group.com.sebastiendaguin.-MySentry"
    static let currentStreakKey = "streak.current"
    static let longestStreakKey = "streak.longest"
    static let lastEntryDayKey = "streak.lastEntryDay"
    static let widgetKind = "SentinelleStreakWidget"
}

struct StreakEntry: TimelineEntry {
    let date: Date
    let currentStreak: Int
    let longestStreak: Int
    let hasWrittenToday: Bool

    static let placeholder = StreakEntry(date: .now, currentStreak: 5, longestStreak: 12, hasWrittenToday: true)
}

struct StreakProvider: TimelineProvider {
    func placeholder(in context: Context) -> StreakEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (StreakEntry) -> Void) {
        completion(context.isPreview ? .placeholder : loadEntry(at: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StreakEntry>) -> Void) {
        let now = Date.now
        var entries = [loadEntry(at: now)]
        // Une entrée au prochain minuit pour refléter le changement de jour
        // (la série retombe à zéro si rien n'a été écrit la veille).
        if let nextMidnight = Calendar.current.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 0),
            matchingPolicy: .nextTime
        ) {
            entries.append(loadEntry(at: nextMidnight))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    /// Reconstruit l'état de la série à une date donnée à partir des valeurs publiées par l'app.
    private func loadEntry(at date: Date) -> StreakEntry {
        guard let defaults = UserDefaults(suiteName: StreakSharedDefaults.suiteName),
              defaults.object(forKey: StreakSharedDefaults.lastEntryDayKey) != nil else {
            return StreakEntry(date: date, currentStreak: 0, longestStreak: 0, hasWrittenToday: false)
        }

        let calendar = Calendar.current
        let storedStreak = defaults.integer(forKey: StreakSharedDefaults.currentStreakKey)
        let longest = defaults.integer(forKey: StreakSharedDefaults.longestStreakKey)
        let lastEntryDay = Date(
            timeIntervalSinceReferenceDate: defaults.double(forKey: StreakSharedDefaults.lastEntryDayKey)
        )

        let day = calendar.startOfDay(for: date)
        let daysSinceLastEntry = calendar.dateComponents([.day], from: lastEntryDay, to: day).day ?? .max
        // La série publiée reste valable si la dernière entrée date d'aujourd'hui ou d'hier.
        let currentStreak = daysSinceLastEntry <= 1 ? storedStreak : 0

        return StreakEntry(
            date: date,
            currentStreak: currentStreak,
            longestStreak: longest,
            hasWrittenToday: daysSinceLastEntry == 0
        )
    }
}

struct StreakWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    var entry: StreakEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            circularView
        case .accessoryRectangular:
            rectangularView
        default:
            smallView
        }
    }

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundStyle(entry.currentStreak > 0 ? .orange : .secondary)
                Spacer()
                if entry.hasWrittenToday {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(.green)
                }
            }
            .font(.title3)

            Spacer()

            Text("\(entry.currentStreak)")
                .font(.system(size: 40, weight: .bold, design: .serif))
                .contentTransition(.numericText())

            Text(entry.currentStreak > 1 ? "jours d'affilée" : "jour d'affilée")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(subtitle)
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .lineLimit(2)
        }
    }

    private var circularView: some View {
        VStack(spacing: 0) {
            Image(systemName: "flame.fill")
                .font(.caption)
            Text("\(entry.currentStreak)")
                .font(.title2.bold())
        }
    }

    private var rectangularView: some View {
        HStack {
            Image(systemName: "flame.fill")
            VStack(alignment: .leading) {
                Text("\(entry.currentStreak) \(entry.currentStreak > 1 ? "jours" : "jour")")
                    .font(.headline)
                Text(entry.hasWrittenToday ? "Journal rempli ✓" : "Écrivez aujourd'hui")
                    .font(.caption)
            }
        }
    }

    private var subtitle: String {
        if entry.currentStreak == 0 {
            return "Écrivez une entrée pour lancer votre série"
        }
        if entry.hasWrittenToday {
            return "Record : \(entry.longestStreak)"
        }
        return "Écrivez aujourd'hui pour continuer"
    }
}

struct StreakWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: StreakSharedDefaults.widgetKind, provider: StreakProvider()) { entry in
            StreakWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Série d'écriture")
        .description("Vos jours d'écriture consécutifs, pour ne pas briser la chaîne.")
        .supportedFamilies([.systemSmall, .accessoryCircular, .accessoryRectangular])
    }
}

#Preview(as: .systemSmall) {
    StreakWidget()
} timeline: {
    StreakEntry.placeholder
    StreakEntry(date: .now, currentStreak: 0, longestStreak: 12, hasWrittenToday: false)
}
