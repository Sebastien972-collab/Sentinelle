//
//  LocalAuthenticationManager.swift
//  Sentinelle
//
//  Created by Sebby on 08/11/2024.
//

import Foundation
import LocalAuthentication
import Observation

@MainActor
@Observable
final class LocalAuthenticationManager {
    static let biometricsKey = "isAuthEnabled"
    static let digitalPasswordKey = "digitalPasswordEnabled"

    enum AuthenticationState: String, Hashable, CaseIterable, Sendable {
        case loggedOut, loggedIn
    }

    private let passcodeStore: AppPasscodeStore
    private let localizedReason = "Accéder à mon journal personnel."

    let passcodeLength = 4
    var authenticationState: AuthenticationState = .loggedOut
    var error: AuthentificationError?
    var showError: Bool = false
    var isAuthenticating: Bool = false
    var isShowingPasscodePad: Bool = false
    var enteredPasscode: String = ""
    var isAuthEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isAuthEnabled, forKey: Self.biometricsKey)
        }
    }
    var isPasscodeEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isPasscodeEnabled, forKey: Self.digitalPasswordKey)
            if !isPasscodeEnabled {
                resetEnteredPasscode()
                isShowingPasscodePad = false
                if !isAuthEnabled {
                    authenticationState = .loggedIn
                }
            }
        }
    }

    init(passcodeStore: AppPasscodeStore = AppPasscodeStore()) {
        self.passcodeStore = passcodeStore
        self.isAuthEnabled = UserDefaults.standard.bool(forKey: Self.biometricsKey)
        self.isPasscodeEnabled = UserDefaults.standard.bool(forKey: Self.digitalPasswordKey)

        if self.isPasscodeEnabled && !passcodeStore.hasPasscode {
            self.isPasscodeEnabled = false
            UserDefaults.standard.set(false, forKey: Self.digitalPasswordKey)
        }

        if !(self.isAuthEnabled || self.isPasscodeEnabled) {
            self.authenticationState = .loggedIn
        }
    }

    var isProtected: Bool {
        isAuthEnabled || isPasscodeEnabled
    }

    var shouldShowPasscodeEntry: Bool {
        isShowingPasscodePad || (isPasscodeEnabled && !isAuthEnabled)
    }

    func setBiometricsEnabled(_ isEnabled: Bool) {
        isAuthEnabled = isEnabled

        if isEnabled {
            authenticate()
        } else if !isPasscodeEnabled {
            unlockApp()
        }
    }

    @discardableResult
    func savePasscode(_ passcode: String) -> Bool {
        guard isValid(passcode: passcode) else {
            error = .invalidDigitalPasswordFormat
            showError = true
            return false
        }

        do {
            try passcodeStore.savePasscode(passcode)
            isPasscodeEnabled = true
            clearError()
            return true
        } catch {
            self.error = .unableToSaveDigitalPassword
            self.showError = true
            return false
        }
    }

    @discardableResult
    func disablePasscode() -> Bool {
        do {
            try passcodeStore.deletePasscode()
            isPasscodeEnabled = false
            clearError()
            return true
        } catch {
            self.error = .unableToDeleteDigitalPassword
            self.showError = true
            return false
        }
    }

    func authenticate() {
        clearError()

        guard isProtected else {
            unlockApp()
            return
        }

        guard isAuthEnabled else {
            prepareForPasscodeEntry()
            return
        }

        let context = LAContext()

        guard isAuthConfigured(context: context) else {
            if isPasscodeEnabled {
                prepareForPasscodeEntry()
            } else {
                authenticationState = .loggedOut
                error = .invalidBioMetrics
                showError = true
            }
            return
        }

        isAuthenticating = true
        Task {
            do {
                try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: localizedReason)
                unlockApp()
            } catch let error {
                handleAuthenticationFailure(error)
            }
            isAuthenticating = false
        }
    }

    func isAuthConfigured(context: LAContext = LAContext()) -> Bool {
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return false
        }
        return true
    }

    func appendPasscodeDigit(_ digit: Int) {
        guard shouldShowPasscodeEntry, enteredPasscode.count < passcodeLength else {
            return
        }

        enteredPasscode.append(String(digit))

        if enteredPasscode.count == passcodeLength {
            validateEnteredPasscode()
        }
    }

    func removeLastPasscodeDigit() {
        guard !enteredPasscode.isEmpty else {
            return
        }
        enteredPasscode.removeLast()
    }

    func resetEnteredPasscode() {
        enteredPasscode = ""
    }

    private func validateEnteredPasscode() {
        guard isPasscodeEnabled else {
            error = .missingDigitalPassword
            showError = true
            resetEnteredPasscode()
            return
        }

        guard passcodeStore.hasPasscode else {
            isPasscodeEnabled = false
            error = .missingDigitalPassword
            showError = true
            resetEnteredPasscode()
            return
        }

        if passcodeStore.validate(passcode: enteredPasscode) {
            unlockApp()
        } else {
            error = .wrongDigitalPassword
            showError = true
            resetEnteredPasscode()
        }
    }

    private func handleAuthenticationFailure(_ error: Error) {
        authenticationState = .loggedOut

        if isPasscodeEnabled {
            prepareForPasscodeEntry()
        }

        guard let error = error as? LAError else {
            self.error = .unknown
            self.showError = !isPasscodeEnabled
            return
        }

        switch error.code {
        case .appCancel:
            self.error = .appCancel
        case .biometryLockout:
            self.error = .biometricLockout
        case .biometryNotAvailable, .biometryNotEnrolled:
            self.error = .invalidBioMetrics
        case .userCancel, .systemCancel, .userFallback, .authenticationFailed:
            self.error = nil
        default:
            self.error = .unknown
        }

        self.showError = self.error != nil && !isPasscodeEnabled
    }

    private func prepareForPasscodeEntry() {
        authenticationState = .loggedOut
        isShowingPasscodePad = isPasscodeEnabled
        resetEnteredPasscode()
    }

    private func unlockApp() {
        authenticationState = .loggedIn
        isShowingPasscodePad = false
        resetEnteredPasscode()
        clearError()
    }

    private func clearError() {
        error = nil
        showError = false
    }

    private func isValid(passcode: String) -> Bool {
        passcode.count == passcodeLength && passcode.allSatisfy(\.isNumber)
    }
}
