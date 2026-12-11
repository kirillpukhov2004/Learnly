//
//  UploadTask.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

// MARK: - UploadProgress

public struct UploadProgress: Sendable, Equatable {
    public let bytesSent: Int64
    public let totalBytesExpected: Int64

    public var fractionCompleted: Double {
        guard totalBytesExpected > 0 else { return 0 }
        return min(max(Double(bytesSent) / Double(totalBytesExpected), 0), 1)
    }
}

// MARK: - UploadTask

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
