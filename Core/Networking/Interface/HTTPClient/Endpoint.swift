//
//  Endpoint.swift
//  Core
//
//  Created by Kirill Pukhov on 30.11.2026.
//

import Foundation

public protocol Endpoint: Sendable {
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var queryItems: [URLQueryItem] { get }
    var body: RequestBody? { get }
    var requiresAuth: Bool { get }
}

extension Endpoint {
    public var headers: [String: String] { [:] }
    public var queryItems: [URLQueryItem] { [] }
    public var body: RequestBody? { nil }
}
