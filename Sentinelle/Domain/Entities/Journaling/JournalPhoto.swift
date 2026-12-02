import Foundation

/// A stable editing identity is separate from the persisted image bytes.
/// Failed imports retain their slot so retrying cannot change selection order.
struct JournalPhoto: Identifiable, Equatable {
    enum ImportState: Equatable, Sendable {
        case waiting
        case loading
        case ready
        case failed(String)
    }

    let id: UUID
    var data: Data?
    var video: JournalVideo?
    var isVideo: Bool = false
    var sourceIdentifier: String?
    var state: ImportState

    init(id: UUID = UUID(), data: Data, sourceIdentifier: String? = nil) {
        self.id = id
        self.data = data
        self.sourceIdentifier = sourceIdentifier
        state = .ready
    }

    init(video: JournalVideo, sourceIdentifier: String? = nil) {
        self.init(id: video.id, data: video.posterData, sourceIdentifier: sourceIdentifier)
        self.video = video
        isVideo = true
    }

    init(id: UUID = UUID(), sourceIdentifier: String?, isVideo: Bool = false) {
        self.isVideo = isVideo
        self.id = id
        data = nil
        self.sourceIdentifier = sourceIdentifier
        state = .waiting
    }
}
