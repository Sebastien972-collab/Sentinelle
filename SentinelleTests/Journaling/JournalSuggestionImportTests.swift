import Foundation
import XCTest
@testable import Sentinelle

final class JournalSuggestionImportTests: XCTestCase {
    func test_roundTripPreservesSharedStateAndMetadata() throws {
        let moment = JournalMoment(
            kind: .stateOfMind,
            title: "Mon ressenti",
            date: Date(timeIntervalSince1970: 1_700_000_000),
            stateOfMind: .init(valence: -0.75, kind: 1, classification: 1, labels: [7, 12], associations: [2, 9]),
            artworkData: Data([1, 2, 3])
        )
        let data = try JSONEncoder().encode([moment])
        let decoded = try JSONDecoder().decode([JournalMoment].self, from: data)

        XCTAssertEqual(decoded, [moment])
        XCTAssertEqual(decoded.first?.stateOfMind?.valence, -0.75)
        XCTAssertEqual(decoded.first?.stateOfMind?.labels, [7, 12])
    }

    func test_unknownMomentKindDoesNotDiscardItsInformation() throws {
        let original = JournalMoment(kind: .event, title: "Un moment partagé", subtitle: "Détails conservés")
        let data = try JSONEncoder().encode(original)
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        object["kind"] = "future-system-suggestion"
        let decoded = try JSONDecoder().decode(JournalMoment.self, from: JSONSerialization.data(withJSONObject: object))

        XCTAssertEqual(decoded.kind, .other)
        XCTAssertEqual(decoded.title, original.title)
        XCTAssertEqual(decoded.subtitle, original.subtitle)
    }

    func test_duplicateMomentComparisonIgnoresOnlyIdentity() {
        let first = JournalMoment(kind: .reflection, title: "Réflexion", reflectionPrompt: "Que retenir ?")
        var repeated = first
        repeated.id = UUID()
        XCTAssertTrue(first.hasSameContent(as: repeated))

        repeated.reflectionPrompt = "Que changer ?"
        XCTAssertFalse(first.hasSameContent(as: repeated))
    }

    func test_importPreservesOrderAndSkipsFailuresAndExactDuplicates() async throws {
        let importer = JournalSuggestionImporter(loadImage: { url in
            if url.lastPathComponent == "failed" { throw ImportFailure.unavailable }
            return Data(url.lastPathComponent.utf8)
        })
        let content = JournalSuggestionContent(
            title: "Photos du jour",
            photoURLs: ["first", "failed", "second", "first"].map { URL(fileURLWithPath: "/temporary/\($0)") }
        )

        let result = try await importer.importContent(content)

        XCTAssertEqual(result.imageData, [Data("first".utf8), Data("second".utf8)])
        XCTAssertEqual(result.warnings.count, 1)
    }

    func test_failedArtworkKeepsTheSharedMoment() async throws {
        let importer = JournalSuggestionImporter(loadArtwork: { _ in throw ImportFailure.unavailable })
        let moment = JournalMoment(kind: .song, title: "Titre partagé", subtitle: "Artiste partagé")
        let content = JournalSuggestionContent(
            title: "Musique",
            moments: [.init(value: moment, artworkURL: URL(fileURLWithPath: "/temporary/artwork"))]
        )

        let result = try await importer.importContent(content)

        XCTAssertEqual(result.moments, [moment])
        XCTAssertNil(result.moments.first?.artworkData)
        XCTAssertEqual(result.warnings.count, 1)
    }

    func test_importHonorsImageCapacityWithoutDroppingOtherMoments() async throws {
        let importer = JournalSuggestionImporter(loadImage: { url in Data(url.lastPathComponent.utf8) })
        let moment = JournalMoment(kind: .location, title: "Lieu", coordinate: .init(latitude: 48.8, longitude: 2.3))
        let content = JournalSuggestionContent(
            title: "Sortie",
            photoURLs: [URL(fileURLWithPath: "/first"), URL(fileURLWithPath: "/second")],
            moments: [.init(value: moment, artworkURL: nil)]
        )

        let result = try await importer.importContent(content, maximumImageCount: 1)

        XCTAssertEqual(result.imageData, [Data("first".utf8)])
        XCTAssertEqual(result.moments, [moment])
        XCTAssertEqual(result.warnings.count, 1)
    }

    func test_cancelledImportDoesNotReturnAPartialResult() async {
        let importer = JournalSuggestionImporter(loadImage: { _ in throw CancellationError() })
        let content = JournalSuggestionContent(title: "Moment", photoURLs: [URL(fileURLWithPath: "/photo")])

        do {
            _ = try await importer.importContent(content)
            XCTFail("Cancellation must propagate to keep the draft unchanged.")
        } catch is CancellationError {
            // Expected: the caller applies only a completed value snapshot.
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_importResultNeverPersistsTemporaryMediaURLs() async throws {
        let importer = JournalSuggestionImporter(loadArtwork: { _ in Data([8, 9]) })
        let content = JournalSuggestionContent(
            title: "Musique",
            moments: [.init(
                value: JournalMoment(kind: .song, title: "Titre"),
                artworkURL: URL(fileURLWithPath: "/private/temporary/shared-artwork.jpg")
            )]
        )
        let result = try await importer.importContent(content)
        let encoded = try JSONEncoder().encode(result.moments)

        XCTAssertFalse(String(decoding: encoded, as: UTF8.self).contains("/private/temporary"))
        XCTAssertEqual(result.moments.first?.artworkData, Data([8, 9]))
    }

    func test_albumCoverBecomesOneGalleryPhotoAndRetainsBothSongDetails() async throws {
        let artwork = URL(fileURLWithPath: "/shared/album.jpg")
        let bytes = Data([1, 2, 3])
        let importer = JournalSuggestionImporter(loadArtwork: { _ in bytes })
        let first = JournalMoment(kind: .song, title: "Track one", songArtist: "Artist", songAlbum: "Album")
        let second = JournalMoment(kind: .song, title: "Track two", songArtist: "Artist", songAlbum: "Album")
        let content = JournalSuggestionContent(title: "Album", moments: [
            .init(value: first, artworkURL: artwork), .init(value: second, artworkURL: artwork)
        ])

        let result = try await importer.importContent(content)

        XCTAssertEqual(result.imageData, [bytes])
        XCTAssertEqual(result.moments.map(\.artworkData), [bytes, bytes])
        XCTAssertEqual(result.moments.map(\.title), ["Track one", "Track two"])
        XCTAssertEqual(result.moments.first?.songArtist, "Artist")
        XCTAssertTrue(result.warnings.isEmpty)
    }

    func test_videoImportKeepsPlayableDataAndPosterDespiteFailedSibling() async throws {
        let video = JournalVideoImport(data: Data([1, 2, 3]), posterData: Data([4]), fileExtension: "mov")
        let importer = JournalSuggestionImporter(loadVideo: { url in
            guard url.lastPathComponent == "playable" else { throw ImportFailure.unavailable }
            return video
        })
        let content = JournalSuggestionContent(title: "Vidéos", videoURLs: [
            URL(fileURLWithPath: "/failed"), URL(fileURLWithPath: "/playable")
        ])

        let result = try await importer.importContent(content)

        XCTAssertEqual(result.videos, [video])
        XCTAssertEqual(result.warnings.count, 1)
    }

    private enum ImportFailure: Error {
        case unavailable
    }
}
