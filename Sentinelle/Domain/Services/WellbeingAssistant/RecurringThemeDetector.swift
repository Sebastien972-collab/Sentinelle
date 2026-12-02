import Foundation

/// Détecte des thèmes récurrents locaux à partir :
/// - des hashtags présents dans le texte / titre,
/// - de mots-clés thématiques fréquents (travail, sommeil, famille, etc.).
enum RecurringThemeDetector {

    /// Mapping thème → mots-clés associés (normalisés sans diacritiques).
    private static let themeKeywords: [(label: String, keywords: Set<String>)] = [
        ("Travail",     ["travail", "boulot", "bureau", "reunion", "collegue", "projet", "client", "deadline"]),
        ("Sommeil",     ["sommeil", "dormir", "dodo", "nuit", "insomnie", "reveil", "couche", "fatigue", "fatiguee"]),
        ("Famille",     ["famille", "parents", "enfants", "frere", "soeur", "maman", "papa"]),
        ("Sport",       ["sport", "course", "running", "musculation", "yoga", "marche", "natation", "velo", "gym"]),
        ("Motivation",  ["motivation", "objectif", "but", "envie", "elan", "ambition"]),
        ("Fatigue",     ["fatigue", "fatiguee", "epuise", "epuisee", "saturee", "lourd", "lourde"]),
        ("Projets",     ["projet", "projets", "creation", "idee", "lancement"]),
        ("Relations",   ["ami", "amie", "amis", "amitie", "couple", "amour", "rendez-vous"]),
        ("Organisation", ["organisation", "planning", "agenda", "todo", "liste", "calendrier"])
    ]

    private static let stopwords: Set<String> = [
        "le", "la", "les", "un", "une", "des", "de", "du", "et", "ou", "mais", "donc", "or",
        "ni", "car", "je", "tu", "il", "elle", "nous", "vous", "ils", "elles", "se", "ce",
        "cet", "cette", "ces", "mon", "ma", "mes", "ton", "ta", "tes", "son", "sa", "ses"
    ]

    static func detect(in entries: [JournalEntrySnapshot]) -> [RecurringTheme] {
        guard !entries.isEmpty else { return [] }

        var hits: [String: (count: Int, moods: [MoodType: Int])] = [:]

        for entry in entries {
            let normalised = normalise(entry.title + " " + entry.text)
            let detected = detectedLabels(in: normalised, hashtags: extractHashtags(from: entry))
            for label in detected {
                var current = hits[label] ?? (0, [:])
                current.count += 1
                current.moods[entry.moodType, default: 0] += 1
                hits[label] = current
            }
        }

        return hits
            .filter { $0.value.count >= 2 }
            .map { entry in
                let dominantMood = entry.value.moods.max(by: { $0.value < $1.value })?.key
                return RecurringTheme(
                    label: entry.key,
                    occurrences: entry.value.count,
                    associatedMood: dominantMood
                )
            }
            .sorted { $0.occurrences > $1.occurrences }
    }

    // MARK: - Helpers

    private static func normalise(_ text: String) -> String {
        text.folding(options: .diacriticInsensitive, locale: .current).lowercased()
    }

    private static func detectedLabels(in normalisedText: String, hashtags: Set<String>) -> Set<String> {
        var labels: Set<String> = []
        for (label, keywords) in themeKeywords {
            for keyword in keywords {
                if normalisedText.contains(keyword) {
                    labels.insert(label)
                    break
                }
            }
        }
        // Hashtags : on capitalise pour servir de label thématique direct.
        for tag in hashtags where !stopwords.contains(tag) {
            labels.insert(tag.capitalized)
        }
        return labels
    }

    private static func extractHashtags(from entry: JournalEntrySnapshot) -> Set<String> {
        var tags: Set<String> = []
        let sources = [entry.title, entry.text]
        let pattern = #/#([\p{L}0-9_]{2,30})/#
        for source in sources {
            for match in source.matches(of: pattern) {
                let raw = String(match.output.1).trimmingCharacters(in: .whitespacesAndNewlines)
                guard !raw.isEmpty else { continue }
                let normalised = raw.folding(options: .diacriticInsensitive, locale: .current).lowercased()
                tags.insert(normalised)
            }
        }
        return tags
    }
}
