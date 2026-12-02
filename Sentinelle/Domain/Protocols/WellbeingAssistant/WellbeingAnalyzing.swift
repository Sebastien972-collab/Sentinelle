import Foundation

/// Interface commune des moteurs d'analyse de bien-être.
/// Les vues SwiftUI ne doivent jamais dépendre directement d'une implémentation concrète :
/// elles consomment uniquement un `WellbeingAnalyzing` exposé par le ViewModel.
protocol WellbeingAnalyzing: Sendable {
    func rephraseEntry(_ entry: JournalEntrySnapshot, mode: JournalRewriteMode) async throws -> WellbeingRephraseResult
    func generateReflectionSuggestions(for entry: JournalEntrySnapshot) async throws -> [ReflectionSuggestion]
    func generatePeriodSuggestions(from entries: [JournalEntrySnapshot]) async throws -> [ReflectionSuggestion]
    func analyzeEmotionalTone(for entry: JournalEntrySnapshot) async throws -> EmotionalToneResult
    func detectRecurringThemes(from entries: [JournalEntrySnapshot]) async throws -> [RecurringTheme]
    func generateTrendSummary(from entries: [JournalEntrySnapshot], period: TrendsPeriod) async throws -> AssistantTrendSummary
    func generateAdvices(from entries: [JournalEntrySnapshot], period: TrendsPeriod) async throws -> [AssistantAdvice]
}

extension WellbeingAnalyzing {
    func rephraseEntry(_ entry: JournalEntrySnapshot) async throws -> WellbeingRephraseResult {
        try await rephraseEntry(entry, mode: .rephrase)
    }
}

/// Interface de présentation du parcours de réécriture, indépendante du moteur IA.
@MainActor
protocol JournalRephrasing: AnyObject {
    var isRephrasingEnabled: Bool { get }
    func rephraseEntry(_ entry: JournalEntrySnapshot, mode: JournalRewriteMode) async throws -> WellbeingRephraseResult
}
