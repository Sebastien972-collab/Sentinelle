import Foundation

struct JournalDraft {
    static let maximumPhotos = 20

    var date: Date
    var title: String
    var text: String
    var dailyMood: MoodType
    var photos: [JournalPhoto]
    var moments: [JournalMoment] {
        didSet { momentsWereEdited = true }
    }
    private var originalMomentsData: Data?
    private var momentsWereEdited = false

    /// Keeps the existing SwiftData image storage and call sites compatible.
    var imageData: [Data] {
        get { photos.filter { !$0.isVideo }.compactMap(\.data) }
        set { photos = newValue.map { JournalPhoto(data: $0) } }
    }

    var videoByteCount: Int { photos.reduce(0) { $0 + ($1.video?.byteCount ?? 0) } }

    /// Keep the legacy image bytes intact. Movies use separate external storage.
    func applyMedia(to journal: Journal) {
        journal.imageData = imageData
        journal.mediaOrder = photos.map { ($0.isVideo ? "v" : "p") + $0.id.uuidString }
        journal.videos = photos.compactMap(\.video)
    }

    var hasUnfinishedPhotos: Bool { photos.contains { $0.data == nil } }
    var remainingPhotoCapacity: Int { max(0, Self.maximumPhotos - photos.count) }

    static var empty: JournalDraft {
        JournalDraft(date: .now, title: "", text: "", dailyMood: .neutral, imageData: [])
    }

    init(date: Date, title: String, text: String, dailyMood: MoodType, imageData: [Data], moments: [JournalMoment] = []) {
        self.date = date
        self.title = title
        self.text = text
        self.dailyMood = dailyMood
        photos = imageData.map { JournalPhoto(data: $0) }
        self.moments = moments
        originalMomentsData = nil
        momentsWereEdited = !moments.isEmpty
    }

    init(journal: Journal) {
        date = journal.date
        title = journal.title
        text = journal.text
        dailyMood = MoodType(rawValue: journal.dailyMood) ?? .neutral
        photos = journal.mediaPhotos
        originalMomentsData = journal.momentsData
        moments = journal.moments
    }

    /// Preserve payloads written by a future app version unless this editor
    /// explicitly changes the moments. A failed decode must not erase data.
    func encodedMoments() throws -> Data? {
        guard momentsWereEdited else { return originalMomentsData }
        return moments.isEmpty ? nil : try JSONEncoder().encode(moments)
    }

    mutating func movePhoto(id: UUID, by offset: Int) {
        guard let source = photos.firstIndex(where: { $0.id == id }) else { return }
        let destination = source + offset
        guard photos.indices.contains(destination) else { return }
        let photo = photos.remove(at: source)
        photos.insert(photo, at: destination)
    }

    /// Suggestions enrich the entry. They never assign its text, date or mood.
    /// The title is used only when the author has not supplied one yet.
    @discardableResult
    mutating func merge(_ suggestion: JournalSuggestionImport) -> Int {
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            title = suggestion.title
        }
        var skipped = 0
        for data in suggestion.imageData {
            guard !photos.contains(where: { !$0.isVideo && $0.data == data }) else { continue }
            guard remainingPhotoCapacity > 0 else { skipped += 1; continue }
            photos.append(JournalPhoto(data: data))
        }
        for imported in suggestion.videos {
            guard !photos.contains(where: { $0.video?.fingerprint == imported.fingerprint }) else { continue }
            guard remainingPhotoCapacity > 0,
                  videoByteCount + imported.data.count <= JournalVideoImport.maximumTotalBytes else { skipped += 1; continue }
            photos.append(JournalPhoto(video: JournalVideo(id: UUID(), imported: imported)))
        }
        for moment in suggestion.moments where !moments.contains(where: { $0.hasSameContent(as: moment) }) {
            moments.append(moment)
        }
        return skipped
    }
}
