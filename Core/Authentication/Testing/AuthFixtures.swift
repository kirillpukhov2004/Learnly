//
//  AuthFixtures.swift
//  AuthorizationTesting
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation
import AuthenticationInterface

public enum AuthFixtures {
    public static func authTokens(
        accessToken: String,
        refreshToken: String,
        expiresAt: Date
    ) -> AuthTokens {
        AuthTokens(
            accessToken: accessToken,
            refreshToken: refreshToken,
            expiresAt: expiresAt
        )
    }

    public static let defaultAuthTokens = authTokens(
        accessToken: "a",
        refreshToken: "r",
        expiresAt: ISO8601DateFormatter().date(from: "2026-12-01T13:00:00Z")!
    )

    public static let authenticatedTokens = authTokens(
        accessToken: "access-123",
        refreshToken: "refresh-456",
        expiresAt: ISO8601DateFormatter().date(from: "2026-12-01T13:00:00Z")!
    )

    public static let authResponseData = Data("""
    {
      "accessToken": "access-123",
      "tokenType": "bearer",
      "expiresIn": 3600,
      "expiresAt": "2026-12-01T13:00:00Z",
      "refreshToken": "refresh-456",
      "user": {
        "id": "00000000-0000-4000-8000-000000000001",
        "email": "alice@learnly.test",
        "displayName": "Alice",
        "avatarUrl": null,
        "hasPassword": true,
        "githubLinked": false,
        "createdAt": "2026-12-01T12:00:00Z"
      }
    }
    """.utf8)
}
