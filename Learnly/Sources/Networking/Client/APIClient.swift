//
//  APIClient.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

// MARK: - Configuration

enum APIConfiguration {
    static let baseURL = URL(string: "https://learnly-backend-ydxa.onrender.com/")!
}

// MARK: - APIClientError

public enum APIClientError: LocalizedError, Equatable, Sendable {
    case server(statusCode: Int, reason: String)
    case decoding(String)

    public var errorDescription: String? {
        switch self {
        case .server(let statusCode, let reason):
            let trimmed = reason.trimmingCharacters(in: .whitespacesAndNewlines)
            return "Server error (\(statusCode))." + (trimmed.isEmpty ? "" : " \(trimmed)")
        case .decoding(let message):
            let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? "Failed to decode server response." : trimmed
        }
    }
}

// MARK: - APIClientProtocol

public protocol APIClientProtocol: Sendable {
    var baseURL: URL { get }
    func data<Response: Decodable & Sendable>(_ endpoint: any Endpoint) async throws -> Response
    func data(_ endpoint: any Endpoint) async throws
    func upload<Response: Decodable & Sendable>(_ endpoint: any Endpoint) -> UploadTask<Response>
    func upload(_ endpoint: any Endpoint) -> UploadTask<Void>
}

// MARK: - APIClient

public final class APIClient: APIClientProtocol {
    public let baseURL: URL
    private let publicClient: any HTTPClient
    private let authenticatedClient: any HTTPClient

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    // MARK: - Lifecycle

    init(
        baseURL: URL = APIConfiguration.baseURL,
        publicClient: any HTTPClient,
        authenticatedClient: any HTTPClient
    ) {
        self.baseURL = baseURL
        self.publicClient = publicClient
        self.authenticatedClient = authenticatedClient
    }

    // MARK: - Data Requests

    public func data<Response: Decodable & Sendable>(
        _ endpoint: any Endpoint
    ) async throws -> Response {
        let data = try await _data(endpoint)
        return try decode(Response.self, from: data)
    }

    public func data(_ endpoint: any Endpoint) async throws {
        try await _data(endpoint)
    }

    @discardableResult
    private func _data(_ endpoint: any Endpoint) async throws -> Data {
        let request = try endpoint.asURLRequest(baseURL: baseURL)
        let client = endpoint.requiresAuth ? authenticatedClient : publicClient
        let (data, response) = try await client.data(request)
        let validatedData = try validate(data: data, response: response)
        return validatedData
    }

    // MARK: - Upload Requests

    public func upload<Response: Decodable & Sendable>(
        _ endpoint: any Endpoint
    ) -> UploadTask<Response> {
        _upload(endpoint) { [self] in try self.decode(Response.self, from: $0) }
    }

    public func upload(_ endpoint: any Endpoint) -> UploadTask<Void> {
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

    // MARK: - Decoding & Validation

    private func decode<Response: Decodable>(
        _ type: Response.Type,
        from data: Data
    ) throws -> Response {
        do {
            return try decoder.decode(type, from: data)
        } catch let error as DecodingError {
            throw APIClientError.decoding(error.localizedDescription)
        }
    }

    private func validate(data: Data, response: HTTPURLResponse) throws -> Data {
        guard (200..<300).contains(response.statusCode) else {
            let reason = (try? decoder.decode(APIErrorDTO.self, from: data))?.reason
            ?? HTTPURLResponse.localizedString(forStatusCode: response.statusCode)
            throw APIClientError.server(statusCode: response.statusCode, reason: reason)
        }
        return data
    }
}
