import FirebaseAnalytics
import FirebaseCore
import FirebaseCrashlytics
import Foundation
import Observation

@MainActor
@Observable
final class TelemetryPreferences {
    private enum Key {
        static let analytics = "privacy.shareUsage"
        static let diagnostics = "privacy.shareCrashes"
        static let eligibleSession = "privacy.crashReportingForEntireSession"
    }

    private let defaults: UserDefaults
    private(set) var sharesUsage: Bool
    private(set) var sharesCrashes: Bool

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        sharesUsage = defaults.bool(forKey: Key.analytics)
        sharesCrashes = defaults.bool(forKey: Key.diagnostics)
    }

    func start() {
        let maySendPreviousReport = sharesCrashes && defaults.bool(forKey: Key.eligibleSession)
        defaults.set(sharesCrashes, forKey: Key.eligibleSession)
        guard sharesUsage || sharesCrashes else { return }
        configureFirebase(sendPendingReports: maySendPreviousReport)
    }

    func setSharesUsage(_ enabled: Bool) {
        guard enabled != sharesUsage else { return }
        sharesUsage = enabled
        defaults.set(enabled, forKey: Key.analytics)
        if FirebaseApp.app() == nil {
            if enabled { configureFirebase(sendPendingReports: false) }
        } else {
            applyAnalyticsConsent()
        }
    }

    func setSharesCrashes(_ enabled: Bool) {
        sharesCrashes = enabled
        defaults.set(enabled, forKey: Key.diagnostics)
        // A report may cover the whole process lifetime. Only share sessions
        // that started with permission and kept it until the crash.
        if !enabled {
            defaults.set(false, forKey: Key.eligibleSession)
            if FirebaseApp.app() != nil {
                Crashlytics.crashlytics().deleteUnsentReports()
            }
        }
    }

    private func configureFirebase(sendPendingReports: Bool) {
        FirebaseApp.configure()
        applyAnalyticsConsent()
        let crashlytics = Crashlytics.crashlytics()
        if sendPendingReports {
            crashlytics.sendUnsentReports()
        } else {
            crashlytics.deleteUnsentReports()
        }
    }

    private func applyAnalyticsConsent() {
        if !sharesUsage {
            Analytics.setAnalyticsCollectionEnabled(false)
        }
        Analytics.setConsent([
            .analyticsStorage: sharesUsage ? .granted : .denied,
            .adStorage: .denied,
            .adUserData: .denied,
            .adPersonalization: .denied
        ])
        if sharesUsage {
            Analytics.setAnalyticsCollectionEnabled(true)
        }
    }
}
