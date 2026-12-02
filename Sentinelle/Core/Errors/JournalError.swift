//
//  JournalError.swift
//  Sentinelle
//
//  Created by Sebby on 21/11/2024.
//

import Foundation

enum JournalError: Error {
    case unknown, fieldIsEmpty
}
extension JournalError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .fieldIsEmpty:
            return "Le contenu du journal ne peut pas être vide."
        case .unknown:
            return "Une erreur inconnue est survenue."
        }
    }
}
