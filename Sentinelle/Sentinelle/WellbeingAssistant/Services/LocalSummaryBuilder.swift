import Foundation

/// Construit un résumé textuel local pour une période.
/// Choix volontaire de formulations prudentes et non médicales.
enum LocalSummaryBuilder {

    static func build(
        period: TrendsPeriod,
        entryCount: Int,
        activeDays: Int,
        dominantMood: MoodType?,
        mainTheme: RecurringTheme?
    ) -> String {

        var parts: [String] = []
        parts.append(rhythmSentence(period: period, entryCount: entryCount, activeDays: activeDays))

        if let dominantMood {
            parts.append(moodSentence(for: dominantMood))
        }

        if let mainTheme {
            parts.append(themeSentence(for: mainTheme))
        }

        parts.append("Vous pouvez explorer ce que cette période vous évoque, sans en tirer de conclusion définitive.")
        return parts.joined(separator: " ")
    }

    private static func rhythmSentence(period: TrendsPeriod, entryCount: Int, activeDays: Int) -> String {
        let plural = entryCount > 1 ? "s" : ""
        return "Sur \(period.longLabel), vous avez écrit \(entryCount) entrée\(plural) sur \(activeDays) jour\(activeDays > 1 ? "s" : "")."
    }

    private static func moodSentence(for mood: MoodType) -> String {
        switch mood {
        case .jubilant, .happy, .motivated, .calm:
            return "Une présence régulière d'émotions \(mood.rawValue.lowercased())s ressort de cette période."
        case .neutral:
            return "Le ton général semble plutôt équilibré, sans émotion dominante très marquée."
        case .tired, .confused:
            return "Certaines journées semblent avoir été plus chargées, avec un ressenti \(mood.rawValue.lowercased()) qui revient."
        case .stressed, .angry:
            return "Quelques journées semblent avoir été plus intenses, avec un ressenti \(mood.rawValue.lowercased()) qui revient."
        case .sad, .depressed:
            return "Cette période semble avoir traversé des moments plus sensibles."
        }
    }

    private static func themeSentence(for theme: RecurringTheme) -> String {
        var sentence = "Le thème \(theme.label) revient souvent sur cette période"
        if let mood = theme.associatedMood {
            sentence += ", parfois associé à un ressenti \(mood.rawValue.lowercased())"
        }
        sentence += "."
        return sentence
    }
}
