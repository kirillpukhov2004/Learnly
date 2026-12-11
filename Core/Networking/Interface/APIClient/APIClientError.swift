//
//  APIClientError.swift
//  Networking
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation

public enum APIClientError: LocalizedError, Equatable, Sendable {
    case server(statusCode: Int, reason: String)
    case decoding(String)

    public var errorDescription: String? {
        switch self {
        case .server(let statusCode, let reason):
            let trimmed = reason.trimmingCharacters(in: .whitespacesAndNewlines)
            return "Server error (\(statusCode))." + (trimmed.isEmpty ? "" : " \(trimmed)")
        case .decoding(let message):
            let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? "Failed to decode server response." : trimmed
        }
    }
}
