import CoreTransferable
import Foundation
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

enum JournalImportedMedia {
    case image(Data)
    case video(JournalVideoImport)
}

@MainActor
protocol JournalPhotoLoading {
    func loadMedia(from item: PhotosPickerItem) async throws -> JournalImportedMedia
}

extension PhotosPickerItem {
    var isJournalVideo: Bool {
        supportedContentTypes.contains { $0.conforms(to: .movie) } &&
        !supportedContentTypes.contains { $0.conforms(to: .image) }
    }
}

struct SystemJournalPhotoLoader: JournalPhotoLoading {
    func loadMedia(from item: PhotosPickerItem) async throws -> JournalImportedMedia {
        try Task.checkCancellation()
        if item.isJournalVideo {
            guard let video = try await item.loadTransferable(type: JournalTransferredVideo.self) else {
                throw JournalVideoError.unreadable
            }
            return .video(video.imported)
        }
        guard let photo = try await item.loadTransferable(type: JournalTransferredPhoto.self) else {
            throw JournalPhotoProcessingError.unsupportedImage
        }
        return .image(photo.data)
    }
}

private struct JournalTransferredVideo: Transferable, Sendable {
    let imported: JournalVideoImport

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(importedContentType: .movie) { received in
            JournalTransferredVideo(imported: try await JournalVideoImport.load(fileURL: received.file))
        }
    }
}

/// Consume the temporary file inside the transfer closure; persist only the
/// resulting bytes, never the temporary Photos/iCloud URL.
private struct JournalTransferredPhoto: Transferable, Sendable {
    let data: Data

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(importedContentType: .image) { received in
            let data = try await JournalPhotoProcessor.process(fileURL: received.file)
            return JournalTransferredPhoto(data: data)
        }
        DataRepresentation(importedContentType: .image) { data in
            let normalized = try await JournalPhotoProcessor.process(data: data)
            return JournalTransferredPhoto(data: normalized)
        }
    }
}
