//
//  GraphQLAuthTokenProvider.swift
//  GraphQLInterface
//

public protocol GraphQLAuthTokenProvider: Sendable {
    func validAccessToken() async throws -> String
    func refreshAccessToken(afterUnauthorizedToken staleToken: String) async throws -> String
}
