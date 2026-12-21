//
//  PKCEPair.swift
//  Authentication
//
//  Created by Kirill Pukhov on 21.12.2026.
//

struct PKCEPair: Equatable, Sendable {
    let codeVerifier: String
    let codeChallenge: String
    let method: String = "S256"
}
