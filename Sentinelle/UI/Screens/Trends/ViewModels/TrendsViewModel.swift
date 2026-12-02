import Foundation
import Observation

@MainActor
@Observable
final class TrendsViewModel {
    var selectedPeriod: TrendsPeriod = .thirtyDays

    private(set) var visibleSections: [TrendSection] = []
    private(set) var emptyState: TrendsEmptyState?
    private(set) var isLoading: Bool = false

    private let minimumEntriesForInsights: Int = 3
    private let calendar: Calendar
    private let referenceDate: Date
    private let assistantService: WellbeingAssistantService?

    private var allJournals: [Journal] = []
    private var assistantSummary: AssistantTrendSummary?
    private var assistantSuggestions: [ReflectionSuggestion] = []
    private var assistantAdvices: [AssistantAdvice] = []

    init(
        calendar: Calendar = .current,
        referenceDate: Date = .now,
        assistantService: WellbeingAssistantService? = nil
    ) {
        self.calendar = calendar
        self.referenceDate = referenceDate
        self.assistantService = assistantService
    }

    // MARK: - Public refresh

    func refresh(journals: [Journal]) async {
        allJournals = journals
        await loadAssistantData()
        rebuildSections()
    }

    // MARK: - Computed period state

    var periodStart: Date {
        selectedPeriod.startDate(from: referenceDate, calendar: calendar)
    }

    var periodEnd: Date {
        calendar.startOfDay(for: referenceDate)
    }

    var journalsInPeriod: [Journal] {
        allJournals.filter { journal in
            let day = calendar.startOfDay(for: journal.date)
            return day >= periodStart && day <= periodEnd
        }
    }

    // MARK: - Section building

    private func rebuildSections() {
        let entries = journalsInPeriod
        let snapshots = entries.map(JournalEntrySnapshot.init)

        var sections: [TrendSection] = []

        if let summarySection = buildSummarySection(snapshots: snapshots, entries: entries) {
            sections.append(summarySection)
        }
        if let emotional = buildEmotionalChartSection(entries: entries) {
            sections.append(emotional)
        }
        if let frequency = buildWritingFrequencySection(entries: entries) {
            sections.append(frequency)
        }
        if let moods = buildDominantMoodsSection(entries: entries) {
            sections.append(moods)
        }
        if let themes = buildRecurringThemesSection() {
            sections.append(themes)
        }
        if let correlations = buildCorrelationsSection(entries: entries) {
            sections.append(correlations)
        }
        if let suggestions = buildReflectionSection() {
            sections.append(suggestions)
        }
        if let advice = buildAdviceSection() {
            sections.append(advice)
        }

        visibleSections = sections
        emptyState = sections.isEmpty ? makeEmptyState() : nil
    }

    private func buildSummarySection(
        snapshots: [JournalEntrySnapshot],
        entries: [Journal]
    ) -> TrendSection? {
        guard entries.count >= minimumEntriesForInsights else { return nil }

        if let assistantSummary, !assistantSummary.body.isEmpty {
            let summary = TrendSummary(title: assistantSummary.headline, body: assistantSummary.body)
            return .summary(summary, subtitle: "Synthèse enrichie par l'assistant")
        }

        let summary = TrendSummaryBuilder.build(
            period: selectedPeriod,
            frequency: writingFrequency(entries: entries),
            primaryMood: dominantMoods(entries: entries).first,
            correlations: moodTagCorrelations(entries: entries)
        )
        guard !summary.body.isEmpty else { return nil }
        return .summary(summary, subtitle: "Une lecture bienveillante de votre période")
    }

    private func buildEmotionalChartSection(entries: [Journal]) -> TrendSection? {
        let series = emotionalSeries(entries: entries)
        let activeDays = series.filter(\.hasEntry).count
        guard activeDays >= 2 else { return nil }
        return .emotionalChart(series, selectedPeriod)
    }

    private func buildWritingFrequencySection(entries: [Journal]) -> TrendSection? {
        guard !entries.isEmpty else { return nil }
        return .writingFrequency(writingFrequency(entries: entries), selectedPeriod)
    }

    private func buildDominantMoodsSection(entries: [Journal]) -> TrendSection? {
        let moods = dominantMoods(entries: entries)
        guard !moods.isEmpty else { return nil }
        return .dominantMoods(moods)
    }

    private func buildRecurringThemesSection() -> TrendSection? {
        let themes = assistantSummary?.recurringThemes ?? []
        guard !themes.isEmpty else { return nil }
        return .recurringThemes(themes)
    }

    private func buildCorrelationsSection(entries: [Journal]) -> TrendSection? {
        let correlations = moodTagCorrelations(entries: entries)
        guard !correlations.isEmpty else { return nil }
        return .moodTagCorrelations(correlations)
    }

    private func buildReflectionSection() -> TrendSection? {
        guard isAssistantActive else { return nil }
        let suggestions = assistantSummary?.suggestions ?? assistantSuggestions
        guard !suggestions.isEmpty else { return nil }
        return .reflectionSuggestions(suggestions)
    }

    private func buildAdviceSection() -> TrendSection? {
        guard isAssistantActive else { return nil }
        guard !assistantAdvices.isEmpty else { return nil }
        return .assistantAdvice(assistantAdvices)
    }

    private func makeEmptyState() -> TrendsEmptyState {
        if allJournals.isEmpty || journalsInPeriod.isEmpty {
            return TrendsEmptyState(
                title: "Pas encore d'entrées sur cette période",
                message: "Écrivez une première note pour permettre à Noctis de faire émerger des tendances utiles."
            )
        }
        return TrendsEmptyState(
            title: "Pas encore assez de recul",
            message: "Écrivez quelques entrées supplémentaires pour permettre à Noctis de faire émerger des tendances utiles sur cette période."
        )
    }

    // MARK: - Assistant loading

    private var isAssistantActive: Bool {
        assistantService?.preferences.isEnabled ?? false
    }

    private func loadAssistantData() async {
        guard let assistantService, assistantService.preferences.isEnabled else {
            assistantSummary = nil
            assistantSuggestions = []
            assistantAdvices = []
            return
        }

        let snapshots = journalsInPeriod.map(JournalEntrySnapshot.init)
        guard snapshots.count >= minimumEntriesForInsights else {
            assistantSummary = nil
            assistantSuggestions = []
            assistantAdvices = []
            return
        }

        isLoading = true
        defer { isLoading = false }

        async let summaryResult = try? assistantService.trendSummary(from: snapshots, period: selectedPeriod)
        async let suggestionsResult = try? assistantService.reflectionSuggestions(forPeriod: snapshots)
        async let advicesResult = try? assistantService.advices(from: snapshots, period: selectedPeriod)

        assistantSummary = await summaryResult
        assistantSuggestions = await suggestionsResult ?? []
        assistantAdvices = await advicesResult ?? []
    }

    // MARK: - Local metric helpers (used both for sections and summary)

    private func emotionalSeries(entries: [Journal]) -> [EmotionalDataPoint] {
        let grouped = Dictionary(grouping: entries) { calendar.startOfDay(for: $0.date) }
        return enumerateDaysInPeriod().map { day in
            let dayEntries = grouped[day] ?? []
            let average = dayEntries.isEmpty ? 0 : dayEntries
                .map { Mood.getMood($0.dailyMood).type.wellbeingScore }
                .reduce(0, +) / Double(dayEntries.count)
            return EmotionalDataPoint(date: day, averageScore: average, entryCount: dayEntries.count)
        }
    }

    private func writingFrequency(entries: [Journal]) -> WritingFrequencyStats {
        let activeDaySet = Set(entries.map { calendar.startOfDay(for: $0.date) })
        var longest = 0
        var current = 0
        for day in enumerateDaysInPeriod() {
            if activeDaySet.contains(day) {
                current += 1
                longest = max(longest, current)
            } else {
                current = 0
            }
        }
        return WritingFrequencyStats(
            totalEntries: entries.count,
            activeDays: activeDaySet.count,
            totalDays: selectedPeriod.days,
            longestStreak: longest
        )
    }

    private func dominantMoods(entries: [Journal]) -> [DominantMood] {
        guard !entries.isEmpty else { return [] }
        var counts: [MoodType: Int] = [:]
        for journal in entries {
            counts[Mood.getMood(journal.dailyMood).type, default: 0] += 1
        }
        let total = entries.count
        return counts
            .map { DominantMood(moodType: $0.key, count: $0.value, share: Double($0.value) / Double(total)) }
            .sorted { $0.count > $1.count }
    }

    private func moodTagCorrelations(entries: [Journal]) -> [MoodTagCorrelation] {
        guard !entries.isEmpty else { return [] }
        var tagMoodCounts: [String: [MoodType: Int]] = [:]
        var tagTotals: [String: Int] = [:]
        for journal in entries {
            let mood = Mood.getMood(journal.dailyMood).type
            for tag in extractTags(from: journal) {
                tagMoodCounts[tag, default: [:]][mood, default: 0] += 1
                tagTotals[tag, default: 0] += 1
            }
        }
        return tagMoodCounts
            .compactMap { tag, moods in
                guard let best = moods.max(by: { $0.value < $1.value }) else { return nil }
                return MoodTagCorrelation(
                    tag: tag,
                    dominantMood: best.key,
                    occurrences: best.value,
                    totalForTag: tagTotals[tag] ?? 0
                )
            }
            .filter { $0.totalForTag >= 2 }
            .sorted { $0.totalForTag > $1.totalForTag }
    }

    private func enumerateDaysInPeriod() -> [Date] {
        (0..<selectedPeriod.days).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: periodStart).map(calendar.startOfDay(for:))
        }
    }

    private func extractTags(from journal: Journal) -> Set<String> {
        var tags: Set<String> = []
        for source in [journal.title, journal.text] {
            for match in source.matches(of: TrendsViewModel.tagPattern) {
                let raw = String(match.output.1).trimmingCharacters(in: .whitespacesAndNewlines)
                if !raw.isEmpty { tags.insert(raw.capitalized) }
            }
        }
        return tags
    }

    private static let tagPattern: Regex<(Substring, Substring)> = {
        // swiftlint:disable:next force_try
        try! Regex(#"#([\p{L}0-9_]{2,30})"#)
    }()
}
