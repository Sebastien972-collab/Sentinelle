import Foundation

/// Synthèse enrichie produite par l'assistant pour une période donnée.
/// Distincte de la `TrendSummary` basique afin que la section Tendances
/// puisse afficher un résumé local même quand l'assistant est désactivé.
struct AssistantTrendSummary: Identifiable, Equatable {
    let id: UUID
    let period: TrendsPeriod
    let headline: String
    let body: String
    let suggestions: [ReflectionSuggestion]
    let recurringThemes: [RecurringTheme]
    let source: WellbeingAnalysisSource

    init(
        id: UUID = UUID(),
        period: TrendsPeriod,
        headline: String,
        body: String,
        suggestions: [ReflectionSuggestion],
        recurringThemes: [RecurringTheme],
        source: WellbeingAnalysisSource
    ) {
        self.id = id
        self.period = period
        self.headline = headline
        self.body = body
        self.suggestions = suggestions
        self.recurringThemes = recurringThemes
        self.source = source
    }
}
