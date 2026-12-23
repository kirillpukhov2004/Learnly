//
//  SpyGraphQLClient.swift
//  GraphQLTesting
//

import ApolloAPI
import GraphQLInterface

public actor SpyGraphQLClient: GraphQLClient {
    public private(set) var fetchCallCount = 0
    public private(set) var performCallCount = 0
    public private(set) var clearCacheCallCount = 0
    public private(set) var receivedCachePolicies: [GraphQLCachePolicy] = []

    private let fetchHandler: @Sendable (any Sendable, GraphQLCachePolicy) async throws -> any Sendable
    private let performHandler: @Sendable (any Sendable) async throws -> any Sendable
    private let clearCacheHandler: @Sendable () async throws -> Void

    public init(
        fetchHandler: @escaping @Sendable (any Sendable, GraphQLCachePolicy) async throws -> any Sendable = { _, _ in
            throw GraphQLClientError.noData
        },
        performHandler: @escaping @Sendable (any Sendable) async throws -> any Sendable = { _ in
            throw GraphQLClientError.noData
        },
        clearCacheHandler: @escaping @Sendable () async throws -> Void = {}
    ) {
        self.fetchHandler = fetchHandler
        self.performHandler = performHandler
        self.clearCacheHandler = clearCacheHandler
    }

    public func fetch<Query: GraphQLQuery>(
        _ query: Query,
        cachePolicy: GraphQLCachePolicy
    ) async throws -> Query.Data
    where Query.ResponseFormat == SingleResponseFormat {
        fetchCallCount += 1
        receivedCachePolicies.append(cachePolicy)
        let result = try await fetchHandler(query, cachePolicy)
        guard let typed = result as? Query.Data else {
            throw GraphQLClientError.noData
        }
        return typed
    }

    public func perform<Mutation: GraphQLMutation>(
        _ mutation: Mutation
    ) async throws -> Mutation.Data
    where Mutation.ResponseFormat == SingleResponseFormat {
        performCallCount += 1
        let result = try await performHandler(mutation)
        guard let typed = result as? Mutation.Data else {
            throw GraphQLClientError.noData
        }
        return typed
    }

    public func clearCache() async throws {
        clearCacheCallCount += 1
        try await clearCacheHandler()
    }
}
