//
//  AuthEndpoint.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import NetworkingInterface

enum AuthEndpoint: Endpoint {
    case signup(SignUpRequestDTO)
    case login(LoginRequestDTO)
    case githubToken(GitHubTokenRequestDTO)
    case refresh(RefreshTokenRequestDTO)
    case logout
    case forgotPassword(ForgotPasswordRequestDTO)
    case resetPassword(ResetPasswordRequestDTO)
    case deleteAccount

    var path: String {
        switch self {
        case .signup: "api/v1/auth/signup"
        case .login: "api/v1/auth/login"
        case .githubToken: "api/v1/auth/github/token"
        case .refresh: "api/v1/auth/refresh"
        case .logout: "api/v1/auth/logout"
        case .forgotPassword: "api/v1/auth/password/forgot"
        case .resetPassword: "api/v1/auth/password/reset"
        case .deleteAccount: "api/v1/auth/account"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .signup, .login, .githubToken, .refresh, .logout, .forgotPassword, .resetPassword:
            .post
        case .deleteAccount:
            .delete
        }
    }

    var body: RequestBody? {
        switch self {
        case .signup(let dto): return .json(parameters: dto)
        case .login(let dto): return .json(parameters: dto)
        case .githubToken(let dto): return .json(parameters: dto)
        case .refresh(let dto): return .json(parameters: dto)
        case .forgotPassword(let dto): return .json(parameters: dto)
        case .resetPassword(let dto): return .json(parameters: dto)
        case .logout, .deleteAccount: return nil
        }
    }

    var requiresAuth: Bool {
        switch self {
        case .signup, .login, .githubToken, .forgotPassword, .resetPassword, .refresh:
            return false
        case .logout, .deleteAccount:
            return true
        }
    }
}
