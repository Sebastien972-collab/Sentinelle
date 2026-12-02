import PhotosUI
import SwiftUI
import XCTest
@testable import Sentinelle

@MainActor
final class JournalDraftTests: XCTestCase {
    func testSuggestionEnrichesDraftWithoutReplacingAuthorsContent() {
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let existingPhoto = Data([1, 2, 3])
        let addedPhoto = Data([4, 5, 6])
        var draft = JournalDraft(
            date: date, title: "Mon titre", text: "Je suis encore contrarié.",
            dailyMood: .angry, imageData: [existingPhoto]
        )
        let existingPhotoID = draft.photos[0].id
        let moment = JournalMoment(kind: .reflection, title: "Une question", reflectionPrompt: "Que retenir ?")

        draft.merge(suggestion(title: "Titre suggéré", images: [addedPhoto], moments: [moment]))

        XCTAssertEqual(draft.title, "Mon titre")
        XCTAssertEqual(draft.text, "Je suis encore contrarié.")
        XCTAssertEqual(draft.date, date)
        XCTAssertEqual(draft.dailyMood, .angry)
        XCTAssertEqual(draft.imageData, [existingPhoto, addedPhoto])
        XCTAssertEqual(draft.photos.first?.id, existingPhotoID)
        XCTAssertEqual(draft.moments, [moment])
    }

    func testLegacySongCoversAppearOnceAndCanBeRemovedWhileKeepingDetails() throws {
        let journal = Journal(date: .now, title: "", text: "", dailyMood: .neutral)
        let art = Data([4, 5])
        let first = JournalMoment(kind: .song, title: "Première chanson", artworkData: art)
        let second = JournalMoment(kind: .song, title: "Deuxième chanson", artworkData: art)
        journal.momentsData = try JSONEncoder().encode([first, second])
        var draft = JournalDraft(journal: journal)
        XCTAssertEqual(draft.imageData, [art])
        XCTAssertEqual(draft.photos.first?.id, journal.mediaPhotos.first?.id)
        draft.photos.removeAll()
        draft.applyMedia(to: journal)
        XCTAssertTrue(journal.mediaPhotos.isEmpty)
        XCTAssertEqual(journal.moments, [first, second])
    }

    func testSuggestionProvidesTitleOnlyWhenAuthorHasNotWrittenOne() {
        var draft = JournalDraft.empty
        draft.title = " \n "
        draft.text = "Mon brouillon"

        draft.merge(suggestion(title: "Une promenade"))

        XCTAssertEqual(draft.title, "Une promenade")
        XCTAssertEqual(draft.text, "Mon brouillon")
    }

    func testRepeatedSuggestionDoesNotDuplicatePhotosOrMomentsWithNewIdentifiers() {
        let photo = Data([7, 8, 9])
        let first = JournalMoment(kind: .song, title: "Morceau", subtitle: "Artiste")
        var second = first
        second.id = UUID()
        var draft = JournalDraft.empty

        draft.merge(suggestion(images: [photo], moments: [first]))
        let retainedPhotoID = draft.photos[0].id
        draft.merge(suggestion(images: [photo, photo], moments: [second]))

        XCTAssertEqual(draft.imageData, [photo])
        XCTAssertEqual(draft.photos.first?.id, retainedPhotoID)
        XCTAssertEqual(draft.moments, [first])
    }

    func testImportAtPhotoLimitKeepsExistingPhotosAndReportsOverflow() {
        let original = (0..<19).map { Data([UInt8($0)]) }
        var draft = JournalDraft(date: .now, title: "", text: "", dailyMood: .neutral, imageData: original)

        let skipped = draft.merge(suggestion(images: [Data([19]), Data([20]), Data([21])]))

        XCTAssertEqual(skipped, 2)
        XCTAssertEqual(draft.imageData, original + [Data([19])])
        XCTAssertEqual(draft.remainingPhotoCapacity, 0)
    }

    func testLegacyEntryAboveNewLimitIsNeverTruncated() {
        let original = (0..<23).map { Data([UInt8($0)]) }
        let journal = Journal(date: .now, title: "Ancienne entrée", text: "", dailyMood: .calm, imageData: original)
        var draft = JournalDraft(journal: journal)
        let identifiers = draft.photos.map(\.id)

        let skipped = draft.merge(suggestion(images: [Data([99])]))

        XCTAssertEqual(skipped, 1)
        XCTAssertEqual(draft.imageData, original)
        XCTAssertEqual(draft.photos.map(\.id), identifiers)
        XCTAssertEqual(draft.remainingPhotoCapacity, 0)
    }

    func testMovingAndRemovingPhotoRetainsIdentityAndOtherPhotoOrder() {
        let viewModel = JournalViewModel()
        viewModel.startCreating()
        viewModel.draft.imageData = [Data([1]), Data([2]), Data([3])]
        let ids = viewModel.draft.photos.map(\.id)

        viewModel.draft.movePhoto(id: ids[2], by: -2)
        viewModel.removePhoto(id: ids[0])

        XCTAssertEqual(viewModel.draft.photos.map(\.id), [ids[2], ids[1]])
        XCTAssertEqual(viewModel.draft.imageData, [Data([3]), Data([2])])
    }

    func testRetryReusesFailedPhotoSlotAndPreservesSelectionOrder() async throws {
        let loader = RetryingPhotoLoader()
        let viewModel = JournalViewModel(photoLoader: loader)
        viewModel.startCreating()
        viewModel.importPhotos([
            PhotosPickerItem(itemIdentifier: "first"),
            PhotosPickerItem(itemIdentifier: "second")
        ])
        let originalIDs = viewModel.draft.photos.map(\.id)
        try await waitForImport(in: viewModel)
        XCTAssertEqual(viewModel.draft.photos.count, 2)
        XCTAssertNil(viewModel.draft.photos[0].data)
        XCTAssertEqual(viewModel.draft.photos[1].data, Data([2]))
        XCTAssertTrue(viewModel.draft.hasUnfinishedPhotos)

        viewModel.retryPhoto(id: originalIDs[0])
        try await waitForImport(in: viewModel)

        XCTAssertEqual(viewModel.draft.photos.map(\.id), originalIDs)
        XCTAssertEqual(viewModel.draft.imageData, [Data([1]), Data([2])])
        XCTAssertFalse(viewModel.draft.hasUnfinishedPhotos)
        XCTAssertEqual(loader.requests, ["first", "second", "first"])
    }

    func testLatePhotoResultCannotModifyANewDraft() async throws {
        let loader = SuspendedPhotoLoader()
        let viewModel = JournalViewModel(photoLoader: loader)
        viewModel.startCreating()
        viewModel.importPhotos([PhotosPickerItem(itemIdentifier: "old-draft")])
        try await waitUntil { loader.continuation != nil }
        viewModel.startCreating()
        viewModel.draft.text = "Nouvelle entrée"

        loader.continuation?.resume(returning: Data([99]))
        loader.continuation = nil
        // The loader deliberately ignores cancellation and returns late. Once it
        // returns on MainActor, the importer consumes that result before this
        // polling task can regain the same actor.
        try await waitUntil { loader.didReturn }

        XCTAssertEqual(viewModel.draft.text, "Nouvelle entrée")
        XCTAssertTrue(viewModel.draft.photos.isEmpty)
        XCTAssertFalse(viewModel.isImportingPhotos)
    }

    private func suggestion(
        title: String = "Moment", images: [Data] = [], moments: [JournalMoment] = []
    ) -> JournalSuggestionImport {
        JournalSuggestionImport(
            title: title, date: Date(timeIntervalSince1970: 1_000),
            imageData: images, moments: moments, warnings: []
        )
    }

    private func waitForImport(in viewModel: JournalViewModel) async throws {
        try await waitUntil { !viewModel.isImportingPhotos }
    }

    private func waitUntil(_ condition: () -> Bool) async throws {
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: .seconds(2))
        while !condition() {
            guard clock.now < deadline else {
                XCTFail("The photo importer did not reach its expected state.")
                throw TestError.timeout
            }
            try await Task.sleep(for: .milliseconds(5))
        }
    }

    private enum TestError: Error { case timeout }
}

@MainActor
private final class RetryingPhotoLoader: JournalPhotoLoading {
    private(set) var requests: [String] = []

    func loadMedia(from item: PhotosPickerItem) async throws -> JournalImportedMedia {
        let identifier = item.itemIdentifier ?? "missing"
        requests.append(identifier)
        if identifier == "first", requests.filter({ $0 == "first" }).count == 1 {
            throw JournalPhotoProcessingError.unsupportedImage
        }
        return .image(identifier == "first" ? Data([1]) : Data([2]))
    }
}

@MainActor
private final class SuspendedPhotoLoader: JournalPhotoLoading {
    var continuation: CheckedContinuation<Data, any Error>?
    private(set) var didReturn = false

    func loadMedia(from item: PhotosPickerItem) async throws -> JournalImportedMedia {
        let data: Data = try await withCheckedThrowingContinuation { continuation = $0 }
        didReturn = true
        return .image(data)
    }
}
