//
//  ForgotPasswordView.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

import SwiftUI

struct ForgotPasswordView: View {
    let isLoading: Bool
    let errorMessage: String?
    let confirmationMessage: String?
    let onRequestPasswordReset: (String) -> Void
    let onBack: () -> Void

    @State private var email = ""

    init(
        isLoading: Bool = false,
        errorMessage: String? = nil,
        confirmationMessage: String? = nil,
        onRequestPasswordReset: @escaping (String) -> Void = { _ in },
        onBack: @escaping () -> Void = {}
    ) {
        self.isLoading = isLoading
        self.errorMessage = errorMessage
        self.confirmationMessage = confirmationMessage
        self.onRequestPasswordReset = onRequestPasswordReset
        self.onBack = onBack
    }

    var body: some View {
        AuthenticationScreenLayout {
            VStack(spacing: 24) {
                HStack {
                    AuthenticationBackButton(action: onBack)
                    Spacer()
                }

                AuthenticationHeader(
                    icon: "key.fill",
                    title: "Retrouver votre accès",
                    subtitle: "Indiquez votre adresse e-mail pour recevoir les instructions de réinitialisation."
                )

                AuthenticationCard {
                    VStack(spacing: 18) {
                        AuthenticationFormField(
                            title: "Adresse e-mail",
                            icon: "envelope.fill",
                            text: $email,
                            textContentType: .emailAddress,
                            keyboardType: .emailAddress,
                            submitLabel: .send,
                            supportingText: emailMessage,
                            hasError: hasInvalidEmail
                        )
                        .onSubmit(submit)

                        if let errorMessage {
                            AuthenticationMessageBanner(message: errorMessage, style: .error)
                        }

                        if let confirmationMessage {
                            AuthenticationMessageBanner(message: confirmationMessage, style: .success)
                        }

                        AuthenticationPrimaryButton(
                            title: "Envoyer les instructions",
                            icon: "paperplane.fill",
                            isLoading: isLoading,
                            isEnabled: canSubmit,
                            action: submit
                        )

                        Text("Si un compte correspond à cette adresse, vous recevrez un e-mail. Pensez à vérifier vos courriers indésirables.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var normalizedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private var canSubmit: Bool {
        normalizedEmail.contains("@") && normalizedEmail.contains(".")
    }

    private var hasInvalidEmail: Bool {
        !email.isEmpty && !canSubmit
    }

    private var emailMessage: String? {
        hasInvalidEmail ? "Saisissez une adresse e-mail valide." : nil
    }

    private func submit() {
        guard canSubmit, !isLoading else { return }
        onRequestPasswordReset(normalizedEmail)
    }
}

#Preview("Mot de passe oublié") {
    ForgotPasswordView()
}

#Preview("Réinitialisation envoyée") {
    ForgotPasswordView(
        confirmationMessage: "Les instructions viennent de vous être envoyées."
    )
    .preferredColorScheme(.dark)
}
