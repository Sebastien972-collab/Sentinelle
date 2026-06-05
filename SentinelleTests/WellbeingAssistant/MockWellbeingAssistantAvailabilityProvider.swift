import Foundation
@testable import Sentinelle

struct MockWellbeingAssistantAvailabilityProvider: WellbeingAssistantAvailabilityProviding {
    var isAppleIntelligenceSupportedByDevice: Bool
    var isAppleIntelligenceAvailable: Bool
}
