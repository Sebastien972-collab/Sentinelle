import SwiftUI

struct DominantMoodsView: View {
    let moods: [DominantMood]

    var body: some View {
        TrendCardContainer(
            title: "Humeurs dominantes",
            subtitle: "Ce qui revient le plus dans vos entrées"
        ) {
            if moods.isEmpty {
                emptyState
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    if let primary = moods.first {
                        primaryMoodHeader(primary)
                    }
                    Divider().opacity(0.4)
                    ForEach(moods.prefix(5)) { mood in
                        moodRow(mood)
                    }
                }
            }
        }
    }

    private func primaryMoodHeader(_ mood: DominantMood) -> some View {
        HStack(spacing: 12) {
            Text(Mood(type: mood.moodType).icon)
                .font(.system(size: 36))
            VStack(alignment: .leading, spacing: 2) {
                Text("Humeur principale")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(mood.moodType.rawValue)
                    .font(.system(.title3, design: .serif, weight: .semibold))
            }
            Spacer()
            Text("\(mood.sharePercent)%")
                .font(.system(.title3, design: .rounded, weight: .bold))
                .foregroundStyle(.secondary)
        }
    }

    private func moodRow(_ mood: DominantMood) -> some View {
        HStack(spacing: 10) {
            Text(Mood(type: mood.moodType).icon)
                .font(.title3)
            Text(mood.moodType.rawValue)
                .font(.subheadline)
            Spacer()
            Text("\(mood.count) entrée\(mood.count > 1 ? "s" : "")")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("\(mood.sharePercent)%")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 36, alignment: .trailing)
        }
    }

    private var emptyState: some View {
        Text("Pas encore assez d'humeurs renseignées sur cette période.")
            .font(.footnote)
            .foregroundStyle(.secondary)
    }
}
