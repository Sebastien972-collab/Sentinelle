import Foundation

struct ReflectionSuggestion: Identifiable, Equatable, Hashable {
    let id: UUID
    let prompt: String

    init(id: UUID = UUID(), prompt: String) {
        self.id = id
        self.prompt = prompt
    }
}
