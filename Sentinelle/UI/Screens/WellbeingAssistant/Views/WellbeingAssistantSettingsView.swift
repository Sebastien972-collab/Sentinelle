import SwiftUI

struct WellbeingAssistantSettingsView: View {
    @Environment(AppDependencies.self) private var dependencies
    @State private var viewModel: WellbeingAssistantSettingsViewModel?

    var body: some View {
        ZStack {
            SunsetGradientView().ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                if let viewModel {
                    content(for: viewModel)
                }
            }
        }
        .navigationTitle("Assistant")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if viewModel == nil {
                viewModel = WellbeingAssistantSettingsViewModel(service: dependencies.wellbeingAssistantService)
            }
            viewModel?.refreshAvailability()
        }
    }

    private func content(for viewModel: WellbeingAssistantSettingsViewModel) -> some View {
        VStack(spacing: 22) {
            introCard(viewModel)
            mainToggleCard(viewModel)

            if viewModel.preferences.isEnabled {
                if viewModel.shouldShowAppleIntelligenceOption {
                    appleIntelligenceCard(viewModel)
                }
                featuresCard(viewModel)
            }

            Text(viewModel.privacyFooter)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
        .padding(20)
    }

    // MARK: - Sections

    private func introCard(_ viewModel: WellbeingAssistantSettingsViewModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Assistant de bien-être", systemImage: "sparkles")
                .font(.system(.headline, design: .serif))
            Text(viewModel.introMessage)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func mainToggleCard(_ viewModel: WellbeingAssistantSettingsViewModel) -> some View {
        Toggle(isOn: Binding(
            get: { viewModel.preferences.isEnabled },
            set: { viewModel.setEnabled($0) }
        )) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Activer l'assistant").font(.body)
                Text("Aide à la rédaction, suggestions et synthèses.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func appleIntelligenceCard(_ viewModel: WellbeingAssistantSettingsViewModel) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Fonctionnalités avancées", systemImage: "wand.and.stars")
                .font(.headline)

            Toggle(isOn: Binding(
                get: { viewModel.preferences.useAdvancedIntelligenceIfAvailable && viewModel.canEnableAppleIntelligence },
                set: { viewModel.setUseAdvancedIntelligence($0) }
            )) {
                Text("Utiliser Apple Intelligence sur cet appareil")
            }
            .disabled(!viewModel.canEnableAppleIntelligence)

            Toggle(isOn: Binding(
                get: { viewModel.preferences.preferLocalAnalysisOnly },
                set: { viewModel.setPreferLocalAnalysisOnly($0) }
            )) {
                Text("Utiliser les analyses sans Apple Intelligence")
            }

            if let status = viewModel.appleIntelligenceStatusMessage {
                Text(status)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func featuresCard(_ viewModel: WellbeingAssistantSettingsViewModel) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Détails", systemImage: "slider.horizontal.3")
                .font(.headline)

            Toggle(isOn: Binding(
                get: { viewModel.preferences.enableRephrasing },
                set: { viewModel.setRephrasingEnabled($0) }
            )) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Aide à la rédaction")
                    Text("Nécessite Apple Intelligence. Vous validez chaque proposition avant de remplacer votre texte.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Toggle(isOn: Binding(
                get: { viewModel.preferences.enableReflectionSuggestions },
                set: { viewModel.setReflectionEnabled($0) }
            )) {
                Text("Suggestions de réflexion")
            }
            Toggle(isOn: Binding(
                get: { viewModel.preferences.enableTrendSummaries },
                set: { viewModel.setTrendSummariesEnabled($0) }
            )) {
                Text("Synthèses de tendances")
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    NavigationStack {
        WellbeingAssistantSettingsView()
    }
    .environment(AppDependencies())
}
