import Foundation

enum AssistantError: LocalizedError, Equatable {
    case disabled
    case unavailable
    case notEnoughContent
    case rephrasingDisabledByPreference
    case contentTooLong
    case unsupportedLanguage
    case modelNotReady
    case appleIntelligenceNotEnabled
    case generationDeclined
    case rateLimited
    case generationFailed
    case emptyResult

    var errorDescription: String? {
        switch self {
        case .disabled:
            return String(localized: "L'assistant est désactivé.")
        case .unavailable:
            return String(localized: "La reformulation avec Apple Intelligence n'est pas disponible sur cet appareil. Vous pouvez continuer à écrire manuellement.")
        case .notEnoughContent:
            return String(localized: "Ajoutez du texte pour obtenir une proposition.")
        case .rephrasingDisabledByPreference:
            return String(localized: "Activez Apple Intelligence dans les réglages de l'assistant pour utiliser la reformulation. Votre texte reste inchangé.")
        case .contentTooLong:
            return String(localized: "Cette entrée est trop longue pour une seule reformulation sur cet appareil. Votre texte est conservé et vous pouvez continuer à l'écrire manuellement.")
        case .unsupportedLanguage:
            return String(localized: "La langue de cette entrée n'est pas prise en charge par Apple Intelligence. Votre texte reste inchangé.")
        case .modelNotReady:
            return String(localized: "Le modèle Apple Intelligence n'est pas encore prêt. Réessayez après son téléchargement.")
        case .appleIntelligenceNotEnabled:
            return String(localized: "Activez Apple Intelligence dans les réglages de l'appareil pour utiliser la reformulation.")
        case .generationDeclined:
            return String(localized: "Apple Intelligence n'a pas proposé de reformulation pour ce texte. Vous pouvez le conserver et continuer à écrire.")
        case .rateLimited:
            return String(localized: "Apple Intelligence est occupée. Réessayez dans un instant ; votre texte est conservé.")
        case .generationFailed:
            return String(localized: "La proposition n'a pas pu être préparée. Réessayez ou continuez à écrire ; votre texte est conservé.")
        case .emptyResult:
            return String(localized: "Aucune proposition n'a été produite. Votre texte reste inchangé.")
        }
    }
}
