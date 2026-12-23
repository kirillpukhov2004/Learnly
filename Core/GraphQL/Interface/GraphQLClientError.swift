//
//  GraphQLClientError.swift
//  GraphQLInterface
//

public struct GraphQLOperationError: Sendable, Equatable {
    public let message: String
    public let code: String?

    public init(message: String, code: String? = nil) {
        self.message = message
        self.code = code
    }
}

public enum GraphQLClientError: Error, Sendable, Equatable {
    case graphQL(errors: [GraphQLOperationError])
    case noData
    case cacheMiss
    case transport(String)
}
