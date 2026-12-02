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
            return String(localized: "Apple Intelligence est disponible pour les synthèses.")
        }
        return String(localized: "Les suggestions et les synthèses sont disponibles en mode local.")
    }

    var introMessage: String {
        String(localized: "Retrouvez des suggestions de réflexion et des synthèses de vos entrées.")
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
