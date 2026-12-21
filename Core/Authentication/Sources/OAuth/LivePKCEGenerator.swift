//
//  CryptoPKCEGenerator.swift
//  Authentication
//
//  Created by Kirill Pukhov on 21.12.2026.
//

import CryptoKit
import Foundation
import Security
import AuthenticationInterface

struct CryptoPKCEGenerator: PKCEGenerator {
    private let byteCount: Int
    private let randomBytes: @Sendable (Int) throws -> Data

    init(
        byteCount: Int = 32,
        randomBytes: @escaping @Sendable (Int) throws -> Data = Self.secureRandomBytes
    ) {
        self.byteCount = byteCount
        self.randomBytes = randomBytes
    }

    func generate() throws -> PKCEPair {
        let bytes = try randomBytes(byteCount)
        let codeVerifier = bytes.base64URLEncodedString()
        let codeChallenge = Self.makeCodeChallenge(for: codeVerifier)
        return PKCEPair(codeVerifier: codeVerifier, codeChallenge: codeChallenge)
    }

    static func makeCodeChallenge(for codeVerifier: String) -> String {
        let digest = SHA256.hash(data: Data(codeVerifier.utf8))
        return Data(digest).base64URLEncodedString()
    }

    private static func secureRandomBytes(count: Int) throws -> Data {
        var bytes = [UInt8](repeating: 0, count: count)
        let status = SecRandomCopyBytes(kSecRandomDefault, count, &bytes)
        guard status == errSecSuccess else {
            throw OAuthError.pkceGenerationFailed
        }
        return Data(bytes)
    }
}

private extension Data {
    func base64URLEncodedString() -> String {
        base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
