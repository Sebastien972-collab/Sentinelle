import XCTest
@testable import Sentinelle

@MainActor
final class EntryAssistantViewModelTests: XCTestCase {
    func test_selectedModeIsForwardedAndOriginalIsPreserved() async {
        let service = ControlledRephrasingService()
        let model = EntryAssistantViewModel(service: service)
        let entry = JournalEntrySnapshotFactory.make(text: "Je suis pas sûr du tout.")
        let task = Task { await model.rephrase(entry: entry, mode: .correct) }
        await service.waitForRequestCount(1)
        XCTAssertEqual(service.requests[0].mode, .correct)
        service.completeRequest(at: 0, with: "Je ne suis pas sûr du tout.")
        await task.value

        guard case .ready(let result) = model.rephraseState else {
            return XCTFail("Expected a reviewable proposal")
        }
        XCTAssertEqual(result.originalText, entry.text)
        XCTAssertEqual(result.mode, .correct)
        XCTAssertEqual(entry.text, "Je suis pas sûr du tout.")
    }

    func test_cancelPropagatesToGenerationAndIgnoresALateResult() async {
        let service = ControlledRephrasingService()
        let model = EntryAssistantViewModel(service: service)
        let task = Task { await model.rephrase(entry: JournalEntrySnapshotFactory.make(text: "Texte original")) }
        await service.waitForRequestCount(1)
        model.cancel()
        XCTAssertEqual(model.rephraseState, .idle)
        // Le double ignore volontairement l'annulation pour simuler un SDK lent.
        service.completeRequest(at: 0, with: "Résultat tardif")
        await task.value
        XCTAssertTrue(service.wasCancelledOnReturn)
        XCTAssertEqual(model.rephraseState, .idle)
    }

    func test_oldGenerationCannotOverwriteANewerProposal() async {
        let service = ControlledRephrasingService()
        let model = EntryAssistantViewModel(service: service)
        let entry = JournalEntrySnapshotFactory.make(text: "Mon entrée")
        let first = Task { await model.rephrase(entry: entry, mode: .rephrase) }
        await service.waitForRequestCount(1)
        let second = Task { await model.rephrase(entry: entry, mode: .shorten) }
        await service.waitForRequestCount(2)
        service.completeRequest(at: 1, with: "Version courte")
        await second.value
        service.completeRequest(at: 0, with: "Ancienne version")
        await first.value

        guard case .ready(let result) = model.rephraseState else {
            return XCTFail("Expected the newest proposal")
        }
        XCTAssertEqual(result.rephrasedText, "Version courte")
        XCTAssertEqual(result.mode, .shorten)
    }

    func test_disappearanceTaskCancellationPropagatesAndLeavesNoProposal() async {
        let service = ControlledRephrasingService()
        let model = EntryAssistantViewModel(service: service)
        let task = Task { await model.rephrase(entry: JournalEntrySnapshotFactory.make(text: "Mon entrée")) }
        await service.waitForRequestCount(1)
        task.cancel()
        service.completeRequest(at: 0, with: "Résultat")
        await task.value
        XCTAssertTrue(service.wasCancelledOnReturn)
        XCTAssertEqual(model.rephraseState, .idle)
    }

    func test_disabledServiceIsNotCalled() async {
        let service = ControlledRephrasingService()
        service.isRephrasingEnabled = false
        let model = EntryAssistantViewModel(service: service)
        await model.rephrase(entry: JournalEntrySnapshotFactory.make(text: "Mon entrée"))
        XCTAssertTrue(service.requests.isEmpty)
        XCTAssertEqual(model.rephraseState, .error(AssistantError.disabled.localizedDescription))
    }

    func test_unavailableErrorCanBeRetriedWithoutLosingTheOriginal() async {
        let service = ControlledRephrasingService()
        let model = EntryAssistantViewModel(service: service)
        let entry = JournalEntrySnapshotFactory.make(text: "Mon entrée reste ici")
        let first = Task { await model.rephrase(entry: entry) }
        await service.waitForRequestCount(1)
        service.failRequest(at: 0, with: AssistantError.modelNotReady)
        await first.value
        XCTAssertEqual(model.rephraseState, .error(AssistantError.modelNotReady.localizedDescription))

        let retry = Task { await model.rephrase(entry: entry) }
        await service.waitForRequestCount(2)
        service.completeRequest(at: 1, with: "Mon entrée reste ici.")
        await retry.value
        guard case .ready(let result) = model.rephraseState else {
            return XCTFail("Expected a proposal after retry")
        }
        XCTAssertEqual(result.originalText, entry.text)
    }
}

@MainActor
private final class ControlledRephrasingService: JournalRephrasing {
    struct Request {
        let entry: JournalEntrySnapshot
        let mode: JournalRewriteMode
        let continuation: CheckedContinuation<String, Error>
    }

    var isRephrasingEnabled = true
    private(set) var requests: [Request] = []
    private(set) var wasCancelledOnReturn = false
    private var requestObserver: (count: Int, continuation: CheckedContinuation<Void, Never>)?

    func rephraseEntry(_ entry: JournalEntrySnapshot, mode: JournalRewriteMode) async throws -> WellbeingRephraseResult {
        let text = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<String, Error>) in
            requests.append(Request(entry: entry, mode: mode, continuation: continuation))
            if let observer = requestObserver, requests.count >= observer.count {
                requestObserver = nil
                observer.continuation.resume()
            }
        }
        wasCancelledOnReturn = Task.isCancelled
        return WellbeingRephraseResult(originalText: entry.text, rephrasedText: text, source: .appleIntelligence, mode: mode)
    }

    func waitForRequestCount(_ count: Int) async {
        guard requests.count < count else { return }
        await withCheckedContinuation { continuation in
            requestObserver = (count, continuation)
        }
    }

    func completeRequest(at index: Int, with text: String) {
        requests[index].continuation.resume(returning: text)
    }

    func failRequest(at index: Int, with error: Error) {
        requests[index].continuation.resume(throwing: error)
    }
}
