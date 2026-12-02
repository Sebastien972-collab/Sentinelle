import Foundation

struct WellbeingRephraseResult: Identifiable, Equatable, Sendable {
    let id: UUID
    let originalText: String
    let rephrasedText: String
    let source: WellbeingAnalysisSource
    let mode: JournalRewriteMode

    init(
        id: UUID = UUID(),
        originalText: String,
        rephrasedText: String,
        source: WellbeingAnalysisSource,
        mode: JournalRewriteMode = .rephrase
    ) {
        self.id = id
        self.originalText = originalText
        self.rephrasedText = rephrasedText
        self.source = source
        self.mode = mode
    }
}
