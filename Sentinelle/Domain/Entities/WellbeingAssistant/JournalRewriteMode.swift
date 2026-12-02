import Foundation

enum JournalRewriteMode: String, CaseIterable, Identifiable, Sendable {
    case correct
    case rephrase
    case smooth
    case shorten

    var id: String { rawValue }

    var title: String {
        switch self {
        case .correct: return String(localized: "Corriger")
        case .rephrase: return String(localized: "Reformuler")
        case .smooth: return String(localized: "Fluidifier")
        case .shorten: return String(localized: "Raccourcir")
        }
    }

    var instruction: String {
        switch self {
        case .correct:
            return "Corrige seulement l'orthographe, les accords et la ponctuation. Conserve les mots et la structure autant que possible."
        case .rephrase:
            return "Améliore naturellement la formulation en conservant la voix et le niveau de langue de l'auteur."
        case .smooth:
            return "Améliore l'enchaînement des phrases et les transitions, sans ajouter de liens de causalité absents du texte."
        case .shorten:
            return "Supprime les répétitions et les longueurs en conservant les faits, les émotions, les nuances et les incertitudes."
        }
    }
}
