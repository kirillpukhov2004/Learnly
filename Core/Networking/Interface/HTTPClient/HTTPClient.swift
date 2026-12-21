//
//  HTTPClient.swift
//  NetworkingInterface
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import Foundation

public protocol HTTPClient: Sendable {
    func data(_ request: URLRequest) async throws -> (Data, HTTPURLResponse)
    func upload(
        _ request: URLRequest,
        from bodyData: Data,
        onProgress: @escaping @Sendable (UploadProgress) -> Void
    ) async throws -> (Data, HTTPURLResponse)
}
