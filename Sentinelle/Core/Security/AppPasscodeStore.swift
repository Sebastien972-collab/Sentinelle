//
//  AppPasscodeStore.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 20/03/2026.
//

import Foundation
import Security

struct AppPasscodeStore {
    private let service: String
    private let account = "local-app-passcode"

    init(service: String = Bundle.main.bundleIdentifier ?? "com.sebastiendaguin.Sentinelle") {
        self.service = "\(service).passcode"
    }

    var hasPasscode: Bool {
        (try? loadPasscode()) != nil
    }

    func savePasscode(_ passcode: String) throws {
        let data = Data(passcode.utf8)

        try deletePasscode()

        var query = baseQuery
        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly

        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw PasscodeStoreError.unhandledStatus(status)
        }
    }

    func loadPasscode() throws -> String? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        switch status {
        case errSecSuccess:
            guard let data = item as? Data,
                  let passcode = String(data: data, encoding: .utf8) else {
                throw PasscodeStoreError.invalidEncoding
            }
            return passcode
        case errSecItemNotFound:
            return nil
        default:
            throw PasscodeStoreError.unhandledStatus(status)
        }
    }

    func validate(passcode: String) -> Bool {
        (try? loadPasscode()) == passcode
    }

    func deletePasscode() throws {
        let status = SecItemDelete(baseQuery as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw PasscodeStoreError.unhandledStatus(status)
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

enum PasscodeStoreError: Error {
    case invalidEncoding
    case unhandledStatus(OSStatus)
}
