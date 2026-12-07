//
//  APIClient.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

enum APIConfiguration {
    static let baseURL = URL(string: "https://learnly-backend-ydxa.onrender.com/")!
}

public struct UploadProgress: Sendable, Equatable {
    public let bytesSent: Int64
    public let totalBytesExpected: Int64

    public var fractionCompleted: Double {
        guard totalBytesExpected > 0 else { return 0 }
        return min(max(Double(bytesSent) / Double(totalBytesExpected), 0), 1)
    }
}

public struct UploadTask<Response: Sendable>: Sendable {
    public let progressStream: AsyncStream<UploadProgress>
    private let task: Task<Response, any Error>

    public init(
        progress: AsyncStream<UploadProgress>,
        task: Task<Response, any Error>
    ) {
        self.progressStream = progress
        self.task = task
    }

    public var value: Response {
        get async throws {
            try await withTaskCancellationHandler {
                try await task.value
            } onCancel: {
                task.cancel()
            }
        }
    }

    public func cancel() {
        task.cancel()
    }
}

public final class APIClient: Sendable {
    private let baseURL: URL
    private let publicClient: any HTTPClient
    private let authenticatedClient: any HTTPClient

    private let decoder: JSONDecoder = {
        var decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    init(
        baseURL: URL = APIConfiguration.baseURL,
        publicClient: any HTTPClient,
        authenticatedClient: any HTTPClient
    ) {
        self.baseURL = baseURL
        self.publicClient = publicClient
        self.authenticatedClient = authenticatedClient
    }

    func data<Response: Decodable & Sendable>(
        _ endpoint: any Endpoint
    ) async throws -> Response {
        let data = try await _data(endpoint)
        return try decoder.decode(Response.self, from: data)
    }

    func data(_ endpoint: any Endpoint) async throws {
        try await _data(endpoint)
    }

    @discardableResult
    private func _data(_ endpoint: any Endpoint) async throws -> Data {
        let request = try endpoint.asURLRequest(baseURL: baseURL)
        let client = endpoint.requiresAuth ? authenticatedClient : publicClient
        let (data, response) = try await client.perform(request)
        let validatedData = try validate(data: data, response: response)
        return validatedData
    }

    func upload<Response: Decodable & Sendable>(
        _ endpoint: any Endpoint
    ) -> UploadTask<Response> {
        _upload(endpoint) { [decoder] in try decoder.decode(Response.self, from: $0) }
    }

    func upload(_ endpoint: any Endpoint) -> UploadTask<Void> {
        _upload(endpoint) { _ in () }
    }

    private func _upload<Response: Sendable>(
        _ endpoint: any Endpoint,
        parse: @escaping @Sendable (Data) throws -> Response
    ) -> UploadTask<Response> {
        let (progressStream, continuation) = AsyncStream<UploadProgress>.makeStream(
            bufferingPolicy: .bufferingNewest(1)
        )

        let task = Task<Response, any Error> {
            defer { continuation.finish() }

            var request = try endpoint.asURLRequest(baseURL: baseURL)
            let bodyData = request.httpBody ?? Data()
            request.httpBody = nil

            let client = endpoint.requiresAuth ? authenticatedClient : publicClient
            let (data, response) = try await client.upload(
                request,
                from: bodyData
            ) { uploadProgress in
                continuation.yield(uploadProgress)
            }

            let validatedData = try validate(data: data, response: response)
            return try parse(validatedData)
        }

        return UploadTask(progress: progressStream, task: task)
    }

    private func validate(data: Data, response: HTTPURLResponse) throws -> Data {
        guard (200..<300).contains(response.statusCode) else {
            let reason = (try? decoder.decode(APIErrorDTO.self, from: data))?.reason
            ?? HTTPURLResponse.localizedString(forStatusCode: response.statusCode)
            throw APIError.server(statusCode: response.statusCode, reason: reason)
        }
        return data
    }
}
