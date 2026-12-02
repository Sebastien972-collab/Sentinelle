import Foundation

/// Heuristique locale d'analyse de tonalité.
/// Voulu volontairement prudent : ne fait jamais de diagnostic,
/// renvoie un ton dominant et un score interne de confiance.
enum EmotionalToneHeuristic {

    private static let calmKeywords: Set<String> = [
        "calme", "serein", "sereine", "doux", "douce", "paisible", "tranquille", "apaisé", "apaisée", "repos"
    ]
    private static let warmKeywords: Set<String> = [
        "merci", "gratitude", "heureux", "heureuse", "joie", "sourire", "tendre", "rire", "aimer", "aimé"
    ]
    private static let energisedKeywords: Set<String> = [
        "motivé", "motivée", "envie", "projet", "objectif", "élan", "avancer", "progresser", "énergie"
    ]
    private static let heavyKeywords: Set<String> = [
        "fatigué", "fatiguée", "stress", "stressé", "stressée", "épuisé", "épuisée", "triste",
        "déçu", "déçue", "découragé", "découragée", "lourd", "lourde", "anxieux", "anxieuse",
        "pression", "trop", "n'arrive", "n'en peux", "saturé", "saturée"
    ]

    static func tone(forText text: String) -> (tone: EmotionalTone, score: Int) {
        let lowered = text.folding(options: .diacriticInsensitive, locale: .current).lowercased()

        var counts: [EmotionalTone: Int] = [:]
        counts[.calm] = match(lowered, against: calmKeywords)
        counts[.warm] = match(lowered, against: warmKeywords)
        counts[.energised] = match(lowered, against: energisedKeywords)
        counts[.heavy] = match(lowered, against: heavyKeywords)

        let total = counts.values.reduce(0, +)
        guard total > 0 else { return (.neutral, 0) }

        let positive = (counts[.calm] ?? 0) + (counts[.warm] ?? 0) + (counts[.energised] ?? 0)
        let negative = counts[.heavy] ?? 0

        if positive > 0 && negative > 0 && abs(positive - negative) <= 1 {
            return (.mixed, total)
        }

        let top = counts.max(by: { $0.value < $1.value })
        return (top?.key ?? .neutral, top?.value ?? 0)
    }

    static func tone(forMood mood: MoodType) -> EmotionalTone {
        switch mood {
        case .calm: return .calm
        case .happy, .jubilant: return .warm
        case .motivated: return .energised
        case .neutral, .confused: return .neutral
        case .stressed, .angry, .sad, .depressed, .tired: return .heavy
        }
    }

    static func resolve(textTone: (tone: EmotionalTone, score: Int), moodTone: EmotionalTone) -> (tone: EmotionalTone, confidence: Double) {
        if textTone.score == 0 {
            return (moodTone, 0.45)
        }

        let baseConfidence = min(0.55 + Double(textTone.score) * 0.1, 0.9)

        if textTone.tone == moodTone {
            return (textTone.tone, min(baseConfidence + 0.05, 0.95))
        }

        if textTone.tone == .mixed {
            return (.mixed, baseConfidence)
        }

        return (textTone.tone, baseConfidence)
    }

    static func explanation(for tone: EmotionalTone) -> String {
        switch tone {
        case .calm:      return "Cette entrée semble exprimer une tonalité plutôt calme."
        case .warm:      return "Cette entrée semble porter une tonalité chaleureuse."
        case .energised: return "Cette entrée évoque une certaine énergie et de l'élan."
        case .mixed:     return "Cette entrée semble contenir plusieurs émotions mélangées."
        case .heavy:     return "Certains mots peuvent évoquer une journée plus chargée."
        case .neutral:   return "Cette entrée semble exprimer une tonalité plutôt posée."
        }
    }

    private static func match(_ lowered: String, against keywords: Set<String>) -> Int {
        keywords.reduce(0) { partial, keyword in
            let normalised = keyword.folding(options: .diacriticInsensitive, locale: .current)
            return partial + (lowered.contains(normalised) ? 1 : 0)
        }
    }
}
