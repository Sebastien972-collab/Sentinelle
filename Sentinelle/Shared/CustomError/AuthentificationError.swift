//
//  AuthentificationError.swift
//  Sentinelle
//
//  Created by Sebby on 09/11/2024.
//

import Foundation


enum AuthentificationError: Error {
    case unknown
    case appCancel
    case invalidBioMetrics
    case biometricLockout
    case wrongDigitalPassword
    case invalidDigitalPasswordFormat
    case unableToSaveDigitalPassword
    case unableToDeleteDigitalPassword
    case missingDigitalPassword
}
extension AuthentificationError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .appCancel:
            return "Face ID est désactivé pour cette application dans les réglages."
        case .unknown:
            return "Une erreur inconnue est survenue."
        case .invalidBioMetrics:
            return "Impossible de détecter la biométrie."
        case .biometricLockout:
            return "Face ID est temporairement verrouillé (trop d'essais ratés)."
        case .wrongDigitalPassword:
            return "Le code numérique saisi est incorrect."
        case .invalidDigitalPasswordFormat:
            return "Le code doit contenir exactement 4 chiffres."
        case .unableToSaveDigitalPassword:
            return "Impossible d'enregistrer le code numérique pour le moment."
        case .unableToDeleteDigitalPassword:
            return "Impossible de supprimer le code numérique pour le moment."
        case .missingDigitalPassword:
            return "Aucun code numérique n'est configuré sur cet appareil."
        }
    }
}
