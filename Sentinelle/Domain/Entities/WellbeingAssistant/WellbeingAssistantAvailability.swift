import Foundation

/// État capturé à un instant T de la disponibilité Apple Intelligence sur l'appareil.
/// Conçu pour rester un value-type immuable, facile à mocker en tests.
struct WellbeingAssistantAvailabilityState: Equatable {
    let isAppleIntelligenceSupportedByDevice: Bool
    let isAppleIntelligenceAvailable: Bool

    var canShowAppleIntelligenceSettings: Bool {
        isAppleIntelligenceSupportedByDevice
    }

    static let unsupported = WellbeingAssistantAvailabilityState(
        isAppleIntelligenceSupportedByDevice: false,
        isAppleIntelligenceAvailable: false
    )

    static let supportedButUnavailable = WellbeingAssistantAvailabilityState(
        isAppleIntelligenceSupportedByDevice: true,
        isAppleIntelligenceAvailable: false
    )

    static let available = WellbeingAssistantAvailabilityState(
        isAppleIntelligenceSupportedByDevice: true,
        isAppleIntelligenceAvailable: true
    )
}

/// Source effective utilisée pour produire un résultat. Permet aux vues
/// d'expliquer à l'utilisateur d'où vient une analyse, sans exposer de détails techniques.
enum WellbeingAnalysisSource: Equatable, Sendable {
    case local
    case appleIntelligence
}
