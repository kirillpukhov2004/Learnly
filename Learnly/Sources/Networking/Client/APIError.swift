//
//  APIError.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

import Foundation

public enum APIError: LocalizedError, Equatable {
    case server(statusCode: Int, reason: String)

    public var errorDescription: String? {
        switch self {
        case .server(let statusCode, let reason):
            return "Status code: \(statusCode) \nReason: \(reason)"
        }
    }
}
