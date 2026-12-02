//
//  AuthenticationTokenStoring.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

import Foundation

protocol AuthenticationTokenStoring {
    func readToken() throws -> String?
    func saveToken(_ token: String) throws
    func deleteToken() throws
}
