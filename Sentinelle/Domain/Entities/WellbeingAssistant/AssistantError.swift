import Foundation

enum AssistantError: LocalizedError, Equatable {
    case disabled
    case unavailable
    case notEnoughContent

    var errorDescription: String? {
        switch self {
        case .disabled:        return "L'assistant est désactivé."
        case .unavailable:     return "L'assistant n'est pas disponible actuellement."
        case .notEnoughContent: return "Pas encore assez d'éléments pour proposer une analyse."
        }
    }
}
