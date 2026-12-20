//
//  AuthTokens.swift
//  Authorization
//
//  Created by Kirill Pukhov on 11.12.2026.
//

struct AuthTokens: Equatable, Codable, Sendable {
    var accessToken: String
    var refreshToken: String
    var expiresAt: String

    init(accessToken: String, refreshToken: String, expiresAt: String) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiresAt = expiresAt
    }
}
