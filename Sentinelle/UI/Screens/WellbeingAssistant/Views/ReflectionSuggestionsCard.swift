import SwiftUI

struct ReflectionSuggestionsCard: View {
    let suggestions: [ReflectionSuggestion]

    var body: some View {
        TrendCardContainer(
            title: "Pistes de réflexion",
            subtitle: "Quelques questions douces à explorer"
        ) {
            if suggestions.isEmpty {
                Text("Aucune suggestion à proposer pour le moment.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(suggestions.prefix(4)) { suggestion in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "sparkle")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .padding(.top, 4)
                            Text(suggestion.prompt)
                                .font(.subheadline)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }
}
