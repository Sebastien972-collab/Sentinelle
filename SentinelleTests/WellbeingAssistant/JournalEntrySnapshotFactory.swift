import Foundation
@testable import Sentinelle

enum JournalEntrySnapshotFactory {
    static func make(
        id: String = UUID().uuidString,
        date: Date = .now,
        title: String = "",
        text: String = "",
        mood: MoodType = .neutral
    ) -> JournalEntrySnapshot {
        JournalEntrySnapshot(id: id, date: date, title: title, text: text, moodType: mood)
    }

    static func sample(count: Int, mood: MoodType = .neutral, text: String = "") -> [JournalEntrySnapshot] {
        (0..<count).map { offset in
            make(
                id: "entry-\(offset)",
                date: Calendar.current.date(byAdding: .day, value: -offset, to: .now) ?? .now,
                text: text,
                mood: mood
            )
        }
    }
}
