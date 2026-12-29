//
//  CryptoPKCEGeneratorTests.swift
//  AuthenticationTests
//
//  Created by Kirill Pukhov on 29.12.2026.
//

import Foundation
import Testing
@testable import Authentication

@Suite
struct CryptoPKCEGeneratorTests {
    // RFC 7636 Appendix B test vector
    private static let rfc7636Octets: [UInt8] = [
        116, 24, 223, 180, 151, 153, 224, 37,
        79, 250, 96, 125, 216, 173, 187, 186,
        22, 212, 37, 77, 105, 214, 191, 240,
        91, 88, 5, 88, 83, 132, 141, 121
    ]
    private static let rfc7636CodeVerifier = "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"
    private static let rfc7636CodeChallenge = "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM"

    @Test("makeCodeChallenge matches RFC 7636 Appendix B example")
    func makeCodeChallengeMatchesRFC7636Example() {
        let challenge = CryptoPKCEGenerator.makeCodeChallenge(for: Self.rfc7636CodeVerifier)

        #expect(challenge == Self.rfc7636CodeChallenge)
    }

    @Test("generate produces RFC 7636 Appendix B verifier and challenge for its octets")
    func generateMatchesRFC7636Example() throws {
        let sut = CryptoPKCEGenerator(randomBytes: { _ in Data(Self.rfc7636Octets) })

        let pair = try sut.generate()

        #expect(pair == PKCEPair(
            codeVerifier: Self.rfc7636CodeVerifier,
            codeChallenge: Self.rfc7636CodeChallenge
        ))
    }
}
