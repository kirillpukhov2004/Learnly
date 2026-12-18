//
//  RequestBody.swift
//  NetworkingInterface
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation

public enum RequestBody: Sendable {
    case json(parameters: any Encodable & Sendable, encoder: JSONEncoder = JSONEncoder())
    case urlEncodedForm(parameters: [URLQueryItem])
    case multipart(parts: [MultipartData])
}
