//
//  WebAuthenticationSessionRunning.swift
//  Authentication
//
//  Created by Kirill Pukhov on 21.12.2026.
//

import Foundation

protocol WebAuthenticationSessionRunner: Sendable {
    @MainActor
    func authenticate(url: URL, callbackURLScheme: String) async throws -> URL
}
