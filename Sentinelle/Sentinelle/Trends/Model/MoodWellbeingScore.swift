import Foundation

extension MoodType {
    /// Score de bien-être normalisé (0 = bas, 1 = élevé).
    /// Utilisé pour visualiser l'évolution émotionnelle sans la médicaliser.
    var wellbeingScore: Double {
        switch self {
        case .jubilant:  return 1.00
        case .happy:     return 0.85
        case .motivated: return 0.80
        case .calm:      return 0.70
        case .neutral:   return 0.50
        case .confused:  return 0.40
        case .tired:     return 0.35
        case .stressed:  return 0.30
        case .sad:       return 0.25
        case .angry:     return 0.20
        case .depressed: return 0.10
        }
    }
}
