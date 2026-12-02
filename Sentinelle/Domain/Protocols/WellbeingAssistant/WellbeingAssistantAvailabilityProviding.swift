import Foundation

protocol WellbeingAssistantAvailabilityProviding: Sendable {
    var isAppleIntelligenceSupportedByDevice: Bool { get }
    var isAppleIntelligenceAvailable: Bool { get }
    var canShowAppleIntelligenceSettings: Bool { get }

    func currentState() -> WellbeingAssistantAvailabilityState
}

extension WellbeingAssistantAvailabilityProviding {
    var canShowAppleIntelligenceSettings: Bool { isAppleIntelligenceSupportedByDevice }

    func currentState() -> WellbeingAssistantAvailabilityState {
        WellbeingAssistantAvailabilityState(
            isAppleIntelligenceSupportedByDevice: isAppleIntelligenceSupportedByDevice,
            isAppleIntelligenceAvailable: isAppleIntelligenceAvailable
        )
    }
}
