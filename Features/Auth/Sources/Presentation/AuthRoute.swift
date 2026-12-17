//
//  AuthRoute.swift
//  Auth
//
//  Created by Kirill Pukhov on 15.12.2026.
//

enum AuthRoute: Hashable, Sendable {
    case forgotPassword(initialEmail: String)
    case resetPassword(token: String)
}
