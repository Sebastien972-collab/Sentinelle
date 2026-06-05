import Foundation

struct RecurringTheme: Identifiable, Equatable, Hashable {
    let id: UUID
    let label: String
    let occurrences: Int
    let associatedMood: MoodType?

    init(
        id: UUID = UUID(),
        label: String,
        occurrences: Int,
        associatedMood: MoodType? = nil
    ) {
        self.id = id
        self.label = label
        self.occurrences = occurrences
        self.associatedMood = associatedMood
    }
}
