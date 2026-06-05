import Foundation
import Observation

@MainActor
@Observable
final class AppDependencies {
    let appearanceManager: AppearanceManager
    let authenticationManager: LocalAuthenticationManager
    let notificationManager: NotificationManager
    let journalManager: JournalManager
    let timeCapsuleManager: TimeCapsuleManager
    let wellbeingAssistantService: WellbeingAssistantService

    init() {
        let notificationManager = NotificationManager()
        self.appearanceManager = AppearanceManager()
        self.authenticationManager = LocalAuthenticationManager()
        self.notificationManager = notificationManager
        self.journalManager = JournalManager()
        self.timeCapsuleManager = TimeCapsuleManager(notificationsManager: notificationManager)
        self.wellbeingAssistantService = WellbeingAssistantService()
    }
}
