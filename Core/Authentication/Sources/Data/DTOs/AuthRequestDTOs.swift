//
//  AuthRequestDTOs.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

struct SignUpRequestDTO: Encodable, Sendable {
    let email: String
    let password: String
    let displayName: String?
}

struct LoginRequestDTO: Encodable, Sendable {
    let email: String
    let password: String
}

struct GitHubTokenRequestDTO: Encodable, Sendable {
    let code: String
    let codeVerifier: String
}

struct RefreshTokenRequestDTO: Encodable, Sendable {
    let refreshToken: String
}

struct ForgotPasswordRequestDTO: Encodable, Sendable {
    let email: String
}

struct ResetPasswordRequestDTO: Encodable, Sendable {
    let token: String
    let newPassword: String
}
