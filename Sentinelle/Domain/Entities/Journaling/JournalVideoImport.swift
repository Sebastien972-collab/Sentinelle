import AVFoundation
import CryptoKit
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Consume the temporary picker URL before returning from its transfer callback.
struct JournalVideoImport: Codable, Equatable, Sendable {
    static let maximumFileBytes = 50 * 1_024 * 1_024
    static let maximumTotalBytes = 100 * 1_024 * 1_024

    let data: Data
    let posterData: Data
    let fileExtension: String
    let fingerprint: Data

    init(data: Data, posterData: Data, fileExtension: String) {
        self.data = data
        self.posterData = posterData
        self.fileExtension = fileExtension
        fingerprint = Data(SHA256.hash(data: data))
    }

    static func load(fileURL: URL) async throws -> Self {
        try Task.checkCancellation()
        guard fileURL.isFileURL,
              let byteCount = try fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize,
              byteCount > 0 else { throw JournalVideoError.unreadable }
        guard byteCount <= maximumFileBytes else { throw JournalVideoError.oversized }
        let asset = AVURLAsset(url: fileURL)
        guard try await asset.load(.isPlayable), !(try await asset.loadTracks(withMediaType: .video)).isEmpty else {
            throw JournalVideoError.unreadable
        }
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 960, height: 960)
        let frame = try await generator.image(at: .zero).image
        let poster = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            poster as CFMutableData, UTType.jpeg.identifier as CFString, 1, nil
        ) else { throw JournalVideoError.unreadable }
        CGImageDestinationAddImage(destination, frame, [kCGImageDestinationLossyCompressionQuality: 0.8] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { throw JournalVideoError.unreadable }
        try Task.checkCancellation()
        let bytes = try Data(contentsOf: fileURL)
        guard bytes.count <= maximumFileBytes else { throw JournalVideoError.oversized }
        let ext = fileURL.pathExtension.lowercased()
        let movieExtension = UTType(filenameExtension: ext)?.conforms(to: .movie) == true ? ext : "mov"
        return Self(data: bytes, posterData: poster as Data, fileExtension: movieExtension)
    }
}

enum JournalVideoError: LocalizedError {
    case oversized, unreadable, entryLimit

    var errorDescription: String? {
        switch self {
        case .oversized: String(localized: "Cette vidéo dépasse la limite de 50 Mo.")
        case .unreadable: String(localized: "Cette vidéo ne peut pas être lue.")
        case .entryLimit: String(localized: "Les vidéos de cette entrée peuvent totaliser jusqu’à 100 Mo.")
        }
    }
}
