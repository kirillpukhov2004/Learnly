//
//  Endpoint.swift
//  Core
//
//  Created by Kirill Pukhov on 30.11.2026.
//

import Foundation

public enum HTTPMethod: String, Sendable {
    case delete = "DELETE"
    case get = "GET"
    case patch = "PATCH"
    case post = "POST"
    case put = "PUT"
}

public protocol Endpoint: Sendable {
    typealias Parameters = any Encodable & Sendable

    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var parameters: Parameters? { get }
    var parameterEncoder: any ParameterEncoder { get }
    var requiresAuth: Bool { get }
}

extension Endpoint {
    public var headers: [String: String] { [:] }
    public var parameters: Parameters? { nil }
    public var parameterEncoder: any ParameterEncoder { JSONParameterEncoder() }
}

extension Endpoint {
    func asURLRequest(baseURL: URL) throws -> URLRequest {
        var request = URLRequest(url: baseURL.appendingPathComponent(path))
        request.httpMethod = method.rawValue
        headers.forEach { request.addValue($1, forHTTPHeaderField: $0) }
        try encodeParameters(into: &request)
        return request
    }

    private func encodeParameters(into request: inout URLRequest) throws {
        guard let parameters else { return }
        try parameterEncoder.encode(parameters, into: &request)
    }
}
