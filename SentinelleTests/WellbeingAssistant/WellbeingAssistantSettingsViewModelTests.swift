import XCTest
@testable import Sentinelle

@MainActor
final class WellbeingAssistantSettingsViewModelTests: XCTestCase {

    private func makeService(
        supported: Bool,
        available: Bool
    ) -> WellbeingAssistantService {
        let defaults = UserDefaults(suiteName: "SettingsVM-\(UUID())")!
        return WellbeingAssistantService(
            availabilityProvider: MockWellbeingAssistantAvailabilityProvider(
                isAppleIntelligenceSupportedByDevice: supported,
                isAppleIntelligenceAvailable: available
            ),
            preferencesStore: WellbeingAssistantPreferencesStore(defaults: defaults)
        )
    }

    func test_unsupportedDevice_hidesAppleIntelligenceOption() {
        let viewModel = WellbeingAssistantSettingsViewModel(
            service: makeService(supported: false, available: false)
        )
        XCTAssertFalse(viewModel.shouldShowAppleIntelligenceOption)
        XCTAssertNil(viewModel.appleIntelligenceStatusMessage)
        XCTAssertFalse(viewModel.introMessage.isEmpty)
    }

    func test_supportedButUnavailable_showsOptionWithInfoMessage() {
        let viewModel = WellbeingAssistantSettingsViewModel(
            service: makeService(supported: true, available: false)
        )
        XCTAssertTrue(viewModel.shouldShowAppleIntelligenceOption)
        XCTAssertFalse(viewModel.canEnableAppleIntelligence)
        XCTAssertFalse(viewModel.appleIntelligenceStatusMessage?.isEmpty ?? true)
    }

    func test_supportedAndAvailable_isActivable() {
        let viewModel = WellbeingAssistantSettingsViewModel(
            service: makeService(supported: true, available: true)
        )
        XCTAssertTrue(viewModel.shouldShowAppleIntelligenceOption)
        XCTAssertTrue(viewModel.canEnableAppleIntelligence)
        XCTAssertFalse(viewModel.appleIntelligenceStatusMessage?.isEmpty ?? true)
    }

    func test_setAdvanced_isIgnoredWhenUnsupported() {
        let service = makeService(supported: false, available: false)
        let viewModel = WellbeingAssistantSettingsViewModel(service: service)
        var preferences = service.preferences
        preferences.useAdvancedIntelligenceIfAvailable = false
        service.updatePreferences(preferences)
        viewModel.setUseAdvancedIntelligence(true)
        XCTAssertFalse(service.preferences.useAdvancedIntelligenceIfAvailable)
    }

    func test_preferLocalOnly_resetsAdvancedFlag() {
        let service = makeService(supported: true, available: true)
        let viewModel = WellbeingAssistantSettingsViewModel(service: service)
        viewModel.setUseAdvancedIntelligence(true)
        viewModel.setPreferLocalAnalysisOnly(true)
        XCTAssertFalse(service.preferences.useAdvancedIntelligenceIfAvailable)
    }
}
