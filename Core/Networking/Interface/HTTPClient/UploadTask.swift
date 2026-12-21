//
//  UploadTask.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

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
