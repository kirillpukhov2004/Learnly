//
//  AuthTokens.swift
//  Authorization
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation

struct AuthTokens: Equatable, Codable, Sendable {
    var accessToken: String
    var refreshToken: String
    var expiresAt: Date
}
