import Foundation
import Observation

/// Façade principale de l'assistant.
///
/// Centralise :
/// - les préférences utilisateur,
/// - la disponibilité Apple Intelligence,
/// - le choix automatique du moteur (Apple Intelligence ou local),
/// - le fallback local des analyses ; la réécriture signale l'indisponibilité
///   plutôt que de fabriquer un texte à partir d'une heuristique.
///
/// Les vues ne consomment que cette façade via leur ViewModel. Elles n'ont
/// jamais à connaître l'existence d'Apple Intelligence ni du modèle d'appareil.
@MainActor
@Observable
final class WellbeingAssistantService: JournalRephrasing {

    private let availabilityProvider: WellbeingAssistantAvailabilityProviding
    private let preferencesStore: WellbeingAssistantPreferencesStore
    private let localAnalyzer: LocalWellbeingAnalyzer
    private let advancedAnalyzer: WellbeingAnalyzing

    private(set) var preferences: WellbeingAssistantPreferences
    private(set) var availability: WellbeingAssistantAvailabilityState

    init(
        availabilityProvider: WellbeingAssistantAvailabilityProviding = WellbeingAssistantAvailabilityService(),
        preferencesStore: WellbeingAssistantPreferencesStore = WellbeingAssistantPreferencesStore(),
        localAnalyzer: LocalWellbeingAnalyzer = LocalWellbeingAnalyzer(),
        advancedAnalyzer: WellbeingAnalyzing? = nil
    ) {
        self.availabilityProvider = availabilityProvider
        self.preferencesStore = preferencesStore
        self.localAnalyzer = localAnalyzer
        self.advancedAnalyzer = advancedAnalyzer
            ?? AppleIntelligenceWellbeingAnalyzer(availability: availabilityProvider, fallback: localAnalyzer)
        self.preferences = preferencesStore.load()
        self.availability = availabilityProvider.currentState()
    }

    // MARK: - Preferences

    func updatePreferences(_ updated: WellbeingAssistantPreferences) {
        preferences = updated
        preferencesStore.save(updated)
    }

    func refreshAvailability() {
        availability = availabilityProvider.currentState()
    }

    /// Indique si l'assistant doit produire des résultats à cet instant.
    /// `false` couvre : préférence désactivée OU absence d'entrées disponibles.
    var isAssistantActive: Bool { preferences.isEnabled }

    var isRephrasingEnabled: Bool { preferences.isEnabled && preferences.enableRephrasing }

    /// Indique si on doit, à ce moment, router vers Apple Intelligence.
    /// Toujours faux si la fonctionnalité n'est pas vraiment utilisable :
    /// l'utilisateur ne peut donc pas se retrouver avec une fonctionnalité cassée.
    var shouldUseAppleIntelligence: Bool {
        guard preferences.isEnabled else { return false }
        guard !preferences.preferLocalAnalysisOnly else { return false }
        guard preferences.useAdvancedIntelligenceIfAvailable else { return false }
        return availability.isAppleIntelligenceAvailable
    }

    // MARK: - Public analysis API

    func rephraseEntry(
        _ entry: JournalEntrySnapshot,
        mode: JournalRewriteMode = .rephrase
    ) async throws -> WellbeingRephraseResult {
        try Task.checkCancellation()
        try requireEnabled()
        guard preferences.enableRephrasing else { throw AssistantError.disabled }
        try JournalRewritePrompt.validate(entry.text)
        guard preferences.useAdvancedIntelligenceIfAvailable, !preferences.preferLocalAnalysisOnly else {
            throw AssistantError.rephrasingDisabledByPreference
        }
        refreshAvailability()
        guard availability.isAppleIntelligenceAvailable else { throw AssistantError.unavailable }
        return try await advancedAnalyzer.rephraseEntry(entry, mode: mode)
    }

    func reflectionSuggestions(for entry: JournalEntrySnapshot) async throws -> [ReflectionSuggestion] {
        try requireEnabled()
        guard preferences.enableReflectionSuggestions else { throw AssistantError.disabled }
        return try await analyzer().generateReflectionSuggestions(for: entry)
    }

    func reflectionSuggestions(forPeriod entries: [JournalEntrySnapshot]) async throws -> [ReflectionSuggestion] {
        try requireEnabled()
        guard preferences.enableReflectionSuggestions else { throw AssistantError.disabled }
        return try await analyzer().generatePeriodSuggestions(from: entries)
    }

    func emotionalTone(for entry: JournalEntrySnapshot) async throws -> EmotionalToneResult {
        try requireEnabled()
        return try await analyzer().analyzeEmotionalTone(for: entry)
    }

    func recurringThemes(from entries: [JournalEntrySnapshot]) async throws -> [RecurringTheme] {
        try requireEnabled()
        return try await analyzer().detectRecurringThemes(from: entries)
    }

    func trendSummary(
        from entries: [JournalEntrySnapshot],
        period: TrendsPeriod
    ) async throws -> AssistantTrendSummary {
        try requireEnabled()
        guard preferences.enableTrendSummaries else { throw AssistantError.disabled }
        return try await analyzer().generateTrendSummary(from: entries, period: period)
    }

    func advices(
        from entries: [JournalEntrySnapshot],
        period: TrendsPeriod
    ) async throws -> [AssistantAdvice] {
        try requireEnabled()
        return try await analyzer().generateAdvices(from: entries, period: period)
    }

    // MARK: - Routing

    private func analyzer() -> WellbeingAnalyzing {
        shouldUseAppleIntelligence ? advancedAnalyzer : localAnalyzer
    }

    private func requireEnabled() throws {
        if !preferences.isEnabled { throw AssistantError.disabled }
    }
}
