//
//  APIClient.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

public enum APIClientError: Error, Equatable {
    case server(statusCode: Int, reason: String)
}

enum APIConfiguration {
    static let baseURL = URL(string: "https://learnly-backend-ydxa.onrender.com/")!
}

public final class APIClient: Sendable {
    private let baseURL: URL
    private let publicClient: any HTTPClient
    private let authenticatedClient: any HTTPClient

    private let decoder: JSONDecoder = {
        var decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    init(
        baseURL: URL = APIConfiguration.baseURL,
        publicClient: any HTTPClient,
        authenticatedClient: any HTTPClient
    ) {
        self.baseURL = baseURL
        self.publicClient = publicClient
        self.authenticatedClient = authenticatedClient
    }

    func send<Response: Decodable & Sendable>(_ endpoint: any Endpoint) async throws -> Response {
        let data = try await execute(endpoint)
        return try decoder.decode(Response.self, from: data)
    }

    func send(_ endpoint: any Endpoint) async throws {
        _ = try await execute(endpoint)
    }

    private func execute(_ endpoint: any Endpoint) async throws -> Data {
        let request = try endpoint.asURLRequest(baseURL: baseURL)
        let client = endpoint.requiresAuth ? authenticatedClient : publicClient
        let (data, response) = try await client.perform(request)

        guard (200..<300).contains(response.statusCode) else {
            let apiError = try decoder.decode(APIErrorDTO.self, from: data)
            throw APIClientError.server(statusCode: response.statusCode, reason: apiError.reason)
        }
        return data
    }
}
