import SwiftUI

struct TrendSummaryCard: View {
    let summary: TrendSummary
    let subtitle: String

    var body: some View {
        TrendCardContainer(title: summary.title, subtitle: subtitle) {
            Text(summary.body)
                .font(.callout)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(3)
        }
    }
}
