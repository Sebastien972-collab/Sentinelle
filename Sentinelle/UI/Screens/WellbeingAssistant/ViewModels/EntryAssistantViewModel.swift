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

    private let service: WellbeingAssistantService
    private(set) var rephraseState: RephraseState = .idle

    init(service: WellbeingAssistantService) {
        self.service = service
    }

    var isAssistantEnabled: Bool { service.preferences.isEnabled }
    var isRephrasingEnabled: Bool { service.preferences.isEnabled && service.preferences.enableRephrasing }

    func rephrase(entry: JournalEntrySnapshot) async {
        guard isAssistantEnabled else { return }
        rephraseState = .loading
        do {
            let result = try await service.rephraseEntry(entry)
            rephraseState = .ready(result)
        } catch let error as AssistantError {
            rephraseState = .error(error.localizedDescription)
        } catch {
            rephraseState = .error(error.localizedDescription)
        }
    }

    func reset() {
        rephraseState = .idle
    }
}
