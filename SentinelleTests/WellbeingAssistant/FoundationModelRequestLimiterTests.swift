import XCTest
@testable import Sentinelle

final class FoundationModelRequestLimiterTests: XCTestCase {
    func test_cancellingAWaitingRequestFinishesWithoutWaitingForTheActiveGeneration() async throws {
        let limiter = FoundationModelRequestLimiter()
        let gate = GenerationGate()
        let activeStarted = expectation(description: "Active generation entered the limiter")
        let active = Task {
            try await limiter.perform {
                activeStarted.fulfill()
                await gate.wait()
                return "first"
            }
        }
        await fulfillment(of: [activeStarted], timeout: 2)

        let waiting = Task {
            try await limiter.perform {
                XCTFail("A cancelled queued request must never invoke the model")
                return "second"
            }
        }
        await Task.yield()
        waiting.cancel()
        let cancelled = expectation(description: "Waiting generation cancelled promptly")
        let observation = Task {
            do {
                _ = try await waiting.value
                XCTFail("Expected cancellation")
            } catch is CancellationError {
                // Expected.
            } catch {
                XCTFail("Unexpected error: \(error)")
            }
            cancelled.fulfill()
        }
        await fulfillment(of: [cancelled], timeout: 2)
        await gate.release()
        _ = try await active.value
        await observation.value
        let next = try await limiter.perform { "third" }
        XCTAssertEqual(next, "third")
    }

    func test_failedGenerationReleasesTheSlotForTheNextRequest() async throws {
        let limiter = FoundationModelRequestLimiter()
        do {
            let _: String = try await limiter.perform { throw AssistantError.generationFailed }
            XCTFail("Expected generation failure")
        } catch let error as AssistantError {
            XCTAssertEqual(error, .generationFailed)
        }
        let result = try await limiter.perform { "next" }
        XCTAssertEqual(result, "next")
    }
}

private actor GenerationGate {
    private var continuation: CheckedContinuation<Void, Never>?
    private var isReleased = false

    func wait() async {
        guard !isReleased else { return }
        await withCheckedContinuation { continuation = $0 }
    }

    func release() {
        isReleased = true
        continuation?.resume()
        continuation = nil
    }
}
