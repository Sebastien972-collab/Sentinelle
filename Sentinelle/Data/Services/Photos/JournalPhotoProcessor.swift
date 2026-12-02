import Foundation
import ImageIO
import UniformTypeIdentifiers

enum JournalPhotoProcessingError: LocalizedError {
    case unsupportedImage
    case oversizedFile

    var errorDescription: String? {
        switch self {
        case .unsupportedImage:
            String(localized: "Cette photo ne peut pas être importée. Essayez une autre image.")
        case .oversizedFile:
            String(localized: "Cette photo est trop volumineuse. Choisissez une version plus légère.")
        }
    }
}

/// ImageIO downsamples directly from encoded bytes/files, without decoding the
/// full original through UIImage. The worker serializes CPU and disk work away
/// from the main actor. Only the normalized image is kept by SwiftData.
enum JournalPhotoProcessor {
    private static let worker = Worker()

    static func process(data: Data) async throws -> Data {
        try await worker.process(data: data, maximumPixelSize: 2_048)
    }

    static func process(fileURL: URL, maximumPixelSize: Int = 2_048) async throws -> Data {
        try await worker.process(fileURL: fileURL, maximumPixelSize: min(max(maximumPixelSize, 64), 2_048))
    }

    static func thumbnail(data: Data, maximumPixelSize: Int) async throws -> Data {
        try await worker.process(data: data, maximumPixelSize: min(max(maximumPixelSize, 64), 2_048))
    }

    private actor Worker {
        private let maximumFileBytes = 50 * 1_024 * 1_024

        func process(fileURL: URL, maximumPixelSize: Int) throws -> Data {
            try Task.checkCancellation()
            guard fileURL.isFileURL else { throw JournalPhotoProcessingError.unsupportedImage }
            let size = try fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
            guard size <= maximumFileBytes else { throw JournalPhotoProcessingError.oversizedFile }
            guard let source = CGImageSourceCreateWithURL(fileURL as CFURL, sourceOptions) else {
                throw JournalPhotoProcessingError.unsupportedImage
            }
            return try encodeThumbnail(source: source, maximumPixelSize: maximumPixelSize)
        }

        func process(data: Data, maximumPixelSize: Int) throws -> Data {
            try Task.checkCancellation()
            guard data.count <= maximumFileBytes else { throw JournalPhotoProcessingError.oversizedFile }
            guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions) else {
                throw JournalPhotoProcessingError.unsupportedImage
            }
            return try encodeThumbnail(source: source, maximumPixelSize: maximumPixelSize)
        }

        private var sourceOptions: CFDictionary {
            [kCGImageSourceShouldCache: false] as CFDictionary
        }

        private func encodeThumbnail(source: CGImageSource, maximumPixelSize: Int) throws -> Data {
            let options: CFDictionary = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: maximumPixelSize,
                kCGImageSourceShouldCacheImmediately: true
            ] as CFDictionary
            let primaryIndex = CGImageSourceGetPrimaryImageIndex(source)
            guard let image = CGImageSourceCreateThumbnailAtIndex(source, primaryIndex, options) else {
                throw JournalPhotoProcessingError.unsupportedImage
            }
            try Task.checkCancellation()
            let bytes = NSMutableData()
            guard let destination = CGImageDestinationCreateWithData(
                bytes as CFMutableData, UTType.jpeg.identifier as CFString, 1, nil
            ) else { throw JournalPhotoProcessingError.unsupportedImage }
            // Deliberately omit the original EXIF/GPS metadata.
            CGImageDestinationAddImage(destination, image, [
                kCGImageDestinationLossyCompressionQuality: 0.88
            ] as CFDictionary)
            guard CGImageDestinationFinalize(destination) else {
                throw JournalPhotoProcessingError.unsupportedImage
            }
            try Task.checkCancellation()
            return bytes as Data
        }
    }
}
