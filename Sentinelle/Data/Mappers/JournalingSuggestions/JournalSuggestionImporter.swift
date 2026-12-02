import Foundation

/// The file-processing boundary can be replaced in tests without constructing system picker types.
struct JournalSuggestionImporter: Sendable {
    typealias ImageLoader = @Sendable (URL) async throws -> Data

    private let loadImage: ImageLoader
    private let loadArtwork: ImageLoader

    init(loadImage: ImageLoader? = nil, loadArtwork: ImageLoader? = nil) {
        self.loadImage = loadImage ?? { url in
            guard url.isFileURL else { throw JournalSuggestionImageError.nonLocalResource }
            return try await JournalPhotoProcessor.process(fileURL: url)
        }
        self.loadArtwork = loadArtwork ?? loadImage ?? { url in
            guard url.isFileURL else { throw JournalSuggestionImageError.nonLocalResource }
            return try await JournalPhotoProcessor.process(fileURL: url, maximumPixelSize: 512)
        }
    }

    func importContent(
        _ content: JournalSuggestionContent,
        maximumImageCount: Int = 20
    ) async throws -> JournalSuggestionImport {
        try Task.checkCancellation()
        var result = JournalSuggestionImport(
            title: content.title,
            date: content.date,
            imageData: [],
            moments: [],
            warnings: content.warnings
        )

        // Sequential reads preserve picker order and bound decoding memory to one media item.
        for url in content.photoURLs {
            try Task.checkCancellation()
            guard result.imageData.count < max(0, maximumImageCount) else {
                result.warnings.append(String(localized: "La limite de photos a été atteinte. Certaines photos du moment n’ont pas été ajoutées."))
                break
            }
            do {
                let data = try await loadImage(url)
                try Task.checkCancellation()
                guard !data.isEmpty else { throw JournalSuggestionImageError.emptyResource }
                if !result.imageData.contains(data) { result.imageData.append(data) }
            } catch {
                try Task.checkCancellation()
                if error is CancellationError { throw error }
                result.warnings.append(String(localized: "Une photo du moment n’a pas pu être importée. Les autres éléments ont été conservés."))
            }
        }

        for item in content.moments {
            try Task.checkCancellation()
            var moment = item.value
            if let url = item.artworkURL {
                do {
                    let data = try await loadArtwork(url)
                    try Task.checkCancellation()
                    guard !data.isEmpty else { throw JournalSuggestionImageError.emptyResource }
                    moment.artworkData = data
                } catch {
                    try Task.checkCancellation()
                    if error is CancellationError { throw error }
                    result.warnings.append(String(localized: "Une illustration du moment n’a pas pu être importée. Ses informations ont été conservées."))
                }
            }
            if !result.moments.contains(where: { $0.hasSameContent(as: moment) }) {
                result.moments.append(moment)
            }
        }

        var seenWarnings = Set<String>()
        result.warnings = result.warnings.filter { seenWarnings.insert($0).inserted }
        return result
    }
}

private enum JournalSuggestionImageError: Error {
    case nonLocalResource
    case emptyResource
}
