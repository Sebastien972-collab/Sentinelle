import Foundation
import NaturalLanguage
#if canImport(FoundationModels)
import FoundationModels
#endif

/// Sérialise les demandes sans laisser les générations annulées dans la file.
actor FoundationModelRequestLimiter {
    static let shared = FoundationModelRequestLimiter()

    private struct Waiter {
        let id: UUID
        let continuation: CheckedContinuation<Void, Error>
    }

    private var isOccupied = false
    private var waiters: [Waiter] = []

    func perform<T: Sendable>(_ operation: @Sendable () async throws -> T) async throws -> T {
        try await acquireSlot()
        defer { releaseSlot() }
        try Task.checkCancellation()
        return try await operation()
    }

    private func acquireSlot() async throws {
        try Task.checkCancellation()
        if !isOccupied {
            isOccupied = true
            return
        }

        let id = UUID()
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                if Task.isCancelled {
                    continuation.resume(throwing: CancellationError())
                } else {
                    waiters.append(Waiter(id: id, continuation: continuation))
                }
            }
        } onCancel: {
            Task { await self.cancelWaiter(id: id) }
        }
    }

    private func cancelWaiter(id: UUID) {
        guard let index = waiters.firstIndex(where: { $0.id == id }) else { return }
        waiters.remove(at: index).continuation.resume(throwing: CancellationError())
    }

    private func releaseSlot() {
        guard !waiters.isEmpty else {
            isOccupied = false
            return
        }
        waiters.removeFirst().continuation.resume()
    }
}

/// Moteur d'analyse basé sur Apple Intelligence (Foundation Models).
///
/// La réécriture utilise une session indépendante et conserve les erreurs pour
/// permettre à l'utilisateur de réessayer. Les autres analyses gardent leur
/// fallback heuristique. Aucun contenu personnel n'est journalisé ni envoyé.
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

    func rephraseEntry(_ entry: JournalEntrySnapshot, mode: JournalRewriteMode) async throws -> WellbeingRephraseResult {
        try Task.checkCancellation()
        try JournalRewritePrompt.validate(entry.text)
        guard availability.isAppleIntelligenceAvailable else {
            throw AssistantError.unavailable
        }

        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            let prompt = try JournalRewritePrompt.prompt(for: entry.text)
            let sourceLocale = Self.locale(for: entry.text)
            let instructions = JournalRewritePrompt.instructions(for: mode, locale: sourceLocale)
            do {
                let generated = try await FoundationModelRequestLimiter.shared.perform {
                    let model = SystemLanguageModel.default
                    try Self.requireAvailable(model)
                    if let sourceLocale, !model.supportsLocale(sourceLocale) {
                        throw AssistantError.unsupportedLanguage
                    }
                    let session = LanguageModelSession(model: model, instructions: instructions)
                    // Faible variation pour préserver la voix ; 0 pour la simple correction.
                    // Aucun plafond artificiel de sortie qui couperait une phrase.
                    let options = GenerationOptions(temperature: mode == .correct ? 0 : 0.2)
                    let response = try await session.respond(
                        to: prompt,
                        generating: JournalRewriteResponse.self,
                        options: options
                    )
                    try Task.checkCancellation()
                    return response.content.text
                }
                try Task.checkCancellation()
                let text = generated.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !text.isEmpty else { throw AssistantError.emptyResult }
                return WellbeingRephraseResult(
                    originalText: entry.text,
                    rephrasedText: text,
                    source: .appleIntelligence,
                    mode: mode
                )
            } catch {
                if Task.isCancelled || error is CancellationError { throw CancellationError() }
                throw Self.rewriteError(from: error)
            }
        }
        #endif
        throw AssistantError.unavailable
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

    private static func locale(for text: String) -> Locale? {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        guard let language = recognizer.dominantLanguage, language != .undetermined else { return nil }
        return Locale(identifier: language.rawValue)
    }

    #if canImport(FoundationModels)
    @available(iOS 26.0, *)
    private static func requireAvailable(_ model: SystemLanguageModel) throws {
        switch model.availability {
        case .available: return
        case .unavailable(.appleIntelligenceNotEnabled): throw AssistantError.appleIntelligenceNotEnabled
        case .unavailable(.modelNotReady): throw AssistantError.modelNotReady
        case .unavailable: throw AssistantError.unavailable
        @unknown default: throw AssistantError.unavailable
        }
    }

    @available(iOS 26.0, *)
    private static func rewriteError(from error: Error) -> AssistantError {
        if let error = error as? AssistantError { return error }
        if let error = error as? LanguageModelSession.GenerationError {
            switch error {
            case .exceededContextWindowSize: return .contentTooLong
            case .guardrailViolation, .refusal: return .generationDeclined
            case .unsupportedLanguageOrLocale: return .unsupportedLanguage
            case .assetsUnavailable: return .modelNotReady
            case .rateLimited, .concurrentRequests: return .rateLimited
            default: return .generationFailed
            }
        }
        // Ne pas afficher localizedDescription d'une erreur SDK inconnue :
        // son contexte pourrait contenir tout ou partie du journal.
        return .generationFailed
    }
    #endif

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

#if canImport(FoundationModels)
@available(iOS 26.0, *)
@Generable
private struct JournalRewriteResponse {
    @Guide(description: "The complete edited journal entry in its original language, without explanations or advice.")
    var text: String
}
#endif
