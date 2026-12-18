//
//  AuthTokens.swift
//  Authorization
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation

public struct AuthTokens: Equatable, Codable, Sendable {
    public var accessToken: String
    public var refreshToken: String
    public var expiresAt: Date

    public init(accessToken: String, refreshToken: String, expiresAt: Date) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiresAt = expiresAt
    }
}
