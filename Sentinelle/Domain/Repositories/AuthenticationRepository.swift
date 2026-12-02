//
//  AuthenticationRepository.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

import Foundation

protocol AuthenticationRepository {
    func signIn(email: String, password: String) async throws -> String
    func requestPasswordReset(email: String) async throws
}
