//
//  NotificationManager.swift
//  Sentinelle
//
//  Created by Sebby on 21/11/2024.
//

import Foundation
import UIKit
import UserNotifications
import Observation

@MainActor
@Observable
final class NotificationManager {
    static let notificationKey = "isNotificationEnabled"
    static let dailyNotificationKey = "dailyNotificationEnabled"
    static let timeCapsuleNotificationKey = "timeCapsuleNotificationEnabled"
    static let impactFeedbackKey = "impactFeedbackEnabled"
    var errorLocalizedDescription: String  = ""
    var showError: Bool = false

    func notifcationContent(title: String, body: String) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        return content
    }

    func requestAuthorization() async {
        do {
            let success = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
            UserDefaults.standard.set(success, forKey: NotificationManager.notificationKey)
        } catch {
            UserDefaults.standard.set(false, forKey: NotificationManager.notificationKey)
            errorLocalizedDescription = error.localizedDescription
            showError = true
        }
    }

    func sendTestNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Rendez-vous quotidien"
        content.body = "Il est 20h, prenez un moment pour ouvrir votre coeur ou réfléchir à votre journée."
        content.sound = .default

        // Déclencheur immédiat
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false)

        // Création de la requête
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)

        // Ajouter la notification au centre de notification
        UNUserNotificationCenter.current().add(request) { [weak self] error in
            if let error = error {
                Task { @MainActor in
                    self?.errorLocalizedDescription = error.localizedDescription
                    self?.showError = true
                }
            }
        }
    }

    func scheduleNotification(identifier: String = UUID().uuidString, title: String, body: String, date: Date) {
        guard UserDefaults.standard.bool(forKey: NotificationManager.timeCapsuleNotificationKey) else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)

        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { [weak self] error in
            if let error = error {
                Task { @MainActor in
                    self?.errorLocalizedDescription = error.localizedDescription
                    self?.showError = true
                }
            }
        }
    }

    func scheduleDailyNotification() {
        guard UserDefaults.standard.bool(forKey: NotificationManager.dailyNotificationKey) else { return }
        let content = UNMutableNotificationContent()
        content.title = "Prends un moment pour toi 🌙"
        content.body = "Écris tes pensées du jour. Ton futur toi te remerciera. ✨"
        
        content.sound = .default

        // Définir l'heure pour 20h
        var dateComponents = DateComponents()
        dateComponents.hour = 20
        dateComponents.minute = 0

        // Déclencheur basé sur le calendrier
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)

        // Créer la requête
        let request = UNNotificationRequest(identifier: "dailyNotification", content: content, trigger: trigger)

        // Ajouter la notification au centre de notification
        UNUserNotificationCenter.current().add(request) { [weak self] error in
            if let error = error {
                Task { @MainActor in
                    self?.errorLocalizedDescription = error.localizedDescription
                    self?.showError = true
                }
            }
        }
    }

    func cancelDailyNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["dailyNotification"])
    }
    
    static func triggerImpactFeedback() {
        guard UserDefaults.standard.bool(forKey: NotificationManager.impactFeedbackKey) else { return }
        let impactFeedbackGenerator = UIImpactFeedbackGenerator(style: .medium)
        impactFeedbackGenerator.prepare()
        impactFeedbackGenerator.impactOccurred()
        
    }
    // MARK: - Programmer une notification
    func scheduleNotification(for capsule: TimeCapsule) {
        scheduleNotification(
            identifier: capsule.id.uuidString,
            title: "Capsule temporelle prête à être ouverte !",
            body: "Votre capsule créée le \(capsule.creationDate.formatted()) est maintenant disponible.",
            date: capsule.openDate
        )
    }

    // MARK: - Annuler une notification
    func cancelNotification(for capsule: TimeCapsule) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [capsule.id.uuidString])
    }
}
