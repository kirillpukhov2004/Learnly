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

public enum RequestBody: Sendable {
    case json(parameters: any Encodable & Sendable, encoder: JSONEncoder = JSONEncoder())
    case urlEncodedForm(parameters: [URLQueryItem])
    case multipart(parts: [MultipartData])
}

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

extension Endpoint {
    func asURLRequest(baseURL: URL) throws -> URLRequest {
        var request = URLRequest(url: baseURL.appendingPathComponent(path))
        request.httpMethod = method.rawValue
        headers.forEach { request.addValue($1, forHTTPHeaderField: $0) }
        try encodeQueryItems(into: &request)
        try encodeBody(into: &request)
        return request
    }

    private func encodeQueryItems(into request: inout URLRequest) throws {
        guard !queryItems.isEmpty else { return }

        let parameterEncoder = URLEncodedFormParameterEncoder(destination: .queryString)
        try parameterEncoder.encode(queryItems, into: &request)
    }

    private func encodeBody(into request: inout URLRequest) throws {
        guard let body else { return }

        switch body {
        case .json(let parameters, let jsonEncoder):
            let parameterEncoder = JSONParameterEncoder(jsonEncoder: jsonEncoder)
            try parameterEncoder.encode(parameters, into: &request)
        case .urlEncodedForm(let parameters):
            let parameterEncoder = URLEncodedFormParameterEncoder(destination: .httpBody)
            try parameterEncoder.encode(parameters, into: &request)
        case .multipart(let parts):
            let encoder = MultipartDataEncoder()
            encoder.encode(parts, into: &request)
        }
    }
}
