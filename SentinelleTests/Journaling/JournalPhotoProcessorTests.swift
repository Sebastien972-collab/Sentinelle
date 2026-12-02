import ImageIO
import UIKit
import UniformTypeIdentifiers
import XCTest
@testable import Sentinelle

@MainActor
final class JournalPhotoProcessorTests: XCTestCase {
    func testLargePhotoFitsDisplayBudgetAndPreservesAspectRatio() async throws {
        let source = try imageData(width: 4_096, height: 1_024)

        let result = try await JournalPhotoProcessor.process(data: source)
        let image = try decodedImage(result)

        XCTAssertLessThanOrEqual(max(image.width, image.height), 2_048)
        XCTAssertEqual(Double(image.width) / Double(image.height), 4, accuracy: 0.02)
        XCTAssertGreaterThan(image.width, 0)
    }

    func testSmallPhotoIsNotUpscaled() async throws {
        let source = try imageData(width: 120, height: 80)

        let result = try await JournalPhotoProcessor.process(data: source)
        let image = try decodedImage(result)

        XCTAssertEqual(image.width, 120)
        XCTAssertEqual(image.height, 80)
    }

    func testThumbnailUsesRequestedPixelBudget() async throws {
        let source = try imageData(width: 1_600, height: 800)

        let result = try await JournalPhotoProcessor.thumbnail(data: source, maximumPixelSize: 240)
        let image = try decodedImage(result)

        XCTAssertLessThanOrEqual(max(image.width, image.height), 240)
        XCTAssertEqual(Double(image.width) / Double(image.height), 2, accuracy: 0.02)
    }

    func testExifOrientationIsAppliedAndLocationMetadataIsRemoved() async throws {
        let image = try decodedImage(imageData(width: 300, height: 150))
        let encoded = NSMutableData()
        let destination = try XCTUnwrap(CGImageDestinationCreateWithData(
            encoded as CFMutableData, UTType.jpeg.identifier as CFString, 1, nil
        ))
        CGImageDestinationAddImage(destination, image, [
            kCGImagePropertyOrientation: 6,
            kCGImagePropertyGPSDictionary: [
                kCGImagePropertyGPSLatitude: 48.8566,
                kCGImagePropertyGPSLatitudeRef: "N",
                kCGImagePropertyGPSLongitude: 2.3522,
                kCGImagePropertyGPSLongitudeRef: "E"
            ]
        ] as CFDictionary)
        XCTAssertTrue(CGImageDestinationFinalize(destination))

        let result = try await JournalPhotoProcessor.process(data: encoded as Data)
        let normalized = try decodedImage(result)
        let source = try XCTUnwrap(CGImageSourceCreateWithData(result as CFData, nil))
        let properties = try XCTUnwrap(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any])

        XCTAssertEqual(normalized.width, 150)
        XCTAssertEqual(normalized.height, 300)
        XCTAssertNil(properties[kCGImagePropertyGPSDictionary as String])
    }

    func testLocalFileCanBeConsumedWithoutPersistingItsURL() async throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("photo-test-\(UUID()).jpg")
        defer { try? FileManager.default.removeItem(at: url) }
        try imageData(width: 320, height: 200).write(to: url)

        let result = try await JournalPhotoProcessor.process(fileURL: url)
        try FileManager.default.removeItem(at: url)
        let image = try decodedImage(result)

        XCTAssertEqual(image.width, 320)
        XCTAssertEqual(image.height, 200)
    }

    func testInvalidBytesAreRejected() async {
        do {
            _ = try await JournalPhotoProcessor.process(data: Data("not an image".utf8))
            XCTFail("Invalid image data must fail import.")
        } catch let error as JournalPhotoProcessingError {
            guard case .unsupportedImage = error else {
                return XCTFail("Unexpected error: \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testRemoteURLIsRejectedWithoutDownloading() async throws {
        let url = try XCTUnwrap(URL(string: "https://example.invalid/private-photo.jpg"))
        do {
            _ = try await JournalPhotoProcessor.process(fileURL: url)
            XCTFail("The file importer must not fetch remote URLs.")
        } catch let error as JournalPhotoProcessingError {
            guard case .unsupportedImage = error else {
                return XCTFail("Unexpected error: \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    private func imageData(width: Int, height: Int) throws -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let size = CGSize(width: CGFloat(width), height: CGFloat(height))
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.systemBlue.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
        return try XCTUnwrap(image.jpegData(compressionQuality: 0.95))
    }

    private func decodedImage(_ data: Data) throws -> CGImage {
        let source = try XCTUnwrap(CGImageSourceCreateWithData(data as CFData, nil))
        return try XCTUnwrap(CGImageSourceCreateImageAtIndex(source, 0, nil))
    }
}
