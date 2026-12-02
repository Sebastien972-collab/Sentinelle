import SwiftUI

struct TrendsEmptyStateView: View {
    let state: TrendsEmptyState

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "leaf")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text(state.title)
                .font(.system(.title3, design: .serif, weight: .semibold))
                .multilineTextAlignment(.center)

            Text(state.message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}
