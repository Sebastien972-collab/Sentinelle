import Foundation

enum EmotionalTone: String, Codable, CaseIterable, Hashable {
    case calm
    case warm
    case energised
    case mixed
    case heavy
    case neutral

    var label: String {
        switch self {
        case .calm:      return "Calme"
        case .warm:      return "Chaleureuse"
        case .energised: return "Énergique"
        case .mixed:     return "Mélangée"
        case .heavy:     return "Plus chargée"
        case .neutral:   return "Neutre"
        }
    }
}

struct EmotionalToneResult: Identifiable, Equatable {
    let id: UUID
    let primaryTone: EmotionalTone
    let confidence: Double
    let explanation: String

    init(
        id: UUID = UUID(),
        primaryTone: EmotionalTone,
        confidence: Double,
        explanation: String
    ) {
        self.id = id
        self.primaryTone = primaryTone
        self.confidence = confidence
        self.explanation = explanation
    }
}
