//
//  AuthSessionState.swift
//  Authorization
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import CoreModels

public enum AuthSessionState: Equatable, Sendable {
    case loading
    case unauthenticated
    case authenticated(User)
    case restoreFailed(String)
}
