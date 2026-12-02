//
//  JournalError.swift
//  Sentinelle
//
//  Created by Sebby on 21/11/2024.
//

import Foundation

enum JournalError: Error {
    case unknown, fieldIsEmpty, unfinishedAttachments
}
extension JournalError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .fieldIsEmpty:
            return String(localized: "Le contenu du journal ne peut pas être vide.")
        case .unfinishedAttachments:
            return String(localized: "Terminez l’importation ou retirez les photos en attente avant d’enregistrer.")
        case .unknown:
            return String(localized: "Une erreur inconnue est survenue.")
        }
    }
}
