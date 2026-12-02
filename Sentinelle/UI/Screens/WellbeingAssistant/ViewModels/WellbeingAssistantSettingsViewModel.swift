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
            return "Les fonctionnalités intelligentes avancées sont disponibles sur cet appareil."
        }
        return "Les fonctionnalités intelligentes avancées ne sont pas disponibles actuellement sur cet appareil. Noctis utilise l'analyse locale."
    }

    var introMessage: String {
        if shouldShowAppleIntelligenceOption {
            return "Noctis peut utiliser des fonctionnalités intelligentes avancées lorsque votre appareil les prend en charge. Vous pouvez aussi choisir de conserver une analyse locale uniquement."
        }
        return "Noctis peut vous proposer des suggestions et des synthèses générées localement à partir de vos entrées, tags et humeurs."
    }

    var privacyFooter: String {
        "Noctis privilégie l'analyse locale lorsque c'est possible. Vous pouvez désactiver l'assistant à tout moment."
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
