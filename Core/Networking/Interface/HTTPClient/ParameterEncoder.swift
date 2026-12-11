//
//  ParameterEncoder.swift
//  Learnly
//
//  Created by Kirill Pukhov on 30.11.2026.
//

import Foundation

public protocol ParameterEncoder: Sendable {
    associatedtype Parameters: Sendable

    func encode(_ parameters: Parameters, into request: inout URLRequest) throws
}
