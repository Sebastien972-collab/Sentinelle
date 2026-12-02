import SwiftUI

struct WritingFrequencyCard: View {
    let stats: WritingFrequencyStats
    let period: TrendsPeriod

    var body: some View {
        TrendCardContainer(
            title: "Fréquence d'écriture",
            subtitle: stats.regularityLabel
        ) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Vous avez écrit \(stats.activeDays) jour\(stats.activeDays > 1 ? "s" : "") sur les \(period.days) derniers jours.")
                    .font(.subheadline)
                    .foregroundStyle(.primary)

                HStack(spacing: 12) {
                    metricBlock(value: "\(stats.totalEntries)", label: "Entrées")
                    metricBlock(value: "\(stats.activeDays)", label: "Jours actifs")
                    metricBlock(value: "\(stats.inactiveDays)", label: "Jours sans")
                    metricBlock(value: "\(stats.longestStreak)", label: "Série max")
                }

                ProgressView(value: stats.regularityRatio)
                    .progressViewStyle(.linear)
                    .tint(.cyan)
                    .accessibilityLabel("Régularité \(Int(stats.regularityRatio * 100)) pour cent")
            }
        }
    }

    private func metricBlock(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(.title3, design: .rounded, weight: .semibold))
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
