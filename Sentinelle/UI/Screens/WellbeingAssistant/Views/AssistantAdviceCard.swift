import SwiftUI

struct AssistantAdviceCard: View {
    let advices: [AssistantAdvice]

    var body: some View {
        TrendCardContainer(
            title: "Les conseils de votre assistant",
            subtitle: "Des suggestions simples pour accompagner votre pratique"
        ) {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(advices.prefix(3)) { advice in
                    row(for: advice)
                }
            }
        }
    }

    private func row(for advice: AssistantAdvice) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(advice.title)
                .font(.subheadline.weight(.semibold))
            Text(advice.body)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
