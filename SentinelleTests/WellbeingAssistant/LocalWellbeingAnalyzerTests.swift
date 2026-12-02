import XCTest
@testable import Sentinelle

final class LocalWellbeingAnalyzerTests: XCTestCase {

    // MARK: - Rephrase

    func test_rephrase_throwsOnEmptyText() async {
        let analyzer = LocalWellbeingAnalyzer()
        do {
            _ = try await analyzer.rephraseEntry(JournalEntrySnapshotFactory.make(text: "  "))
            XCTFail("Expected notEnoughContent error")
        } catch let error as AssistantError {
            XCTAssertEqual(error, .notEnoughContent)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_rephrase_doesNotFabricateAHeuristicReplacement() async {
        let analyzer = LocalWellbeingAnalyzer()
        do {
            _ = try await analyzer.rephraseEntry(
                JournalEntrySnapshotFactory.make(text: "Journée très chargée, j'ai du mal à tout gérer.")
            )
            XCTFail("A heuristic must not replace the author's words with advice")
        } catch let error as AssistantError {
            XCTAssertEqual(error, .unavailable)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Reflection suggestions

    func test_reflectionSuggestions_returnNonEmptyForKnownMood() async throws {
        let analyzer = LocalWellbeingAnalyzer()
        let entry = JournalEntrySnapshotFactory.make(text: "Texte", mood: .stressed)
        let suggestions = try await analyzer.generateReflectionSuggestions(for: entry)
        XCTAssertFalse(suggestions.isEmpty)
    }

    func test_periodSuggestions_fallBackToGenericWhenEmpty() async throws {
        let analyzer = LocalWellbeingAnalyzer()
        let suggestions = try await analyzer.generatePeriodSuggestions(from: [])
        XCTAssertEqual(suggestions, ReflectionSuggestionLibrary.genericSuggestions)
    }

    // MARK: - Emotional tone

    func test_analyzeTone_throwsOnEmptyText() async {
        let analyzer = LocalWellbeingAnalyzer()
        do {
            _ = try await analyzer.analyzeEmotionalTone(for: JournalEntrySnapshotFactory.make())
            XCTFail("Expected notEnoughContent error")
        } catch let error as AssistantError {
            XCTAssertEqual(error, .notEnoughContent)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_analyzeTone_detectsHeavyKeywords() async throws {
        let analyzer = LocalWellbeingAnalyzer()
        let result = try await analyzer.analyzeEmotionalTone(
            for: JournalEntrySnapshotFactory.make(
                text: "Je suis épuisé, c'est trop, j'ai vraiment de la pression",
                mood: .stressed
            )
        )
        XCTAssertEqual(result.primaryTone, .heavy)
        XCTAssertGreaterThan(result.confidence, 0.5)
        XCTAssertFalse(result.explanation.lowercased().contains("diagnostic"))
    }

    func test_analyzeTone_detectsCalmKeywords() async throws {
        let analyzer = LocalWellbeingAnalyzer()
        let result = try await analyzer.analyzeEmotionalTone(
            for: JournalEntrySnapshotFactory.make(
                text: "Journée plutôt sereine, calme et tranquille.",
                mood: .calm
            )
        )
        XCTAssertEqual(result.primaryTone, .calm)
    }

    // MARK: - Recurring themes

    func test_recurringThemes_returnsEmptyWhenNoEntries() async throws {
        let analyzer = LocalWellbeingAnalyzer()
        let themes = try await analyzer.detectRecurringThemes(from: [])
        XCTAssertTrue(themes.isEmpty)
    }

    func test_recurringThemes_detectsWorkTheme() async throws {
        let analyzer = LocalWellbeingAnalyzer()
        let entries = [
            JournalEntrySnapshotFactory.make(text: "Réunion au bureau avec un client important.", mood: .stressed),
            JournalEntrySnapshotFactory.make(text: "Encore une grosse journée de travail.", mood: .stressed),
            JournalEntrySnapshotFactory.make(text: "Promenade tranquille au parc.", mood: .calm)
        ]
        let themes = try await analyzer.detectRecurringThemes(from: entries)
        XCTAssertTrue(themes.contains(where: { $0.label == "Travail" && $0.associatedMood == .stressed }))
    }

    func test_recurringThemes_detectsHashtags() async throws {
        let analyzer = LocalWellbeingAnalyzer()
        let entries = [
            JournalEntrySnapshotFactory.make(text: "Soirée avec #famille", mood: .happy),
            JournalEntrySnapshotFactory.make(text: "Repas dominical #famille", mood: .calm)
        ]
        let themes = try await analyzer.detectRecurringThemes(from: entries)
        XCTAssertTrue(themes.contains(where: { $0.label.lowercased() == "famille" }))
    }

    // MARK: - Trend summary

    func test_trendSummary_emptyEntries_returnsEmptyMessage() async throws {
        let analyzer = LocalWellbeingAnalyzer()
        let summary = try await analyzer.generateTrendSummary(from: [], period: .thirtyDays)
        XCTAssertEqual(summary.source, .local)
        XCTAssertTrue(summary.body.contains("Une première note"))
    }

    func test_trendSummary_neverIncludesMedicalLanguage() async throws {
        let analyzer = LocalWellbeingAnalyzer()
        let entries = JournalEntrySnapshotFactory.sample(count: 5, mood: .stressed, text: "stress")
        let summary = try await analyzer.generateTrendSummary(from: entries, period: .thirtyDays)
        let forbidden = ["dépressif", "anxieux", "diagnostic", "trouble", "pathologie"]
        for word in forbidden {
            XCTAssertFalse(summary.body.lowercased().contains(word), "Forbidden term: \(word)")
        }
    }

    func test_dominantMood_returnsMostFrequent() {
        let entries = [
            JournalEntrySnapshotFactory.make(mood: .happy),
            JournalEntrySnapshotFactory.make(mood: .happy),
            JournalEntrySnapshotFactory.make(mood: .sad)
        ]
        XCTAssertEqual(LocalWellbeingAnalyzer.dominantMood(in: entries), .happy)
    }
}
