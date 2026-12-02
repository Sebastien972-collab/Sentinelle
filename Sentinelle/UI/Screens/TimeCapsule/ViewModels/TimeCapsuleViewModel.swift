//
//  TimeCapsuleViewModel.swift
//  Sentinelle
//
//  Created by Sebby on 09/01/2025.
//

import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class TimeCapsuleViewModel {
    var notificationsManager: NotificationManager

    init(notificationsManager: NotificationManager) {
        self.notificationsManager = notificationsManager
    }

    func addCapsule(message: String, openDate: Date, modelContext: ModelContext) {
        let newCapsule = TimeCapsule(message: message, openDate: openDate)
        modelContext.insert(newCapsule)
        notificationsManager.scheduleNotification(for: newCapsule)
        do {
            try modelContext.save()
        } catch {
            return
        }
    }

    func deleteCapsule(_ capsule: TimeCapsule, modelContext: ModelContext) {
        modelContext.delete(capsule)
        notificationsManager.cancelNotification(for: capsule)
        do {
            try modelContext.save()
        } catch {
            return
        }
    }
}
