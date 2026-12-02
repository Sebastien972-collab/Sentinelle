//
//  HealthKitMoodService.swift
//  Sentinelle
//

import Foundation
import HealthKit

/// Enregistre l'humeur quotidienne du journal dans Apple Santé (State of Mind).
/// L'écriture est optionnelle : en cas de refus ou d'erreur, la sauvegarde du journal n'est jamais interrompue.
final class HealthKitMoodService {
    private let healthStore = HKHealthStore()

    func saveDailyMood(_ moodType: MoodType, for date: Date) async {
        guard HKHealthStore.isHealthDataAvailable() else { return }

        let stateOfMindType = HKSampleType.stateOfMindType()
        do {
            if healthStore.authorizationStatus(for: stateOfMindType) == .notDetermined {
                try await healthStore.requestAuthorization(toShare: [stateOfMindType], read: [])
            }
            guard healthStore.authorizationStatus(for: stateOfMindType) == .sharingAuthorized else { return }

            let sample = HKStateOfMind(
                date: date,
                kind: .dailyMood,
                valence: moodType.stateOfMindValence,
                labels: [moodType.stateOfMindLabel],
                associations: []
            )
            try await healthStore.save(sample)
        } catch {
            // Refus d'autorisation ou erreur HealthKit : on ignore silencieusement.
        }
    }
}

extension MoodType {
    /// Valence State of Mind, comprise entre -1 (très désagréable) et 1 (très agréable).
    var stateOfMindValence: Double {
        switch self {
        case .jubilant:  return 0.9
        case .happy:     return 0.6
        case .motivated: return 0.5
        case .calm:      return 0.4
        case .neutral:   return 0.0
        case .confused:  return -0.1
        case .tired:     return -0.3
        case .stressed:  return -0.4
        case .sad:       return -0.5
        case .angry:     return -0.6
        case .depressed: return -0.9
        }
    }

    var stateOfMindLabel: HKStateOfMind.Label {
        switch self {
        case .jubilant:  return .joyful
        case .happy:     return .happy
        case .motivated: return .passionate
        case .calm:      return .calm
        case .neutral:   return .indifferent
        case .confused:  return .overwhelmed
        case .tired:     return .drained
        case .stressed:  return .stressed
        case .sad:       return .sad
        case .angry:     return .angry
        case .depressed: return .hopeless
        }
    }
}
