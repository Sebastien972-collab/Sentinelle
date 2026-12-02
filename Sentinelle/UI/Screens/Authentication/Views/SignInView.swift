//
//  SignInView.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

import SwiftUI

struct SignInView: View {
    let isLoading: Bool
    let errorMessage: String?
    let onSignIn: (String, String) -> Void
    let onForgotPassword: () -> Void

    @State private var email = ""
    @State private var password = ""

    init(
        isLoading: Bool = false,
        errorMessage: String? = nil,
        onSignIn: @escaping (String, String) -> Void = { _, _ in },
        onForgotPassword: @escaping () -> Void = {}
    ) {
        self.isLoading = isLoading
        self.errorMessage = errorMessage
        self.onSignIn = onSignIn
        self.onForgotPassword = onForgotPassword
    }

    var body: some View {
        AuthenticationScreenLayout {
            VStack(spacing: 28) {
                AuthenticationHeader(
                    icon: "heart.text.square.fill",
                    title: "Bon retour",
                    subtitle: "Retrouvez votre espace personnel et poursuivez votre cheminement."
                )

                AuthenticationCard {
                    VStack(spacing: 18) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Se connecter")
                                .font(.system(.title2, design: .serif, weight: .bold))
                            Text("Saisissez les informations associées à votre compte.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        AuthenticationFormField(
                            title: "Adresse e-mail",
                            icon: "envelope.fill",
                            text: $email,
                            textContentType: .emailAddress,
                            keyboardType: .emailAddress
                        )

                        VStack(alignment: .trailing, spacing: 10) {
                            AuthenticationFormField(
                                title: "Mot de passe",
                                icon: "lock.fill",
                                text: $password,
                                isSecure: true,
                                textContentType: .password,
                                submitLabel: .go
                            )
                            .onSubmit(submit)

                            Button("Mot de passe oublié ?", action: onForgotPassword)
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.purple)
                                .buttonStyle(.plain)
                        }

                        if let errorMessage {
                            AuthenticationMessageBanner(message: errorMessage, style: .error)
                        }

                        AuthenticationPrimaryButton(
                            title: "Se connecter",
                            icon: "arrow.right",
                            isLoading: isLoading,
                            isEnabled: canSubmit,
                            action: submit
                        )
                    }
                }

                Label("Votre journal reste privé et protégé", systemImage: "checkmark.shield.fill")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.72))
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var normalizedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private var canSubmit: Bool {
        normalizedEmail.contains("@") && normalizedEmail.contains(".") && !password.isEmpty
    }

    private func submit() {
        guard canSubmit, !isLoading else { return }
        onSignIn(normalizedEmail, password)
    }
}

#Preview("Connexion") {
    SignInView()
}

#Preview("Connexion sombre") {
    SignInView(errorMessage: "Adresse e-mail ou mot de passe incorrect.")
        .preferredColorScheme(.dark)
}
