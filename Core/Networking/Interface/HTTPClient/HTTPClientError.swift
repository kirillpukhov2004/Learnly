//
//  HTTPClientError.swift
//  Networking
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation

public enum HTTPClientError: LocalizedError, Equatable, Sendable {
    case invalidURL
    case invalidResponse
    case authenticationRequired
    case noInternet
    case timeout
    case network(String)

    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .authenticationRequired:
            return "Your session has expired."
        case .noInternet:
            return "No internet connection."
        case .timeout:
            return "The request timed out."
        case .network(let message):
            let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? "A network error occurred." : trimmed
        }
    }
}
