import SwiftUI

/// Vue d'état générique de l'assistant : utilisée pour les cas
/// désactivé / indisponible / vide / erreur / chargement.
/// Garde un ton doux et non technique.
struct AssistantStateView: View {

    enum Kind {
        case disabled
        case unavailable
        case empty
        case loading
        case error(String)
    }

    let kind: Kind

    var body: some View {
        VStack(spacing: 10) {
            icon
                .font(.title2)
                .foregroundStyle(.secondary)
            Text(title)
                .font(.subheadline.weight(.semibold))
            Text(message)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder
    private var icon: some View {
        switch kind {
        case .disabled:    Image(systemName: "moon.zzz")
        case .unavailable: Image(systemName: "leaf")
        case .empty:       Image(systemName: "tray")
        case .loading:     ProgressView()
        case .error:       Image(systemName: "exclamationmark.bubble")
        }
    }

    private var title: String {
        switch kind {
        case .disabled:    return "Assistant désactivé"
        case .unavailable: return "Analyse locale uniquement"
        case .empty:       return "Pas encore assez d'éléments"
        case .loading:     return "Préparation de votre synthèse"
        case .error:       return "Une erreur est survenue"
        }
    }

    private var message: String {
        switch kind {
        case .disabled:
            return "Vous pouvez l'activer à tout moment depuis les réglages."
        case .unavailable:
            return "Les fonctionnalités avancées ne sont pas disponibles ici. Noctis utilise une analyse locale, qui reste entièrement sur votre appareil."
        case .empty:
            return "Quelques entrées supplémentaires permettront à l'assistant de proposer une lecture plus douce."
        case .loading:
            return "Cela ne devrait prendre qu'un instant."
        case .error(let message):
            return message
        }
    }
}
