import XCTest
@testable import Sentinelle

@MainActor
final class WellbeingAssistantServiceTests: XCTestCase {

    private func ephemeralStore() -> WellbeingAssistantPreferencesStore {
        let defaults = UserDefaults(suiteName: "WellbeingAssistantTests-\(UUID())")!
        return WellbeingAssistantPreferencesStore(defaults: defaults)
    }

    func test_whenDisabled_throwsDisabledOnEveryCall() async {
        let service = WellbeingAssistantService(
            availabilityProvider: MockWellbeingAssistantAvailabilityProvider(
                isAppleIntelligenceSupportedByDevice: false,
                isAppleIntelligenceAvailable: false
            ),
            preferencesStore: ephemeralStore()
        )
        service.updatePreferences(.disabled)

        let entry = JournalEntrySnapshotFactory.make(text: "Texte")
        do {
            _ = try await service.rephraseEntry(entry)
            XCTFail("Expected disabled error")
        } catch let error as AssistantError {
            XCTAssertEqual(error, .disabled)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_appleIntelligenceUnsupported_forcesLocalSource() async throws {
        let service = WellbeingAssistantService(
            availabilityProvider: MockWellbeingAssistantAvailabilityProvider(
                isAppleIntelligenceSupportedByDevice: false,
                isAppleIntelligenceAvailable: false
            ),
            preferencesStore: ephemeralStore()
        )
        // Préférence utilisateur "Apple Intelligence" activée mais appareil non compatible :
        // doit basculer automatiquement sur local.
        var prefs = WellbeingAssistantPreferences.default
        prefs.useAdvancedIntelligenceIfAvailable = true
        service.updatePreferences(prefs)

        XCTAssertFalse(service.shouldUseAppleIntelligence)

        let result = try await service.rephraseEntry(
            JournalEntrySnapshotFactory.make(text: "Journée chargée")
        )
        XCTAssertEqual(result.source, .local)
    }

    func test_appleIntelligenceSupportedButUnavailable_doesNotUseAdvanced() {
        let service = WellbeingAssistantService(
            availabilityProvider: MockWellbeingAssistantAvailabilityProvider(
                isAppleIntelligenceSupportedByDevice: true,
                isAppleIntelligenceAvailable: false
            ),
            preferencesStore: ephemeralStore()
        )
        XCTAssertFalse(service.shouldUseAppleIntelligence)
    }

    func test_preferLocalOnly_overridesAdvanced() {
        let service = WellbeingAssistantService(
            availabilityProvider: MockWellbeingAssistantAvailabilityProvider(
                isAppleIntelligenceSupportedByDevice: true,
                isAppleIntelligenceAvailable: true
            ),
            preferencesStore: ephemeralStore()
        )
        var prefs = WellbeingAssistantPreferences.default
        prefs.useAdvancedIntelligenceIfAvailable = true
        prefs.preferLocalAnalysisOnly = true
        service.updatePreferences(prefs)
        XCTAssertFalse(service.shouldUseAppleIntelligence)
    }

    func test_disablingAssistant_alsoDisablesAdvancedFlag() {
        let store = ephemeralStore()
        let service = WellbeingAssistantService(
            availabilityProvider: MockWellbeingAssistantAvailabilityProvider(
                isAppleIntelligenceSupportedByDevice: true,
                isAppleIntelligenceAvailable: true
            ),
            preferencesStore: store
        )
        let viewModel = WellbeingAssistantSettingsViewModel(service: service)
        viewModel.setUseAdvancedIntelligence(true)
        XCTAssertTrue(service.preferences.useAdvancedIntelligenceIfAvailable)

        viewModel.setEnabled(false)
        XCTAssertFalse(service.preferences.isEnabled)
        XCTAssertFalse(service.preferences.useAdvancedIntelligenceIfAvailable)
    }

    func test_trendSummary_fallbackLocalAlwaysProducesResult() async throws {
        let service = WellbeingAssistantService(
            availabilityProvider: MockWellbeingAssistantAvailabilityProvider(
                isAppleIntelligenceSupportedByDevice: false,
                isAppleIntelligenceAvailable: false
            ),
            preferencesStore: ephemeralStore()
        )
        let entries = JournalEntrySnapshotFactory.sample(count: 3, mood: .calm, text: "Journée calme")
        let summary = try await service.trendSummary(from: entries, period: .thirtyDays)
        XCTAssertEqual(summary.source, .local)
        XCTAssertFalse(summary.body.isEmpty)
    }
}
