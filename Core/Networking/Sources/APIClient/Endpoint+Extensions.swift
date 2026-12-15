//
//  Endpoint+Extensions.swift
//  Networking
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation
import NetworkingInterface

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
