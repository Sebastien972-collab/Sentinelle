import SwiftUI

/// Chaque proposition reste séparée du brouillon jusqu'à une validation explicite.
struct EntryRephraseSheet: View {
    @Environment(AppDependencies.self) private var dependencies
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: EntryAssistantViewModel?
    @State private var selectedMode: JournalRewriteMode = .rephrase
    @State private var generationNumber = 0
    @State private var showsOriginal = false

    let entry: JournalEntrySnapshot
    let onApply: (String) -> Void

    private var requestID: String {
        "\(entry.id)-\(selectedMode.rawValue)-\(generationNumber)"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SunsetGradientView().ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        modePicker
                        Text("Votre texte reste inchangé tant que vous n'appliquez pas la proposition. Le traitement se fait sur cet appareil.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        originalCard
                        if let viewModel {
                            stateCard(for: viewModel)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Aide à la rédaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") {
                        viewModel?.cancel()
                        dismiss()
                    }
                }
            }
            .task(id: requestID) {
                let model = viewModel ?? EntryAssistantViewModel(service: dependencies.wellbeingAssistantService)
                viewModel = model
                await model.rephrase(entry: entry, mode: selectedMode)
            }
            .onDisappear { viewModel?.cancel() }
        }
    }

    private var modePicker: some View {
        Picker("Action de rédaction", selection: $selectedMode) {
            ForEach(JournalRewriteMode.allCases) { mode in
                Text(mode.title).tag(mode)
            }
        }
        .pickerStyle(.menu)
        .frame(minHeight: 44)
        .accessibilityHint("Choisir une action prépare une nouvelle proposition.")
    }

    private var originalCard: some View {
        DisclosureGroup("Votre texte", isExpanded: $showsOriginal) {
            Text(entry.text)
                .font(.body)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 8)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder
    private func stateCard(for viewModel: EntryAssistantViewModel) -> some View {
        switch viewModel.rephraseState {
        case .idle:
            VStack(alignment: .leading, spacing: 12) {
                Text("Votre texte a été conservé.")
                retryButton(title: "Préparer une proposition")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        case .loading:
            VStack(alignment: .leading, spacing: 16) {
                ProgressView("Préparation de votre proposition…")
                    .accessibilityLabel("Préparation de votre proposition")
                Button("Annuler la génération") { viewModel.cancel() }
                    .buttonStyle(.bordered)
                    .frame(minHeight: 44)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
        case .ready(let result):
            proposalCard(result, viewModel: viewModel)
        case .error(let message):
            VStack(alignment: .leading, spacing: 12) {
                Label("Proposition indisponible", systemImage: "info.circle")
                    .font(.headline)
                Text(message)
                    .foregroundStyle(.secondary)
                retryButton(title: "Réessayer")
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
        }
    }

    private func proposalCard(_ result: WellbeingRephraseResult, viewModel: EntryAssistantViewModel) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Proposition")
                .font(.headline)
            Text(result.rephrasedText)
                .font(.body)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                // Protection si le mode a changé avant le démarrage de sa tâche.
                guard result.originalText == entry.text, result.mode == selectedMode else { return }
                onApply(result.rephrasedText)
                viewModel.cancel()
                dismiss()
            } label: {
                Label("Appliquer la proposition", systemImage: "checkmark")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .disabled(result.mode != selectedMode)

            retryButton(title: "Nouvelle proposition")
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
    }

    private func retryButton(title: LocalizedStringKey) -> some View {
        Button(title) {
            viewModel?.cancel()
            generationNumber += 1
        }
            .buttonStyle(.bordered)
            .frame(minHeight: 44)
    }
}
