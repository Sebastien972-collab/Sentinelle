//
//  AuthenticationTokenStore.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

import Foundation
import Security

struct AuthenticationTokenStore: AuthenticationTokenStoring {
    private let service: String
    private let account = "sentinelle-access-token"

    init(service: String = Bundle.main.bundleIdentifier ?? "Sentinelle") {
        self.service = service
    }

    func readToken() throws -> String? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        if status == errSecItemNotFound {
            return nil
        }

        guard status == errSecSuccess else {
            throw AuthenticationTokenStoreError.unhandled(status)
        }

        guard
            let data = result as? Data,
            let token = String(data: data, encoding: .utf8)
        else {
            throw AuthenticationTokenStoreError.invalidToken
        }

        return token
    }

    func saveToken(_ token: String) throws {
        guard let data = token.data(using: .utf8) else {
            throw AuthenticationTokenStoreError.invalidToken
        }

        let updateStatus = SecItemUpdate(
            baseQuery as CFDictionary,
            [kSecValueData as String: data] as CFDictionary
        )

        if updateStatus == errSecSuccess {
            return
        }

        guard updateStatus == errSecItemNotFound else {
            throw AuthenticationTokenStoreError.unhandled(updateStatus)
        }

        var query = baseQuery
        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly

        let addStatus = SecItemAdd(query as CFDictionary, nil)
        guard addStatus == errSecSuccess else {
            throw AuthenticationTokenStoreError.unhandled(addStatus)
        }
    }

    func deleteToken() throws {
        let status = SecItemDelete(baseQuery as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw AuthenticationTokenStoreError.unhandled(status)
        }
    }

    private var baseQuery: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }
}

enum AuthenticationTokenStoreError: LocalizedError {
    case invalidToken
    case unhandled(OSStatus)

    var errorDescription: String? {
        switch self {
        case .invalidToken:
            return "Le jeton d’authentification est invalide."
        case .unhandled:
            return "Impossible d’accéder au stockage sécurisé."
        }
    }
}
