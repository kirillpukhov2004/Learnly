//
//  HTTPMethod.swift
//  NetworkingInterface
//
//  Created by Kirill Pukhov on 11.12.2026.
//

public enum HTTPMethod: String, Sendable {
    case delete = "DELETE"
    case get = "GET"
    case patch = "PATCH"
    case post = "POST"
    case put = "PUT"
}
