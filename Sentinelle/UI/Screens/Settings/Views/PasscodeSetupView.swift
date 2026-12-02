//
//  PasscodeSetupView.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 20/03/2026.
//

import SwiftUI

struct PasscodeSetupView: View {
    enum Mode: Identifiable {
        case create
        case update

        var id: String {
            switch self {
            case .create:
                return "create"
            case .update:
                return "update"
            }
        }

        var title: String {
            switch self {
            case .create:
                return "Créer un code"
            case .update:
                return "Modifier le code"
            }
        }

        var description: String {
            switch self {
            case .create:
                return "Choisissez un code à 4 chiffres pour protéger l'accès à l'application."
            case .update:
                return "Définissez un nouveau code à 4 chiffres pour l'application."
            }
        }
    }

    private enum Step {
        case create
        case confirm

        var title: String {
            switch self {
            case .create:
                return "Saisissez votre code"
            case .confirm:
                return "Confirmez votre code"
            }
        }
    }

    @Environment(\.dismiss) private var dismiss

    let authentication: LocalAuthenticationManager
    let mode: Mode

    @State private var step: Step = .create
    @State private var firstPasscode: String = ""
    @State private var confirmationPasscode: String = ""
    @State private var inlineError: String?

    private var currentDigits: Int {
        switch step {
        case .create:
            return firstPasscode.count
        case .confirm:
            return confirmationPasscode.count
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SunsetGradientView()
                    .ignoresSafeArea()

                VStack(spacing: 28) {
                    VStack(spacing: 10) {
                        Text(mode.title)
                            .font(.system(.title2, design: .serif, weight: .bold))
                            .foregroundStyle(.white)

                        Text(mode.description)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.72))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }

                    VStack(spacing: 8) {
                        Text(step.title)
                            .font(.headline)
                            .foregroundStyle(.white)

                        Text("Le code sera demandé pour déverrouiller Sentinelle.")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.62))
                    }

                    PasscodePadView(
                        passcodeLength: authentication.passcodeLength,
                        enteredDigits: currentDigits,
                        onDigit: appendDigit(_:),
                        onDelete: removeDigit
                    )

                    if let inlineError {
                        Text(inlineError)
                            .font(.caption)
                            .foregroundStyle(.red.opacity(0.95))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }

                    Spacer()
                }
                .padding(.top, 36)
                .padding(.horizontal, 24)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Annuler") {
                        dismiss()
                    }
                    .foregroundStyle(.white)
                }
            }
        }
    }

    private func appendDigit(_ digit: Int) {
        inlineError = nil

        switch step {
        case .create:
            guard firstPasscode.count < authentication.passcodeLength else {
                return
            }

            firstPasscode.append(String(digit))

            if firstPasscode.count == authentication.passcodeLength {
                step = .confirm
            }
        case .confirm:
            guard confirmationPasscode.count < authentication.passcodeLength else {
                return
            }

            confirmationPasscode.append(String(digit))

            if confirmationPasscode.count == authentication.passcodeLength {
                finalizePasscode()
            }
        }
    }

    private func removeDigit() {
        switch step {
        case .create:
            guard !firstPasscode.isEmpty else {
                return
            }
            firstPasscode.removeLast()
        case .confirm:
            guard !confirmationPasscode.isEmpty else {
                confirmationPasscode = ""
                step = .create
                if !firstPasscode.isEmpty {
                    firstPasscode.removeLast()
                }
                return
            }
            confirmationPasscode.removeLast()
        }
    }

    private func finalizePasscode() {
        guard firstPasscode == confirmationPasscode else {
            inlineError = "Les deux codes ne correspondent pas. Recommencez."
            firstPasscode = ""
            confirmationPasscode = ""
            step = .create
            return
        }

        if authentication.savePasscode(confirmationPasscode) {
            dismiss()
        } else {
            inlineError = authentication.error?.localizedDescription
            firstPasscode = ""
            confirmationPasscode = ""
            step = .create
        }
    }
}
