//
//  ParameterEncoder.swift
//  Learnly
//
//  Created by Kirill Pukhov on 30.11.2026.
//

import Foundation

public protocol ParameterEncoder: Sendable {
    typealias Parameters = any Encodable & Sendable

    func encode(_ parameters: Parameters, into request: inout URLRequest) throws
}

public final class JSONParameterEncoder: ParameterEncoder {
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
