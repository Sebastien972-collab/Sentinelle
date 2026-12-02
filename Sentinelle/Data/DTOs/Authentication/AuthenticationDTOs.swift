//
//  AuthenticationDTOs.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

import Foundation

struct AuthenticationCredentialsDTO: Encodable {
    let email: String
    let password: String
}

struct AuthenticationResponseDTO: Decodable {
    let accessToken: String
}

struct PasswordResetRequestDTO: Encodable {
    let email: String
}
