import CoreTransferable
import Foundation
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

@MainActor
protocol JournalPhotoLoading {
    func loadPhoto(from item: PhotosPickerItem) async throws -> Data
}

struct SystemJournalPhotoLoader: JournalPhotoLoading {
    func loadPhoto(from item: PhotosPickerItem) async throws -> Data {
        try Task.checkCancellation()
        guard let photo = try await item.loadTransferable(type: JournalTransferredPhoto.self) else {
            throw JournalPhotoProcessingError.unsupportedImage
        }
        try Task.checkCancellation()
        return photo.data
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
