//
//  APIClient.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

import Foundation

struct APIClient {
    let baseURL: URL
    let session: URLSession

    init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }

    func post<RequestBody: Encodable, ResponseBody: Decodable>(
        _ path: String,
        body: RequestBody,
        responseType: ResponseBody.Type = ResponseBody.self
    ) async throws -> ResponseBody {
        let data = try await send(path, body: body)

        guard !data.isEmpty else {
            throw APIClientError.invalidResponse
        }

        do {
            return try JSONDecoder().decode(responseType, from: data)
        } catch {
            throw APIClientError.decodingFailed
        }
    }

    func post<RequestBody: Encodable>(_ path: String, body: RequestBody) async throws {
        _ = try await send(path, body: body)
    }

    private func send<RequestBody: Encodable>(_ path: String, body: RequestBody) async throws -> Data {
        var request = URLRequest(url: url(for: path))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = try JSONEncoder().encode(body)

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError {
            throw APIClientError.transport(error)
        }

        guard let response = response as? HTTPURLResponse else {
            throw APIClientError.invalidResponse
        }

        guard (200..<300).contains(response.statusCode) else {
            let reason = try? JSONDecoder().decode(VaporErrorResponse.self, from: data).reason
            throw APIClientError.server(statusCode: response.statusCode, reason: reason)
        }

        return data
    }

    private func url(for path: String) -> URL {
        path
            .split(separator: "/")
            .reduce(baseURL) { url, component in
                url.appendingPathComponent(String(component))
            }
    }
}

private struct VaporErrorResponse: Decodable {
    let reason: String?
}

enum APIClientError: LocalizedError {
    case transport(URLError)
    case invalidResponse
    case decodingFailed
    case server(statusCode: Int, reason: String?)

    var errorDescription: String? {
        switch self {
        case .transport(let error):
            if error.code == .notConnectedToInternet {
                return "Aucune connexion Internet. Vérifiez votre réseau puis réessayez."
            }
            if error.code == .cannotConnectToHost {
                return "Impossible de joindre le serveur Sentinelle."
            }
            return "La connexion au serveur a échoué."
        case .invalidResponse, .decodingFailed:
            return "La réponse du serveur est invalide."
        case .server(let statusCode, let reason):
            if let reason, !reason.isEmpty {
                return reason
            }
            return "Le serveur a retourné une erreur (\(statusCode))."
        }
    }
}
