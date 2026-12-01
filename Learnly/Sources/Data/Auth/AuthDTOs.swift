//
//  DTOs.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

public struct SignUpRequestDTO: Encodable, Sendable {
    public let email: String
    public let password: String
    public let displayName: String?
}

public struct LoginRequestDTO: Encodable, Sendable {
    public let email: String
    public let password: String
}

public struct RefreshTokenRequestDTO: Encodable, Sendable {
    public let refreshToken: String
}

public struct ForgotPasswordRequestDTO: Encodable, Sendable {
    public let email: String
}

public struct ResetPasswordRequestDTO: Encodable, Sendable {
    public let token: String
    public let newPassword: String
}

public struct AuthResponseDTO: Decodable, Sendable {
    public let accessToken: String
    public let tokenType: String
    public let expiresIn: Int
    public let expiresAt: String
    public let refreshToken: String
    public let user: UserDTO
}
