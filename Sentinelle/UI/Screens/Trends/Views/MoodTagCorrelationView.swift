import SwiftUI

struct MoodTagCorrelationView: View {
    let correlations: [MoodTagCorrelation]

    var body: some View {
        TrendCardContainer(
            title: "Tags et humeurs",
            subtitle: "Ajoutez des #tags dans vos entrées pour explorer leurs associations"
        ) {
            if correlations.isEmpty {
                emptyState
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(correlations.prefix(5)) { correlation in
                        correlationRow(correlation)
                    }
                }
            }
        }
    }

    private func correlationRow(_ correlation: MoodTagCorrelation) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Text("#\(correlation.tag)")
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.white.opacity(0.1))
                .clipShape(Capsule())

            VStack(alignment: .leading, spacing: 2) {
                Text("Souvent associé à \(correlation.dominantMood.rawValue.lowercased())")
                    .font(.footnote)
                Text("\(correlation.occurrences) sur \(correlation.totalForTag) apparition\(correlation.totalForTag > 1 ? "s" : "")")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(Mood(type: correlation.dominantMood).icon)
                .font(.title3)
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Aucune corrélation pour l'instant.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text("Astuce : insérez des mots-clés sous la forme #travail ou #famille dans vos entrées pour suivre les sujets qui reviennent.")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}
