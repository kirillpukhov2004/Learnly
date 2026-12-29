//
//  GitHubOAuthURLBuilderTests.swift
//  AuthenticationTests
//
//  Created by Kirill Pukhov on 29.12.2026.
//

import Foundation
import Testing
@testable import Authentication
import AuthenticationInterface

@Suite
struct GitHubOAuthURLBuilderTests {
    private let sut = GitHubOAuthURLBuilder()

    @Test("extractAuthorizationCode returns code from valid callback URL")
    func extractAuthorizationCodeReturnsCode() throws {
        let callbackURL = try #require(URL(string: "learnly://auth-callback?code=oauth-code-123"))

        let code = try sut.extractAuthorizationCode(from: callbackURL)

        #expect(code == "oauth-code-123")
    }

    @Test("extractAuthorizationCode throws cancelled on access_denied")
    func extractAuthorizationCodeThrowsCancelledOnAccessDenied() throws {
        let callbackURL = try #require(URL(string: "learnly://auth-callback?error=access_denied"))

        #expect {
            try sut.extractAuthorizationCode(from: callbackURL)
        } throws: { error in
            guard case .cancelled = error as? OAuthError else { return false }
            return true
        }
    }

    @Test("extractAuthorizationCode throws missingAuthorizationCode on foreign host")
    func extractAuthorizationCodeThrowsOnForeignHost() throws {
        let callbackURL = try #require(URL(string: "learnly://evil-host?code=oauth-code-123"))

        #expect {
            try sut.extractAuthorizationCode(from: callbackURL)
        } throws: { error in
            guard case .missingAuthorizationCode = error as? OAuthError else { return false }
            return true
        }
    }
}
