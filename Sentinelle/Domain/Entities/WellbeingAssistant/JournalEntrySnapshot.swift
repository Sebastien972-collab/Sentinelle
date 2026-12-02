import Foundation

/// Représentation valeur-type d'une entrée pour découpler les moteurs d'analyse
/// du modèle SwiftData `Journal`. Permet de tester sans modelContext.
struct JournalEntrySnapshot: Identifiable, Equatable, Hashable {
    let id: String
    let date: Date
    let title: String
    let text: String
    let moodType: MoodType

    init(id: String, date: Date, title: String, text: String, moodType: MoodType) {
        self.id = id
        self.date = date
        self.title = title
        self.text = text
        self.moodType = moodType
    }
}

extension JournalEntrySnapshot {
    init(_ journal: Journal) {
        self.id = journal.id
        self.date = journal.date
        self.title = journal.title
        self.text = journal.text
        self.moodType = MoodType(rawValue: journal.dailyMood) ?? .neutral
    }
}
