import SwiftUI

/// Feuille de prévisualisation d'une reformulation avant remplacement.
/// L'utilisateur garde le contrôle : aucune modification sans validation.
struct EntryRephraseSheet: View {
    @Environment(AppDependencies.self) private var dependencies
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: EntryAssistantViewModel?

    let entry: JournalEntrySnapshot
    let onApply: (String) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                SunsetGradientView().ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    if let viewModel {
                        content(for: viewModel)
                    }
                }
            }
            .navigationTitle("Reformulation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
            .onAppear {
                if viewModel == nil {
                    viewModel = EntryAssistantViewModel(service: dependencies.wellbeingAssistantService)
                }
                Task { await viewModel?.rephrase(entry: entry) }
            }
        }
    }

    @ViewBuilder
    private func content(for viewModel: EntryAssistantViewModel) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            disclaimerCard

            originalCard
            stateCard(for: viewModel)
        }
        .padding(20)
    }

    private var disclaimerCard: some View {
        Text("La reformulation reste à titre indicatif et n'est jamais appliquée sans votre validation.")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var originalCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Votre texte")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(entry.text)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder
    private func stateCard(for viewModel: EntryAssistantViewModel) -> some View {
        switch viewModel.rephraseState {
        case .idle, .loading:
            AssistantStateView(kind: .loading)
        case .ready(let result):
            VStack(alignment: .leading, spacing: 12) {
                Text("Proposition")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(result.rephrasedText)
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    onApply(result.rephrasedText)
                    dismiss()
                } label: {
                    Label("Utiliser cette reformulation", systemImage: "checkmark.circle.fill")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(.tint, in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 18))
        case .error(let message):
            AssistantStateView(kind: .error(message))
        }
    }
}
