//
//  GraphQLClient.swift
//  GraphQLInterface
//

import ApolloAPI

public protocol GraphQLClient: Sendable {
    func fetch<Query: GraphQLQuery>(
        _ query: Query,
        cachePolicy: GraphQLCachePolicy
    ) async throws -> Query.Data
    where Query.ResponseFormat == SingleResponseFormat

    func perform<Mutation: GraphQLMutation>(
        _ mutation: Mutation
    ) async throws -> Mutation.Data
    where Mutation.ResponseFormat == SingleResponseFormat

    func clearCache() async throws
}

public extension GraphQLClient {
    func fetch<Query: GraphQLQuery>(
        _ query: Query
    ) async throws -> Query.Data
    where Query.ResponseFormat == SingleResponseFormat {
        try await fetch(query, cachePolicy: .cacheFirst)
    }
}
