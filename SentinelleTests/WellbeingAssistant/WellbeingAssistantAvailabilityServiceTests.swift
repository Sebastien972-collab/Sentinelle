import XCTest
@testable import Sentinelle

final class WellbeingAssistantAvailabilityServiceTests: XCTestCase {

    func test_unsupportedDevice_neverShowsAppleIntelligence() {
        let service = WellbeingAssistantAvailabilityService(
            machineIdentifier: "iPhone12,1", // iPhone 11 — non compatible
            osVersion: .init(majorVersion: 18, minorVersion: 1, patchVersion: 0)
        )
        XCTAssertFalse(service.isAppleIntelligenceSupportedByDevice)
        XCTAssertFalse(service.isAppleIntelligenceAvailable)
        XCTAssertFalse(service.canShowAppleIntelligenceSettings)
    }

    func test_simulatorIdentifier_isNotConsideredCompatible() {
        let service = WellbeingAssistantAvailabilityService(
            machineIdentifier: "arm64",
            osVersion: .init(majorVersion: 26, minorVersion: 0, patchVersion: 0)
        )
        XCTAssertFalse(service.isAppleIntelligenceSupportedByDevice)
    }

    func test_compatibleDevice_oldOS_isNotSupported() {
        let service = WellbeingAssistantAvailabilityService(
            machineIdentifier: "iPhone16,1",
            osVersion: .init(majorVersion: 17, minorVersion: 5, patchVersion: 0)
        )
        XCTAssertFalse(service.isAppleIntelligenceSupportedByDevice)
    }

    func test_compatibleDevice_iOS181_isSupported() {
        let service = WellbeingAssistantAvailabilityService(
            machineIdentifier: "iPhone16,1",
            osVersion: .init(majorVersion: 18, minorVersion: 1, patchVersion: 0)
        )
        XCTAssertTrue(service.isAppleIntelligenceSupportedByDevice)
        XCTAssertTrue(service.canShowAppleIntelligenceSettings)
    }

    func test_iPhone17Series_isSupported() {
        let service = WellbeingAssistantAvailabilityService(
            machineIdentifier: "iPhone17,3",
            osVersion: .init(majorVersion: 18, minorVersion: 1, patchVersion: 0)
        )
        XCTAssertTrue(service.isAppleIntelligenceSupportedByDevice)
    }

    func test_currentState_reflectsBothFlags() {
        let service = WellbeingAssistantAvailabilityService(
            machineIdentifier: "iPhone12,1",
            osVersion: .init(majorVersion: 18, minorVersion: 1, patchVersion: 0)
        )
        let state = service.currentState()
        XCTAssertEqual(state, .unsupported)
    }
}
