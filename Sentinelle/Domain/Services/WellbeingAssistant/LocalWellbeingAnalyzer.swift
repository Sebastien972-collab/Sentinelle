import Foundation

/// Moteur d'analyse 100% local. Toujours disponible.
/// Aucune donnée ne quitte l'appareil.
struct LocalWellbeingAnalyzer: WellbeingAnalyzing {

    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    // MARK: - Rephrasing

    func rephraseEntry(_ entry: JournalEntrySnapshot) async throws -> WellbeingRephraseResult {
        let trimmed = entry.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw AssistantError.notEnoughContent }

        let rephrased = Self.localRephrase(trimmed)
        return WellbeingRephraseResult(
            originalText: entry.text,
            rephrasedText: rephrased,
            source: .local
        )
    }

    static func localRephrase(_ text: String) -> String {
        let sentences = text
            .split(whereSeparator: { ".!?\n".contains($0) })
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard !sentences.isEmpty else { return text }

        let first = sentences.first ?? text
        let condensed = first.prefix(160)
        var rephrased = "Cette journée semble avoir été marquée par : « \(condensed) »."

        if sentences.count > 1 {
            rephrased += " Plusieurs éléments semblent avoir compté aujourd'hui."
        }

        rephrased += " Prendre un moment pour respirer et identifier ce qui pèse le plus pourrait aider à retrouver un peu d'espace."
        return rephrased
    }

    // MARK: - Reflection suggestions

    func generateReflectionSuggestions(for entry: JournalEntrySnapshot) async throws -> [ReflectionSuggestion] {
        ReflectionSuggestionLibrary.suggestions(for: entry.moodType)
    }

    func generatePeriodSuggestions(from entries: [JournalEntrySnapshot]) async throws -> [ReflectionSuggestion] {
        guard !entries.isEmpty else { return ReflectionSuggestionLibrary.genericSuggestions }
        let dominant = Self.dominantMood(in: entries) ?? .neutral
        return ReflectionSuggestionLibrary.suggestions(for: dominant)
    }

    // MARK: - Emotional tone

    func analyzeEmotionalTone(for entry: JournalEntrySnapshot) async throws -> EmotionalToneResult {
        let trimmed = entry.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw AssistantError.notEnoughContent }

        let textTone = EmotionalToneHeuristic.tone(forText: trimmed)
        let moodTone = EmotionalToneHeuristic.tone(forMood: entry.moodType)
        let resolved = EmotionalToneHeuristic.resolve(textTone: textTone, moodTone: moodTone)

        return EmotionalToneResult(
            primaryTone: resolved.tone,
            confidence: resolved.confidence,
            explanation: EmotionalToneHeuristic.explanation(for: resolved.tone)
        )
    }

    // MARK: - Recurring themes

    func detectRecurringThemes(from entries: [JournalEntrySnapshot]) async throws -> [RecurringTheme] {
        guard !entries.isEmpty else { return [] }
        return RecurringThemeDetector.detect(in: entries)
    }

    // MARK: - Trend summary

    func generateTrendSummary(from entries: [JournalEntrySnapshot], period: TrendsPeriod) async throws -> AssistantTrendSummary {
        let themes = try await detectRecurringThemes(from: entries)
        let suggestions = try await generatePeriodSuggestions(from: entries)

        let headline: String
        let body: String

        if entries.isEmpty {
            headline = "Aucune entrée sur cette période"
            body = "Une première note suffit déjà à commencer à observer vos ressentis."
            return AssistantTrendSummary(
                period: period,
                headline: headline,
                body: body,
                suggestions: suggestions,
                recurringThemes: themes,
                source: .local
            )
        }

        let activeDays = Set(entries.map { calendar.startOfDay(for: $0.date) }).count
        let dominant = Self.dominantMood(in: entries)

        headline = "Votre période en quelques mots"
        body = LocalSummaryBuilder.build(
            period: period,
            entryCount: entries.count,
            activeDays: activeDays,
            dominantMood: dominant,
            mainTheme: themes.first
        )

        return AssistantTrendSummary(
            period: period,
            headline: headline,
            body: body,
            suggestions: suggestions,
            recurringThemes: themes,
            source: .local
        )
    }

    // MARK: - Advices

    func generateAdvices(from entries: [JournalEntrySnapshot], period: TrendsPeriod) async throws -> [AssistantAdvice] {
        guard !entries.isEmpty else { return [] }
        let themes = try await detectRecurringThemes(from: entries)
        let dominant = Self.dominantMood(in: entries)
        let activeDays = Set(entries.map { calendar.startOfDay(for: $0.date) }).count
        return AssistantAdviceLibrary.advices(
            dominantMood: dominant,
            mainTheme: themes.first,
            activeDays: activeDays,
            totalDays: period.days
        )
    }

    // MARK: - Helpers

    static func dominantMood(in entries: [JournalEntrySnapshot]) -> MoodType? {
        guard !entries.isEmpty else { return nil }
        var counts: [MoodType: Int] = [:]
        for entry in entries {
            counts[entry.moodType, default: 0] += 1
        }
        return counts.max(by: { $0.value < $1.value })?.key
    }
}
