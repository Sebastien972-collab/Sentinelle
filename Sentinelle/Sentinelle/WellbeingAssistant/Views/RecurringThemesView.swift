import SwiftUI

struct RecurringThemesView: View {
    let themes: [RecurringTheme]

    var body: some View {
        TrendCardContainer(
            title: "Thèmes récurrents",
            subtitle: "Sujets qui reviennent dans vos entrées"
        ) {
            if themes.isEmpty {
                Text("Aucun thème ne ressort encore sur cette période.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(themes.prefix(5)) { theme in
                        row(for: theme)
                    }
                }
            }
        }
    }

    private func row(for theme: RecurringTheme) -> some View {
        HStack(spacing: 10) {
            Text(theme.label)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.white.opacity(0.10))
                .clipShape(Capsule())

            if let mood = theme.associatedMood {
                Text("Souvent associé à \(mood.rawValue.lowercased())")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(theme.occurrences)x")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
            if let mood = theme.associatedMood {
                Text(Mood(type: mood).icon).font(.body)
            }
        }
    }
}
