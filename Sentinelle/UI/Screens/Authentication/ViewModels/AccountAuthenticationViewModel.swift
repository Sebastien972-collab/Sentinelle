//
//  AccountAuthenticationViewModel.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class AccountAuthenticationViewModel {
    enum State {
        case signedIn
        case signedOut
    }

    private let repository: any AuthenticationRepository
    private let tokenStore: any AuthenticationTokenStoring

    private(set) var state: State
    private(set) var accessToken: String?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var passwordResetConfirmation: String?

    init(
        repository: any AuthenticationRepository,
        tokenStore: any AuthenticationTokenStoring
    ) {
        self.repository = repository
        self.tokenStore = tokenStore

        do {
            let token = try tokenStore.readToken()
            if let token, Self.isTokenValid(token) {
                self.accessToken = token
                self.state = .signedIn
            } else {
                try? tokenStore.deleteToken()
                self.accessToken = nil
                self.state = .signedOut
            }
        } catch {
            self.accessToken = nil
            self.state = .signedOut
        }
    }

    func signIn(email: String, password: String) async {
        await authenticate {
            try await repository.signIn(email: email, password: password)
        }
    }

    func requestPasswordReset(email: String) async {
        guard !isLoading else { return }

        clearFeedback()
        isLoading = true
        defer { isLoading = false }

        do {
            try await repository.requestPasswordReset(email: email)
            passwordResetConfirmation = "Si un compte correspond à cette adresse, les instructions ont été envoyées."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signOut() {
        do {
            try tokenStore.deleteToken()
            accessToken = nil
            state = .signedOut
            clearFeedback()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearFeedback() {
        errorMessage = nil
        passwordResetConfirmation = nil
    }

    private func authenticate(operation: () async throws -> String) async {
        guard !isLoading else { return }

        clearFeedback()
        isLoading = true
        defer { isLoading = false }

        do {
            let token = try await operation()
            try tokenStore.saveToken(token)
            accessToken = token
            state = .signedIn
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private static func isTokenValid(_ token: String) -> Bool {
        let components = token.split(separator: ".")
        guard components.count == 3 else { return false }

        var payload = String(components[1])
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")

        let remainder = payload.count % 4
        if remainder > 0 {
            payload += String(repeating: "=", count: 4 - remainder)
        }

        guard
            let data = Data(base64Encoded: payload),
            let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let expiration = object["exp"] as? TimeInterval
        else {
            return false
        }

        return Date(timeIntervalSince1970: expiration) > .now
    }
}
