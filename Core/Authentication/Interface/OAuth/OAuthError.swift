//
//  OAuthError.swift
//  Authentication
//
//  Created by Kirill Pukhov on 21.12.2026.
//

import Foundation

public enum OAuthError: Error {
    case cancelled
    case invalidAuthorizeURL
    case presentationContextUnavailable
    case failedToStartSession
    case providerError(String)
    case missingAuthorizationCode
    case pkceGenerationFailed
}
