//
//  RemoteAuthenticationRepository.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

import Foundation

struct RemoteAuthenticationRepository: AuthenticationRepository {
    let apiClient: APIClient

    func signIn(email: String, password: String) async throws -> String {
        let response: AuthenticationResponseDTO = try await apiClient.post(
            "auth/login",
            body: AuthenticationCredentialsDTO(email: email, password: password)
        )
        return response.accessToken
    }

    func requestPasswordReset(email: String) async throws {
        try await apiClient.post(
            "auth/password-reset",
            body: PasswordResetRequestDTO(email: email)
        )
    }
}
