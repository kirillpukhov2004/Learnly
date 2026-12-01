//
//  HTTPClient.swift
//  Core
//
//  Created by Kirill Pukhov on 30.11.2026.
//

import Foundation

public protocol HTTPClient: Sendable {
    func perform(_ request: URLRequest) async throws -> (Data, HTTPURLResponse)
}

public final class URLSessionHTTPClient: HTTPClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    public func perform(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        return (data, httpResponse)
    }
}

public final class AuthenticatedHTTPClient: HTTPClient {
    private let decoratee: any HTTPClient
    private let authTokenStorage: any AuthTokenStorage

    public init(dicoratee: any HTTPClient, authTokenStorage: any AuthTokenStorage) {
        self.decoratee = dicoratee
        self.authTokenStorage = authTokenStorage
    }

    public func perform(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        var authenticatedRequest = request
        if let authTokens = try await authTokenStorage.load() {
            authenticatedRequest.setValue("Bearer \(authTokens.accessToken)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await decoratee.perform(authenticatedRequest)

        if response.statusCode == 401 {
            return try await decoratee.perform(authenticatedRequest)
        }

        return (data, response)
    }
}
