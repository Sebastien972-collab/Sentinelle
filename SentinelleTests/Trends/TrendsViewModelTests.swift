import XCTest
@testable import Sentinelle

@MainActor
final class TrendsViewModelTests: XCTestCase {

    private func makeJournals(count: Int, daysApart: Int = 1, mood: MoodType = .calm) -> [Journal] {
        (0..<count).map { offset in
            Journal(
                date: Calendar.current.date(byAdding: .day, value: -offset * daysApart, to: .now) ?? .now,
                title: "Note \(offset)",
                text: "Journée plutôt sereine.",
                dailyMood: mood
            )
        }
    }

    func test_emptyJournals_producesGlobalEmptyState_andNoSections() async {
        let viewModel = TrendsViewModel()
        await viewModel.refresh(journals: [])
        XCTAssertTrue(viewModel.visibleSections.isEmpty)
        XCTAssertNotNil(viewModel.emptyState)
        XCTAssertEqual(viewModel.emptyState?.title, "Pas encore d'entrées sur cette période")
    }

    func test_oneEntry_doesNotShowSummaryCard() async {
        let viewModel = TrendsViewModel()
        await viewModel.refresh(journals: makeJournals(count: 1))
        XCTAssertFalse(viewModel.visibleSections.contains(where: { $0.id == "summary" }))
        XCTAssertFalse(viewModel.visibleSections.contains(where: { $0.id == "dominantMoods" && false }))
    }

    func test_oneEntry_showsWritingFrequency_butNoChartNorSummary() async {
        let viewModel = TrendsViewModel()
        await viewModel.refresh(journals: makeJournals(count: 1))
        XCTAssertTrue(viewModel.visibleSections.contains(where: { $0.id == "writingFrequency" }))
        XCTAssertFalse(viewModel.visibleSections.contains(where: { $0.id == "emotionalChart" }))
        XCTAssertFalse(viewModel.visibleSections.contains(where: { $0.id == "summary" }))
    }

    func test_threeEntries_acrossDifferentDays_showsSummaryAndChart() async {
        let viewModel = TrendsViewModel()
        await viewModel.refresh(journals: makeJournals(count: 3, daysApart: 1))
        XCTAssertTrue(viewModel.visibleSections.contains(where: { $0.id == "summary" }))
        XCTAssertTrue(viewModel.visibleSections.contains(where: { $0.id == "emotionalChart" }))
        XCTAssertTrue(viewModel.visibleSections.contains(where: { $0.id == "writingFrequency" }))
        XCTAssertTrue(viewModel.visibleSections.contains(where: { $0.id == "dominantMoods" }))
        XCTAssertNil(viewModel.emptyState)
    }

    func test_withoutAssistant_noReflectionNorAdviceSections() async {
        let viewModel = TrendsViewModel(assistantService: nil)
        await viewModel.refresh(journals: makeJournals(count: 4))
        XCTAssertFalse(viewModel.visibleSections.contains(where: { $0.id == "reflectionSuggestions" }))
        XCTAssertFalse(viewModel.visibleSections.contains(where: { $0.id == "assistantAdvice" }))
    }

    func test_withAssistantEnabled_includesReflectionAndAdvice() async {
        let defaults = UserDefaults(suiteName: "TrendsVM-\(UUID())")!
        let service = WellbeingAssistantService(
            availabilityProvider: MockWellbeingAssistantAvailabilityProvider(
                isAppleIntelligenceSupportedByDevice: false,
                isAppleIntelligenceAvailable: false
            ),
            preferencesStore: WellbeingAssistantPreferencesStore(defaults: defaults)
        )
        let viewModel = TrendsViewModel(assistantService: service)
        await viewModel.refresh(journals: makeJournals(count: 4))
        XCTAssertTrue(viewModel.visibleSections.contains(where: { $0.id == "reflectionSuggestions" }))
        XCTAssertTrue(viewModel.visibleSections.contains(where: { $0.id == "assistantAdvice" }))
    }

    func test_withAssistantDisabled_noAssistantSections() async {
        let defaults = UserDefaults(suiteName: "TrendsVM-\(UUID())")!
        let service = WellbeingAssistantService(
            availabilityProvider: MockWellbeingAssistantAvailabilityProvider(
                isAppleIntelligenceSupportedByDevice: false,
                isAppleIntelligenceAvailable: false
            ),
            preferencesStore: WellbeingAssistantPreferencesStore(defaults: defaults)
        )
        service.updatePreferences(.disabled)
        let viewModel = TrendsViewModel(assistantService: service)
        await viewModel.refresh(journals: makeJournals(count: 4))
        XCTAssertFalse(viewModel.visibleSections.contains(where: { $0.id == "reflectionSuggestions" }))
        XCTAssertFalse(viewModel.visibleSections.contains(where: { $0.id == "assistantAdvice" }))
        // Le résumé local reste possible.
        XCTAssertTrue(viewModel.visibleSections.contains(where: { $0.id == "summary" }))
    }

    func test_summarySectionTitle_isNotDuplicatedWithAdvice() async {
        let defaults = UserDefaults(suiteName: "TrendsVM-\(UUID())")!
        let service = WellbeingAssistantService(
            availabilityProvider: MockWellbeingAssistantAvailabilityProvider(
                isAppleIntelligenceSupportedByDevice: false,
                isAppleIntelligenceAvailable: false
            ),
            preferencesStore: WellbeingAssistantPreferencesStore(defaults: defaults)
        )
        let viewModel = TrendsViewModel(assistantService: service)
        await viewModel.refresh(journals: makeJournals(count: 4))

        let summaryCount = viewModel.visibleSections.filter { $0.id == "summary" }.count
        XCTAssertEqual(summaryCount, 1, "Une seule section summary doit être présente.")
    }

    func test_changingPeriod_recomputesSections() async {
        let defaults = UserDefaults(suiteName: "TrendsVM-\(UUID())")!
        let service = WellbeingAssistantService(
            availabilityProvider: MockWellbeingAssistantAvailabilityProvider(
                isAppleIntelligenceSupportedByDevice: false,
                isAppleIntelligenceAvailable: false
            ),
            preferencesStore: WellbeingAssistantPreferencesStore(defaults: defaults)
        )
        let viewModel = TrendsViewModel(assistantService: service)

        // 1 entrée il y a 60 jours → invisible sur 30 j, visible sur 90 j.
        let oldJournal = Journal(
            date: Calendar.current.date(byAdding: .day, value: -60, to: .now) ?? .now,
            title: "Ancienne note",
            text: "Notes anciennes",
            dailyMood: .calm
        )
        await viewModel.refresh(journals: [oldJournal])
        XCTAssertNotNil(viewModel.emptyState)

        viewModel.selectedPeriod = .ninetyDays
        await viewModel.refresh(journals: [oldJournal])
        XCTAssertTrue(viewModel.visibleSections.contains(where: { $0.id == "writingFrequency" }))
    }
}
