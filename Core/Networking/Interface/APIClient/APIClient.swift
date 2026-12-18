//
//  APIClient.swift
//  Networking
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation

public protocol APIClient: Sendable {
    var baseURL: URL { get }
    func data<Response: Decodable & Sendable>(_ endpoint: any Endpoint) async throws -> Response
    func data(_ endpoint: any Endpoint) async throws
    func upload<Response: Decodable & Sendable>(_ endpoint: any Endpoint) -> UploadTask<Response>
    func upload(_ endpoint: any Endpoint) -> UploadTask<Void>
}
