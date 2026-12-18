//
//  UploadProgress.swift
//  NetworkingInterface
//
//  Created by Kirill Pukhov on 11.12.2026.
//

public struct UploadProgress: Sendable, Equatable {
    public let bytesSent: Int64
    public let totalBytesExpected: Int64

    public var fractionCompleted: Double {
        guard totalBytesExpected > 0 else { return 0 }
        return min(max(Double(bytesSent) / Double(totalBytesExpected), 0), 1)
    }

    public init(bytesSent: Int64, totalBytesExpected: Int64) {
        self.bytesSent = bytesSent
        self.totalBytesExpected = totalBytesExpected
    }
}
