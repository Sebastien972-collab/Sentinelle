import Foundation

/// Section visible dans l'écran Tendances.
/// La décision d'afficher une section vit dans le ViewModel : la vue se contente
/// d'itérer sur `visibleSections` et de rendre la card correspondante.
enum TrendSection: Identifiable, Equatable {
    case summary(TrendSummary, subtitle: String)
    case emotionalChart([EmotionalDataPoint], TrendsPeriod)
    case writingFrequency(WritingFrequencyStats, TrendsPeriod)
    case dominantMoods([DominantMood])
    case recurringThemes([RecurringTheme])
    case moodTagCorrelations([MoodTagCorrelation])
    case reflectionSuggestions([ReflectionSuggestion])
    case assistantAdvice([AssistantAdvice])

    var id: String {
        switch self {
        case .summary:               return "summary"
        case .emotionalChart:        return "emotionalChart"
        case .writingFrequency:      return "writingFrequency"
        case .dominantMoods:         return "dominantMoods"
        case .recurringThemes:       return "recurringThemes"
        case .moodTagCorrelations:   return "moodTagCorrelations"
        case .reflectionSuggestions: return "reflectionSuggestions"
        case .assistantAdvice:       return "assistantAdvice"
        }
    }
}

/// État vide global de l'écran : affiché quand aucune section n'est pertinente.
struct TrendsEmptyState: Equatable {
    let title: String
    let message: String
}
