import Foundation

struct JournalDraft {
    var date: Date
    var title: String
    var text: String
    var dailyMood: MoodType
    var imageData: [Data]

    static var empty: JournalDraft {
        JournalDraft(date: .now, title: "", text: "", dailyMood: .neutral, imageData: [])
    }

    init(date: Date, title: String, text: String, dailyMood: MoodType, imageData: [Data]) {
        self.date = date
        self.title = title
        self.text = text
        self.dailyMood = dailyMood
        self.imageData = imageData
    }

    init(journal: Journal) {
        date = journal.date
        title = journal.title
        text = journal.text
        dailyMood = MoodType(rawValue: journal.dailyMood) ?? .neutral
        imageData = journal.imageData
    }
}
