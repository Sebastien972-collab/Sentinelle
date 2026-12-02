//
//  AuthenticationFlowView.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

import SwiftUI

struct AuthenticationFlowView: View {
    var isLoading = false
    var errorMessage: String?
    var passwordResetConfirmation: String?
    var onSignIn: (String, String) -> Void = { _, _ in }
    var onRequestPasswordReset: (String) -> Void = { _ in }
    var onClearFeedback: () -> Void = {}

    @State private var showsPasswordReset = false

    var body: some View {
        NavigationStack {
            SignInView(
                isLoading: isLoading,
                errorMessage: errorMessage,
                onSignIn: onSignIn,
                onForgotPassword: {
                    onClearFeedback()
                    showsPasswordReset = true
                }
            )
            .navigationDestination(isPresented: $showsPasswordReset) {
                ForgotPasswordView(
                    isLoading: isLoading,
                    errorMessage: errorMessage,
                    confirmationMessage: passwordResetConfirmation,
                    onRequestPasswordReset: onRequestPasswordReset,
                    onBack: {
                        onClearFeedback()
                        showsPasswordReset = false
                    }
                )
            }
        }
        .tint(.white)
    }
}

#Preview("Parcours d’authentification") {
    AuthenticationFlowView()
}
