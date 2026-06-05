import Foundation

struct WellbeingRephraseResult: Identifiable, Equatable {
    let id: UUID
    let originalText: String
    let rephrasedText: String
    let source: WellbeingAnalysisSource

    init(
        id: UUID = UUID(),
        originalText: String,
        rephrasedText: String,
        source: WellbeingAnalysisSource
    ) {
        self.id = id
        self.originalText = originalText
        self.rephrasedText = rephrasedText
        self.source = source
    }
}
