import SwiftData
import XCTest
@testable import Sentinelle

@MainActor
final class JournalPersistenceTests: XCTestCase {
    func testPhotosAndEnrichedMomentsSurviveReopeningStore() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storeURL = directory.appendingPathComponent("journal.store")
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let photos = [Data([1, 2, 3]), Data([4, 5, 6])]
        let moments = [
            JournalMoment(
                kind: .location, title: "Parc", date: date,
                coordinate: .init(latitude: 48.8566, longitude: 2.3522)
            ),
            JournalMoment(
                kind: .reflection, title: "Une question", reflectionPrompt: "Que retenir de cette journée ?"
            ),
            JournalMoment(
                kind: .stateOfMind, title: "Mon état d’esprit", date: date,
                stateOfMind: .init(valence: -0.5, kind: 1, classification: 2, labels: [1], associations: [2])
            )
        ]
        let draft = JournalDraft(
            date: date, title: "Une journée", text: "Mon texte est conservé.",
            dailyMood: .sad, imageData: photos, moments: moments
        )

        try write(draft, to: storeURL)
        let saved = try readSingleEntry(from: storeURL)

        XCTAssertEqual(saved.date, date)
        XCTAssertEqual(saved.title, draft.title)
        XCTAssertEqual(saved.text, draft.text)
        XCTAssertEqual(saved.dailyMood, .sad)
        XCTAssertEqual(saved.photos, photos)
        XCTAssertEqual(saved.moments, moments)
    }

    func testEntryWithoutMomentsRemainsEditableAfterReopeningStore() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storeURL = directory.appendingPathComponent("legacy-entry.store")
        let draft = JournalDraft(
            date: .now, title: "Entrée existante", text: "Mon journal", dailyMood: .neutral,
            imageData: [Data([10])]
        )

        try write(draft, to: storeURL)
        try editTitle(in: storeURL, to: "Titre modifié")
        let saved = try readSingleEntry(from: storeURL)

        XCTAssertEqual(saved.title, "Titre modifié")
        XCTAssertEqual(saved.text, "Mon journal")
        XCTAssertEqual(saved.photos, [Data([10])])
        XCTAssertTrue(saved.moments.isEmpty)
        XCTAssertNil(saved.rawMoments)
    }

    func testUndecodableFuturePayloadIsPreservedWhenEditingOnlyTitle() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storeURL = directory.appendingPathComponent("future-entry.store")
        let futurePayload = Data(#"{"schemaVersion":99,"futureMoment":{"value":"preserve me"}}"#.utf8)
        try autoreleasepool {
            let container = try makeContainer(at: storeURL)
            let context = ModelContext(container)
            let journal = Journal(date: .now, title: "Avant", text: "Texte original", dailyMood: .calm)
            journal.momentsData = futurePayload
            context.insert(journal)
            try context.save()
        }

        try editTitle(in: storeURL, to: "Après")
        let saved = try readSingleEntry(from: storeURL)

        XCTAssertEqual(saved.title, "Après")
        XCTAssertEqual(saved.text, "Texte original")
        XCTAssertEqual(saved.rawMoments, futurePayload)
        XCTAssertTrue(saved.moments.isEmpty)
    }

    func testMixedMediaKeepOrderAndPayloadAcrossRelaunchAndRemoval() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("mixed.store")
        let movieID = UUID()
        let bytes = Data([13, 14])
        let poster = Data([15, 16])
        try autoreleasepool {
            let context = ModelContext(try makeContainer(at: url))
            let viewModel = JournalViewModel()
            viewModel.startCreating()
            viewModel.draft.imageData = [Data([1]), Data([2])]
            let file = JournalVideoImport(data: bytes, posterData: poster, fileExtension: "mp4")
            viewModel.draft.photos.insert(JournalPhoto(video: JournalVideo(id: movieID, imported: file)), at: 1)
            XCTAssertTrue(viewModel.saveDraft(modelContext: context))
        }
        try autoreleasepool {
            let context = ModelContext(try makeContainer(at: url))
            let journal = try XCTUnwrap(context.fetch(FetchDescriptor<Journal>()).first)
            XCTAssertEqual(journal.imageData, [Data([1]), Data([2])])
            let photos = journal.mediaPhotos
            XCTAssertEqual(photos.compactMap(\.data), [Data([1]), poster, Data([2])])
            let video = try XCTUnwrap(photos[1].video)
            XCTAssertEqual(video.id, movieID)
            XCTAssertEqual(video.data, bytes)
            XCTAssertEqual(video.fileExtension, "mp4")
            let viewModel = JournalViewModel()
            viewModel.startEditing(journal)
            viewModel.removePhoto(id: movieID)
            XCTAssertTrue(viewModel.saveDraft(modelContext: context))
        }
        let context = ModelContext(try makeContainer(at: url))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<JournalVideo>()), 0)
        let journal = try XCTUnwrap(context.fetch(FetchDescriptor<Journal>()).first)
        XCTAssertEqual(journal.mediaPhotos.compactMap(\.data), [Data([1]), Data([2])])
    }

    private func write(_ draft: JournalDraft, to storeURL: URL) throws {
        try autoreleasepool {
            let container = try makeContainer(at: storeURL)
            let context = ModelContext(container)
            let journal = Journal(
                date: draft.date, title: draft.title, text: draft.text,
                dailyMood: draft.dailyMood, imageData: draft.imageData
            )
            journal.momentsData = try draft.encodedMoments()
            context.insert(journal)
            try context.save()
        }
    }

    private func editTitle(in storeURL: URL, to title: String) throws {
        try autoreleasepool {
            let container = try makeContainer(at: storeURL)
            let context = ModelContext(container)
            let journal = try XCTUnwrap(context.fetch(FetchDescriptor<Journal>()).first)
            var draft = JournalDraft(journal: journal)
            draft.title = title
            journal.title = draft.title
            journal.momentsData = try draft.encodedMoments()
            try context.save()
        }
    }

    private func readSingleEntry(from storeURL: URL) throws -> SavedEntry {
        try autoreleasepool {
            let container = try makeContainer(at: storeURL)
            let context = ModelContext(container)
            let entries = try context.fetch(FetchDescriptor<Journal>())
            XCTAssertEqual(entries.count, 1)
            let journal = try XCTUnwrap(entries.first)
            return SavedEntry(
                date: journal.date, title: journal.title, text: journal.text,
                dailyMood: MoodType(rawValue: journal.dailyMood), photos: journal.imageData,
                moments: journal.moments, rawMoments: journal.momentsData
            )
        }
    }

    private func makeContainer(at url: URL) throws -> ModelContainer {
        let schema = Schema([Journal.self, JournalVideo.self])
        let configuration = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    private func temporaryDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("SentinellePersistenceTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private struct SavedEntry {
        var date: Date
        var title: String
        var text: String
        var dailyMood: MoodType?
        var photos: [Data]
        var moments: [JournalMoment]
        var rawMoments: Data?
    }
}
