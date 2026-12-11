//
//  AuthTokens.swift
//  Authorization
//
//  Created by Kirill Pukhov on 11.12.2026.
//

public struct AuthTokens: Equatable, Codable, Sendable {
    public var accessToken: String
    public var refreshToken: String
    public var expiresAt: String

    public init(accessToken: String, refreshToken: String, expiresAt: String) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiresAt = expiresAt
    }
}
