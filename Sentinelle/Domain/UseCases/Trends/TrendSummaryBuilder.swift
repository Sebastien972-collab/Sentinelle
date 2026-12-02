import Foundation

enum TrendSummaryBuilder {
    static func build(
        period: TrendsPeriod,
        frequency: WritingFrequencyStats,
        primaryMood: DominantMood?,
        correlations: [MoodTagCorrelation]
    ) -> TrendSummary {

        var sentences: [String] = []
        sentences.append(rhythmSentence(frequency: frequency, period: period))

        if let primary = primaryMood {
            sentences.append(moodSentence(for: primary))
        }
        if let main = correlations.first {
            sentences.append("Le tag \(main.tag) revient souvent dans vos entrées associées à une humeur \(main.dominantMood.rawValue.lowercased()).")
        }

        return TrendSummary(
            title: "Votre période en quelques mots",
            body: sentences.joined(separator: " ")
        )
    }

    private static func rhythmSentence(frequency: WritingFrequencyStats, period: TrendsPeriod) -> String {
        let base = "Sur \(period.longLabel), vous avez écrit \(frequency.activeDays) jour\(frequency.activeDays > 1 ? "s" : "") sur \(frequency.totalDays)."
        switch frequency.regularityRatio {
        case 0.70...:
            return base + " Votre rythme d'écriture semble particulièrement régulier."
        case 0.45..<0.70:
            return base + " Cela traduit un rythme d'écriture plutôt régulier."
        case 0.20..<0.45:
            return base + " Le rythme reste occasionnel, ce qui est tout à fait normal."
        default:
            return base + " Quelques entrées suffisent déjà à observer vos ressentis."
        }
    }

    private static func moodSentence(for mood: DominantMood) -> String {
        let label = mood.moodType.rawValue.lowercased()
        switch mood.moodType {
        case .jubilant, .happy, .motivated, .calm:
            return "Cette période montre une présence plus fréquente d'émotions \(label)s."
        case .neutral:
            return "Le ton général semble plutôt équilibré, sans émotion dominante très marquée."
        case .confused, .tired:
            return "Certaines journées semblent avoir été plus chargées, avec un ressenti \(label) qui revient."
        case .stressed, .angry:
            return "Certaines journées semblent avoir été plus intenses, avec un ressenti \(label) qui revient."
        case .sad, .depressed:
            return "Cette période semble avoir traversé des moments plus sensibles."
        }
    }
}
