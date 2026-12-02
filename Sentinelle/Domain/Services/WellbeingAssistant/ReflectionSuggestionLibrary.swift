import Foundation

/// Bibliothèque locale de questions de réflexion, classée par humeur.
/// Toutes les formulations restent bienveillantes, prudentes, non médicales.
enum ReflectionSuggestionLibrary {

    static let genericSuggestions: [ReflectionSuggestion] = [
        ReflectionSuggestion(prompt: "Qu'aimeriez-vous retenir de cette journée ?"),
        ReflectionSuggestion(prompt: "Y a-t-il un moment où vous vous êtes senti plus présent ?"),
        ReflectionSuggestion(prompt: "Quel petit geste pourrait rendre demain un peu plus léger ?")
    ]

    static func suggestions(for mood: MoodType) -> [ReflectionSuggestion] {
        switch mood {
        case .jubilant, .happy:
            return [
                ReflectionSuggestion(prompt: "Qu'est-ce qui a contribué à cette sensation positive aujourd'hui ?"),
                ReflectionSuggestion(prompt: "Y a-t-il une personne ou un moment que vous aimeriez remercier ?"),
                ReflectionSuggestion(prompt: "Comment pourriez-vous reproduire ce climat un autre jour ?")
            ]
        case .motivated:
            return [
                ReflectionSuggestion(prompt: "Quel pas concret avez-vous envie de poser bientôt ?"),
                ReflectionSuggestion(prompt: "Qu'est-ce qui nourrit cette énergie en ce moment ?"),
                ReflectionSuggestion(prompt: "Y a-t-il un point sur lequel vous aimeriez ralentir un peu ?")
            ]
        case .calm:
            return [
                ReflectionSuggestion(prompt: "Qu'est-ce qui a aidé à installer ce calme ?"),
                ReflectionSuggestion(prompt: "Y a-t-il un moment de la journée que vous aimeriez prolonger ?"),
                ReflectionSuggestion(prompt: "Qu'avez-vous envie de garder en mémoire de cette journée ?")
            ]
        case .neutral:
            return genericSuggestions
        case .stressed:
            return [
                ReflectionSuggestion(prompt: "Qu'est-ce qui vous a demandé le plus d'énergie aujourd'hui ?"),
                ReflectionSuggestion(prompt: "Y a-t-il une chose que vous pourriez déposer pour ce soir ?"),
                ReflectionSuggestion(prompt: "Quel geste simple pourrait vous apaiser un peu ?")
            ]
        case .tired:
            return [
                ReflectionSuggestion(prompt: "Qu'est-ce qui pourrait nourrir votre repos ce soir ?"),
                ReflectionSuggestion(prompt: "Y a-t-il quelque chose que vous pouvez remettre à demain sans culpabilité ?"),
                ReflectionSuggestion(prompt: "Comment vous parleriez-vous à vous-même comme à un proche fatigué ?")
            ]
        case .sad, .depressed:
            return [
                ReflectionSuggestion(prompt: "Qu'est-ce qui pourrait, même très légèrement, vous faire du bien là, maintenant ?"),
                ReflectionSuggestion(prompt: "Y a-t-il une personne avec qui vous aimeriez échanger ?"),
                ReflectionSuggestion(prompt: "Quel souvenir doux pourriez-vous rappeler en mémoire ?")
            ]
        case .angry:
            return [
                ReflectionSuggestion(prompt: "Qu'est-ce qui a touché un point sensible aujourd'hui ?"),
                ReflectionSuggestion(prompt: "Y a-t-il un besoin que cette journée a fait remonter ?"),
                ReflectionSuggestion(prompt: "Comment pourriez-vous prendre soin de cette émotion sans la juger ?")
            ]
        case .confused:
            return [
                ReflectionSuggestion(prompt: "Quelle question reste la plus présente en vous ce soir ?"),
                ReflectionSuggestion(prompt: "Y a-t-il une décision que vous pouvez laisser mûrir ?"),
                ReflectionSuggestion(prompt: "Qu'est-ce qui pourrait vous aider à y voir un peu plus clair demain ?")
            ]
        }
    }
}
