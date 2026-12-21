//
//  GitHubOAuthURLBuilder.swift
//  Authentication
//
//  Created by Kirill Pukhov on 21.12.2026.
//

import Foundation
import AuthenticationInterface

struct GitHubOAuthURLBuilder: Sendable {
    static let callbackURLScheme = "learnly"
    private static let callbackHost = "auth-callback"
    private static let defaultRedirectURI = "learnly://auth-callback"

    func makeAuthorizeURL(
        baseURL: URL,
        codeChallenge: String,
        redirectURI: String = defaultRedirectURI
    ) -> URL {
        baseURL
            .appending(path: "api/v1/auth/github/authorize")
            .appending(queryItems: [
                URLQueryItem(name: "redirect_to", value: redirectURI),
                URLQueryItem(name: "code_challenge", value: codeChallenge),
                URLQueryItem(name: "code_challenge_method", value: "S256")
            ])
    }

    func extractAuthorizationCode(from callbackURL: URL) throws -> String {
        guard let components = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false),
              components.scheme?.lowercased() == Self.callbackURLScheme,
              components.host?.lowercased() == Self.callbackHost
        else {
            throw OAuthError.missingAuthorizationCode
        }

        let queryItems = components.queryItems ?? []

        if let error = Self.queryValue(named: "error", in: queryItems) {
            if error.lowercased() == "access_denied" {
                throw OAuthError.cancelled
            }
            let description = Self.queryValue(named: "error_description", in: queryItems)
            throw OAuthError.providerError(description ?? error)
        }

        guard let code = Self.queryValue(named: "code", in: queryItems) else {
            throw OAuthError.missingAuthorizationCode
        }

        return code
    }

    private static func queryValue(named name: String, in items: [URLQueryItem]) -> String? {
        guard let raw = items.first(where: { $0.name == name })?.value else {
            return nil
        }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
