import XCTest
@testable import Sentinelle

final class AssistantAdviceLibraryTests: XCTestCase {

    func test_noActivity_returnsEmpty() {
        let advices = AssistantAdviceLibrary.advices(
            dominantMood: nil,
            mainTheme: nil,
            activeDays: 0,
            totalDays: 0
        )
        XCTAssertTrue(advices.isEmpty)
    }

    func test_regularRhythm_returnsKeepGoingAdvice() {
        let advices = AssistantAdviceLibrary.advices(
            dominantMood: nil,
            mainTheme: nil,
            activeDays: 25,
            totalDays: 30
        )
        XCTAssertTrue(advices.contains(where: { $0.title == "Garder votre rythme" }))
    }

    func test_workTheme_returnsWorkAdvice() {
        let theme = RecurringTheme(label: "Travail", occurrences: 5, associatedMood: .stressed)
        let advices = AssistantAdviceLibrary.advices(
            dominantMood: .stressed,
            mainTheme: theme,
            activeDays: 15,
            totalDays: 30
        )
        XCTAssertTrue(advices.contains(where: { $0.title.contains("limites au travail") }))
    }

    func test_neutralMood_doesNotEmitMoodAdvice() {
        let advices = AssistantAdviceLibrary.advices(
            dominantMood: .neutral,
            mainTheme: nil,
            activeDays: 10,
            totalDays: 30
        )
        XCTAssertFalse(advices.contains(where: { $0.title.contains("Cultiver") }))
    }

    func test_advicesAreNotMedical() {
        let theme = RecurringTheme(label: "Sommeil", occurrences: 4, associatedMood: .tired)
        let advices = AssistantAdviceLibrary.advices(
            dominantMood: .depressed,
            mainTheme: theme,
            activeDays: 5,
            totalDays: 30
        )
        let forbidden = ["diagnostic", "trouble", "pathologie", "dépression", "anxieux"]
        for advice in advices {
            let combined = (advice.title + " " + advice.body).lowercased()
            for word in forbidden {
                XCTAssertFalse(combined.contains(word), "Forbidden term \"\(word)\" in advice: \(advice.title)")
            }
        }
    }
}
