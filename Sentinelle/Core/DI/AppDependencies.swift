import Foundation
import Observation

@MainActor
@Observable
final class AppDependencies {
    let appearanceManager: AppearanceManager
    let authenticationManager: LocalAuthenticationManager
    let notificationManager: NotificationManager
    let journalSongPlayback = JournalSongPlayback()
    let journalViewModel: JournalViewModel
    let timeCapsuleViewModel: TimeCapsuleViewModel
    let wellbeingAssistantService: WellbeingAssistantService

    init() {
        let notificationManager = NotificationManager()

        self.appearanceManager = AppearanceManager()
        self.authenticationManager = LocalAuthenticationManager()
        self.notificationManager = notificationManager
        self.journalViewModel = JournalViewModel()
        self.timeCapsuleViewModel = TimeCapsuleViewModel(notificationsManager: notificationManager)
        self.wellbeingAssistantService = WellbeingAssistantService()
    }
}
