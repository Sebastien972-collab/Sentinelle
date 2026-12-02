import Foundation

/// Import result kept separate from SwiftData so a picker can only enrich an editable draft.
struct JournalSuggestionImport: Codable, Equatable, Sendable {
    var title: String
    var date: Date?
    var imageData: [Data]
    var videos: [JournalVideoImport] = []
    var moments: [JournalMoment]
    var warnings: [String]
}

/// Transient adapter input. URLs are read during import and are never encoded in an entry.
struct JournalSuggestionContent: Sendable {
    struct Moment: Sendable {
        var value: JournalMoment
        var artworkURL: URL?
    }

    var title: String
    var date: Date?
    var photoURLs: [URL] = []
    var videoURLs: [URL] = []
    var moments: [Moment] = []
    var warnings: [String] = []
}
