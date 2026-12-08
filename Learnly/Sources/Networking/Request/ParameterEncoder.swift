//
//  ParameterEncoder.swift
//  Learnly
//
//  Created by Kirill Pukhov on 30.11.2026.
//

import Foundation

// MARK: - ParameterEncoder

public protocol ParameterEncoder: Sendable {
    associatedtype Parameters: Sendable

    func encode(_ parameters: Parameters, into request: inout URLRequest) throws
}

// MARK: - JSONParameterEncoder

public struct JSONParameterEncoder: ParameterEncoder {
    public typealias Parameters = any Sendable & Encodable

    public let jsonEncoder: JSONEncoder

    public init(jsonEncoder: JSONEncoder = JSONEncoder()) {
        self.jsonEncoder = jsonEncoder
    }

    public func encode(
        _ parameters: Parameters,
        into request: inout URLRequest
    ) throws {
        request.httpBody = try jsonEncoder.encode(parameters)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    }
}

// MARK: - URLEncodedFormParameterEncoder

public struct URLEncodedFormParameterEncoder: ParameterEncoder {
    public enum Destination: Sendable {
        case queryString
        case httpBody
    }

    public let destination: Destination

    public init(destination: Destination) {
        self.destination = destination
    }

    public func encode(_ items: [URLQueryItem], into request: inout URLRequest) throws {
        let encodedString = items
            .map { item in
                let key = escape(item.name)
                guard let value = item.value else { return key }
                return "\(key)=\(escape(value))"
            }
            .joined(separator: "&")

        switch destination {
        case .queryString:
            guard let url = request.url,
                  var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
                throw HTTPClientError.invalidURL
            }
            if let existing = components.percentEncodedQuery, !existing.isEmpty {
                components.percentEncodedQuery = "\(existing)&\(encodedString)"
            } else {
                components.percentEncodedQuery = encodedString
            }
            request.url = components.url

        case .httpBody:
            request.httpBody = Data(encodedString.utf8)
            request.setValue(
                "application/x-www-form-urlencoded; charset=utf-8",
                forHTTPHeaderField: "Content-Type"
            )
        }
    }

    private func escape(_ string: String) -> String {
        string.addingPercentEncoding(withAllowedCharacters: .rfc3986Unreserved) ?? string
    }
}

// MARK: - CharacterSet

private extension CharacterSet {
    static let rfc3986Unreserved: CharacterSet = {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        return allowed
    }()
}
