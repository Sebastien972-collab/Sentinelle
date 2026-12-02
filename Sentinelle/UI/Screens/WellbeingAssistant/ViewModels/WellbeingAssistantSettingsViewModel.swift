import Foundation
import Observation

@MainActor
@Observable
final class WellbeingAssistantSettingsViewModel {

    private let service: WellbeingAssistantService

    init(service: WellbeingAssistantService) {
        self.service = service
    }

    // MARK: - Exposed state for the view

    var preferences: WellbeingAssistantPreferences { service.preferences }
    var availability: WellbeingAssistantAvailabilityState { service.availability }

    var shouldShowAppleIntelligenceOption: Bool {
        availability.canShowAppleIntelligenceSettings
    }

    var canEnableAppleIntelligence: Bool {
        availability.isAppleIntelligenceAvailable
    }

    var appleIntelligenceStatusMessage: String? {
        guard shouldShowAppleIntelligenceOption else { return nil }
        if canEnableAppleIntelligence {
            return String(localized: "Apple Intelligence est disponible sur cet appareil pour l'aide à la rédaction et les synthèses.")
        }
        return String(localized: "Apple Intelligence n'est pas disponible actuellement. Les suggestions et analyses locales restent accessibles ; la reformulation est indisponible.")
    }

    var introMessage: String {
        if shouldShowAppleIntelligenceOption {
            return String(localized: "Apple Intelligence peut corriger, reformuler, fluidifier ou raccourcir vos entrées, sur cet appareil. Vous choisissez toujours si vous appliquez une proposition.")
        }
        return String(localized: "Les suggestions et synthèses restent disponibles localement. La reformulation nécessite un appareil compatible avec Apple Intelligence.")
    }

    var privacyFooter: String {
        String(localized: "L'assistant traite vos textes sur cet appareil. Vous pouvez le désactiver à tout moment.")
    }

    // MARK: - Actions

    func setEnabled(_ enabled: Bool) {
        var updated = service.preferences
        updated.isEnabled = enabled
        if !enabled {
            updated.useAdvancedIntelligenceIfAvailable = false
        }
        service.updatePreferences(updated)
    }

    func setUseAdvancedIntelligence(_ value: Bool) {
        guard shouldShowAppleIntelligenceOption else { return }
        var updated = service.preferences
        updated.useAdvancedIntelligenceIfAvailable = value
        if value {
            updated.preferLocalAnalysisOnly = false
        }
        service.updatePreferences(updated)
    }

    func setPreferLocalAnalysisOnly(_ value: Bool) {
        var updated = service.preferences
        updated.preferLocalAnalysisOnly = value
        if value {
            updated.useAdvancedIntelligenceIfAvailable = false
        }
        service.updatePreferences(updated)
    }

    func setRephrasingEnabled(_ value: Bool) {
        var updated = service.preferences
        updated.enableRephrasing = value
        service.updatePreferences(updated)
    }

    func setReflectionEnabled(_ value: Bool) {
        var updated = service.preferences
        updated.enableReflectionSuggestions = value
        service.updatePreferences(updated)
    }

    func setTrendSummariesEnabled(_ value: Bool) {
        var updated = service.preferences
        updated.enableTrendSummaries = value
        service.updatePreferences(updated)
    }

    func refreshAvailability() {
        service.refreshAvailability()
    }
}
