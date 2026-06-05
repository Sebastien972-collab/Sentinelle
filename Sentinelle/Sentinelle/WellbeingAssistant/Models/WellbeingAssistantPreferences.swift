import Foundation

struct WellbeingAssistantPreferences: Codable, Equatable {
    var isEnabled: Bool
    var useAdvancedIntelligenceIfAvailable: Bool
    var preferLocalAnalysisOnly: Bool
    var enableRephrasing: Bool
    var enableReflectionSuggestions: Bool
    var enableTrendSummaries: Bool

    static let `default` = WellbeingAssistantPreferences(
        isEnabled: true,
        useAdvancedIntelligenceIfAvailable: true,
        preferLocalAnalysisOnly: false,
        enableRephrasing: true,
        enableReflectionSuggestions: true,
        enableTrendSummaries: true
    )

    static let disabled = WellbeingAssistantPreferences(
        isEnabled: false,
        useAdvancedIntelligenceIfAvailable: false,
        preferLocalAnalysisOnly: true,
        enableRephrasing: false,
        enableReflectionSuggestions: false,
        enableTrendSummaries: false
    )
}
