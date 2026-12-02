import Foundation

/// Conseils locaux courts, ancrés dans les observations de la période.
/// Toujours prudents, jamais médicaux, toujours optionnels pour l'utilisateur.
enum AssistantAdviceLibrary {

    static func advices(
        dominantMood: MoodType?,
        mainTheme: RecurringTheme?,
        activeDays: Int,
        totalDays: Int
    ) -> [AssistantAdvice] {
        var result: [AssistantAdvice] = []

        if let advice = rhythmAdvice(activeDays: activeDays, totalDays: totalDays) {
            result.append(advice)
        }
        if let mood = dominantMood, let advice = moodAdvice(for: mood) {
            result.append(advice)
        }
        if let theme = mainTheme, let advice = themeAdvice(for: theme) {
            result.append(advice)
        }

        return result
    }

    // MARK: - Heuristics

    private static func rhythmAdvice(activeDays: Int, totalDays: Int) -> AssistantAdvice? {
        guard totalDays > 0 else { return nil }
        let ratio = Double(activeDays) / Double(totalDays)
        switch ratio {
        case 0.70...:
            return AssistantAdvice(
                title: "Garder votre rythme",
                body: "Votre régularité d'écriture semble installée. Vous pouvez continuer à votre rythme, sans pression."
            )
        case 0.30..<0.70:
            return AssistantAdvice(
                title: "Un rendez-vous régulier",
                body: "Vous pourriez essayer un court moment fixe dans la journée pour poser une ou deux phrases : cela suffit souvent à observer plus de tendances."
            )
        default:
            return AssistantAdvice(
                title: "Commencer petit",
                body: "Quelques mots, même très courts, peuvent suffire à enrichir vos prochaines synthèses. Aucun objectif de quantité."
            )
        }
    }

    private static func moodAdvice(for mood: MoodType) -> AssistantAdvice? {
        switch mood {
        case .jubilant, .happy:
            return AssistantAdvice(
                title: "Cultiver ce qui fait du bien",
                body: "Vous pourriez noter ce qui semble avoir contribué à cette tonalité positive, pour pouvoir y revenir plus tard."
            )
        case .motivated:
            return AssistantAdvice(
                title: "Avancer sans s'épuiser",
                body: "Cette énergie peut donner envie de tout faire d'un coup. Il peut être utile de découper en petits pas et de prévoir un temps de pause."
            )
        case .calm:
            return AssistantAdvice(
                title: "Prolonger les moments calmes",
                body: "Vous pourriez identifier les ingrédients de ces journées plus paisibles : lieu, horaires, activités. Ce repérage peut devenir précieux."
            )
        case .neutral:
            return nil
        case .stressed, .angry:
            return AssistantAdvice(
                title: "Laisser un peu de place",
                body: "Quelques minutes pour respirer ou marcher peuvent aider à déposer un peu de pression. Ce n'est pas une obligation, simplement une piste."
            )
        case .tired:
            return AssistantAdvice(
                title: "Prendre soin de votre repos",
                body: "Vous pourriez observer ce qui nourrit ou abîme votre énergie ces jours-ci. Le repos compte autant que l'action."
            )
        case .confused:
            return AssistantAdvice(
                title: "Y voir plus clair, doucement",
                body: "Écrire les questions, sans chercher de réponse immédiate, peut aider à laisser les choses se poser d'elles-mêmes."
            )
        case .sad, .depressed:
            return AssistantAdvice(
                title: "Être tendre avec vous",
                body: "Cette période semble traverser des moments sensibles. Vous pouvez vous parler comme à un proche, avec la même douceur."
            )
        }
    }

    private static func themeAdvice(for theme: RecurringTheme) -> AssistantAdvice? {
        switch theme.label {
        case "Travail":
            return AssistantAdvice(
                title: "Poser des limites au travail",
                body: "Le sujet du travail revient souvent. Il peut être utile de noter ce qui pèse le plus, pour mieux le distinguer de ce qui vous nourrit."
            )
        case "Sommeil":
            return AssistantAdvice(
                title: "Observer votre sommeil",
                body: "Le sommeil semble présent dans vos entrées. Suivre la qualité de vos nuits pendant quelques jours peut aider à voir des liens."
            )
        case "Famille", "Relations":
            return AssistantAdvice(
                title: "Mettre des mots sur vos relations",
                body: "Les relations reviennent dans vos pages. Vous pouvez explorer ce que chacune vous apporte ou vous coûte, à votre rythme."
            )
        case "Sport":
            return AssistantAdvice(
                title: "Rester à votre écoute",
                body: "L'activité physique semble présente. Continuer à noter ce que vous ressentez après peut aider à doser ce qui vous va le mieux."
            )
        case "Organisation", "Projets":
            return AssistantAdvice(
                title: "Choisir une priorité par jour",
                body: "Beaucoup d'idées et de projets émergent. Identifier une seule priorité par jour peut alléger la charge mentale."
            )
        default:
            return nil
        }
    }
}
