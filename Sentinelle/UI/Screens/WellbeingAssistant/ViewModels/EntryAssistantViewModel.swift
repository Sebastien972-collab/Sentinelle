import Foundation
import Observation

@MainActor
@Observable
final class EntryAssistantViewModel {

    enum RephraseState: Equatable {
        case idle
        case loading
        case ready(WellbeingRephraseResult)
        case error(String)
    }

    private let service: any JournalRephrasing
    @ObservationIgnored private var generationTask: Task<WellbeingRephraseResult, Error>?
    @ObservationIgnored private var generationID: UUID?
    private(set) var rephraseState: RephraseState = .idle

    init(service: any JournalRephrasing) {
        self.service = service
    }

    deinit {
        generationTask?.cancel()
    }

    var isRephrasingEnabled: Bool { service.isRephrasingEnabled }

    func rephrase(entry: JournalEntrySnapshot, mode: JournalRewriteMode = .rephrase) async {
        guard !Task.isCancelled else { return }
        cancel()
        guard isRephrasingEnabled else {
            rephraseState = .error(AssistantError.disabled.localizedDescription)
            return
        }
        let id = UUID()
        generationID = id
        rephraseState = .loading
        let service = self.service
        let task = Task { try await service.rephraseEntry(entry, mode: mode) }
        generationTask = task

        do {
            let result = try await withTaskCancellationHandler {
                try await task.value
            } onCancel: {
                task.cancel()
            }
            // Une tâche annulée peut se terminer tardivement. Elle ne doit pas
            // remplacer une nouvelle proposition ou rouvrir l'état après fermeture.
            guard generationID == id else { return }
            try Task.checkCancellation()
            rephraseState = .ready(result)
        } catch {
            guard generationID == id else { return }
            if Task.isCancelled || error is CancellationError {
                rephraseState = .idle
            } else {
                let message = (error as? AssistantError ?? .generationFailed).localizedDescription
                rephraseState = .error(message)
            }
        }
        if generationID == id {
            generationTask = nil
            generationID = nil
        }
    }

    func cancel() {
        generationID = nil
        generationTask?.cancel()
        generationTask = nil
        rephraseState = .idle
    }

    func reset() {
        cancel()
    }
}
