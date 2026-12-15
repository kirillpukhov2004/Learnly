//
//  JSONParameterEncoder.swift
//  Networking
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation
import NetworkingInterface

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
