//
//  APIConfiguration.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

import Foundation

enum APIConfiguration {
    private static let environmentKey = "SENTINELLE_API_BASE_URL"
    private static let localDevelopmentURL = URL(string: "http://127.0.0.1:8080")!

    static var baseURL: URL {
        guard
            let value = ProcessInfo.processInfo.environment[environmentKey],
            let url = URL(string: value)
        else {
            return localDevelopmentURL
        }

        return url
    }
}
