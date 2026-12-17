//
//  AuthDeepLinkRoute.swift
//  AuthInterface
//
//  Created by Kirill Pukhov on 16.12.2026.
//

public enum AuthDeepLinkRoute: Hashable, Sendable {
    case resetPassword(token: String)
}
