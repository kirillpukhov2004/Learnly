//
//  DeepLinkParserTests.swift
//  LearnlyTests
//
//  Created by Kirill Pukhov on 29.12.2026.
//

import Foundation
import Testing
@testable import Learnly

@Suite
struct DeepLinkParserTests {
    private let parser = DeepLinkParser()

    @Test("Valid reset password deep link returns trimmed token", arguments: [
        "learnly://reset-password?token=abc123",
        "learnly://reset-password?token=%20abc123%20"
    ])
    func validResetPasswordLink(rawURL: String) throws {
        let url = try #require(URL(string: rawURL))

        #expect(parser.parse(url) == .resetPassword(token: "abc123"))
    }

    @Test("Empty or missing token returns nil", arguments: [
        "learnly://reset-password?token=",
        "learnly://reset-password?token=%20%20",
        "learnly://reset-password"
    ])
    func emptyOrMissingTokenReturnsNil(rawURL: String) throws {
        let url = try #require(URL(string: rawURL))

        #expect(parser.parse(url) == nil)
    }

    @Test("Foreign host returns nil")
    func foreignHostReturnsNil() throws {
        let url = try #require(URL(string: "learnly://other-host?token=abc123"))

        #expect(parser.parse(url) == nil)
    }
}
