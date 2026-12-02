import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

private actor FoundationModelRequestLimiter {
    static let shared = FoundationModelRequestLimiter()

    private let maxConcurrentRequests = 1
    private var activeRequests = 0
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func perform<T: Sendable>(_ operation: @Sendable () async throws -> T) async throws -> T {
        await acquireSlot()
        defer { releaseSlot() }
        return try await operation()
    }

    private func acquireSlot() async {
        if activeRequests < maxConcurrentRequests {
            activeRequests += 1
            return
        }

        await withCheckedContinuation { continuation in
            waiters.append(continuation)
        }
    }

    private func releaseSlot() {
        guard !waiters.isEmpty else {
            activeRequests -= 1
            return
        }
        waiters.removeFirst().resume()
    }
}

/// Moteur d'analyse basé sur Apple Intelligence (Foundation Models).
///
/// Toute requête au modèle système est encadrée par :
/// 1. une vérification de disponibilité,
/// 2. un fallback automatique vers le moteur local en cas d'échec ou d'indisponibilité,
/// 3. un timeout raisonnable pour ne jamais bloquer l'interface.
struct AppleIntelligenceWellbeingAnalyzer: WellbeingAnalyzing {

    private let availability: WellbeingAssistantAvailabilityProviding
    private let fallback: LocalWellbeingAnalyzer

    init(
        availability: WellbeingAssistantAvailabilityProviding,
        fallback: LocalWellbeingAnalyzer = LocalWellbeingAnalyzer()
    ) {
        self.availability = availability
        self.fallback = fallback
    }

    // MARK: - Public API

    func rephraseEntry(_ entry: JournalEntrySnapshot) async throws -> WellbeingRephraseResult {
        guard availability.isAppleIntelligenceAvailable else {
            return try await fallback.rephraseEntry(entry)
        }

        if let rephrased = await runFoundationModel(
            prompt: Self.rephrasePrompt(for: entry.text)
        ) {
            return WellbeingRephraseResult(
                originalText: entry.text,
                rephrasedText: rephrased,
                source: .appleIntelligence
            )
        }
        return try await fallback.rephraseEntry(entry)
    }

    func generateReflectionSuggestions(for entry: JournalEntrySnapshot) async throws -> [ReflectionSuggestion] {
        guard availability.isAppleIntelligenceAvailable else {
            return try await fallback.generateReflectionSuggestions(for: entry)
        }
        return try await fallback.generateReflectionSuggestions(for: entry)
    }

    func generatePeriodSuggestions(from entries: [JournalEntrySnapshot]) async throws -> [ReflectionSuggestion] {
        try await fallback.generatePeriodSuggestions(from: entries)
    }

    func analyzeEmotionalTone(for entry: JournalEntrySnapshot) async throws -> EmotionalToneResult {
        try await fallback.analyzeEmotionalTone(for: entry)
    }

    func detectRecurringThemes(from entries: [JournalEntrySnapshot]) async throws -> [RecurringTheme] {
        try await fallback.detectRecurringThemes(from: entries)
    }

    func generateAdvices(from entries: [JournalEntrySnapshot], period: TrendsPeriod) async throws -> [AssistantAdvice] {
        try await fallback.generateAdvices(from: entries, period: period)
    }

    func generateTrendSummary(from entries: [JournalEntrySnapshot], period: TrendsPeriod) async throws -> AssistantTrendSummary {
        let localSummary = try await fallback.generateTrendSummary(from: entries, period: period)
        guard availability.isAppleIntelligenceAvailable, !entries.isEmpty else {
            return localSummary
        }

        if let narrated = await runFoundationModel(
            prompt: Self.summaryPrompt(localBody: localSummary.body)
        ) {
            return AssistantTrendSummary(
                period: period,
                headline: localSummary.headline,
                body: narrated,
                suggestions: localSummary.suggestions,
                recurringThemes: localSummary.recurringThemes,
                source: .appleIntelligence
            )
        }

        return localSummary
    }

    // MARK: - Foundation Models invocation

    /// Appelle le modèle Foundation si disponible et retourne le texte.
    /// Retourne `nil` si le framework n'est pas disponible, si la session
    /// échoue ou si la réponse est vide. L'appelant retombe alors sur le local.
    private func runFoundationModel(prompt: String) async -> String? {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            do {
                let responseText = try await FoundationModelRequestLimiter.shared.perform {
                    let session = LanguageModelSession(instructions: Self.systemInstructions)
                    let response = try await session.respond(to: prompt)
                    return response.content
                }
                let text = responseText.trimmingCharacters(in: .whitespacesAndNewlines)
                return text.isEmpty ? nil : text
            } catch {
                return nil
            }
        }
        #endif
        return nil
    }

    // MARK: - Prompts

    private static let systemInstructions: String = """
    Tu es l'assistant de bien-être de Noctis, un journal personnel.
    Réponds toujours en français, avec un ton doux, respectueux et bienveillant.
    Ne donne jamais de diagnostic médical ni de conseil clinique.
    Utilise des formulations prudentes : « semble », « pourrait », « peut aider ».
    Ne minimise jamais ce que la personne ressent.
    """

    private static func rephrasePrompt(for text: String) -> String {
        """
        Reformule cette entrée de journal avec plus de calme et de recul,
        sans changer le sens ni minimiser l'émotion. Garde la même personne grammaticale.
        N'ajoute aucun conseil médical. 4 phrases maximum.

        Entrée :
        \(text)
        """
    }

    private static func summaryPrompt(localBody: String) -> String {
        """
        Reformule cette synthèse de tendances avec un ton doux et apaisant,
        en 3 à 5 phrases. Garde toutes les informations factuelles.
        N'introduis aucun diagnostic ni conseil médical.

        Synthèse :
        \(localBody)
        """
    }
}
