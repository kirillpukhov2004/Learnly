//
//  LiveGraphQLClientTests.swift
//  GraphQLTests
//

import Foundation
import Testing
@_spi(Execution) @_spi(Unsafe) import ApolloAPI
import Apollo
import GraphQL
import GraphQLAPI
import GraphQLInterface

@Suite
struct LiveGraphQLClientTests {
    @Test("Returns decoded data for a successful query")
    func fetchReturnsDecodedData() async throws {
        let store = ApolloStore(cache: InMemoryNormalizedCache())
        let data = try await ProfileQuery.Data(data: [
            "profile": [
                "__typename": "Profile",
                "id": "user-1",
                "displayName": "Alice",
                "avatarUrl": "https://example.test/avatar.png"
            ]
        ])
        let transport = StubNetworkTransport { _ in
            GraphQLResponse<ProfileQuery>(
                data: data,
                extensions: nil,
                errors: nil,
                source: .server,
                dependentKeys: nil
            )
        }
        let client = LiveGraphQLClient(
            apolloClient: ApolloClient(networkTransport: transport, store: store)
        )

        let result = try await client.fetch(ProfileQuery(id: "user-1"))

        #expect(result.profile?.id == "user-1")
        #expect(result.profile?.displayName == "Alice")
        #expect(result.profile?.avatarUrl == "https://example.test/avatar.png")
    }

    @Test("Throws graphQL error with message and extension code")
    func fetchThrowsGraphQLErrorWithCode() async throws {
        let store = ApolloStore(cache: InMemoryNormalizedCache())
        let errorObject: JSONObject = [
            "message": "Authentication required",
            "extensions": ["code": "UNAUTHENTICATED"]
        ]
        let error = GraphQLError(errorObject)
        let transport = StubNetworkTransport { _ in
            GraphQLResponse<ProfileQuery>(
                data: nil,
                extensions: nil,
                errors: [error],
                source: .server,
                dependentKeys: nil
            )
        }
        let client = LiveGraphQLClient(
            apolloClient: ApolloClient(networkTransport: transport, store: store)
        )

        await #expect(
            throws: GraphQLClientError.graphQL(
                errors: [GraphQLOperationError(message: "Authentication required", code: "UNAUTHENTICATED")]
            )
        ) {
            _ = try await client.fetch(ProfileQuery(id: "user-1"))
        }
    }

    @Test("Throws noData when response has neither data nor errors")
    func fetchThrowsNoData() async throws {
        let store = ApolloStore(cache: InMemoryNormalizedCache())
        let transport = StubNetworkTransport { _ in
            GraphQLResponse<ProfileQuery>(
                data: nil,
                extensions: nil,
                errors: nil,
                source: .server,
                dependentKeys: nil
            )
        }
        let client = LiveGraphQLClient(
            apolloClient: ApolloClient(networkTransport: transport, store: store)
        )

        await #expect(throws: GraphQLClientError.noData) {
            _ = try await client.fetch(ProfileQuery(id: "user-1"))
        }
    }

    @Test("Clears normalized cache entries in ApolloStore")
    func clearCacheEmptiesStore() async throws {
        let store = ApolloStore(cache: InMemoryNormalizedCache())
        let query = ProfileQuery(id: "user-1")
        let data = try await ProfileQuery.Data(data: [
            "profile": [
                "__typename": "Profile",
                "id": "user-1",
                "displayName": "Alice",
                "avatarUrl": NSNull()
            ]
        ])
        try await store.withinReadWriteTransaction { transaction in
            try await transaction.write(data: data, for: query)
        }

        let transport = StubNetworkTransport { _ in
            GraphQLResponse<ProfileQuery>(
                data: nil,
                extensions: nil,
                errors: nil,
                source: .server,
                dependentKeys: nil
            )
        }
        let client = LiveGraphQLClient(
            apolloClient: ApolloClient(networkTransport: transport, store: store)
        )

        #expect(try await store.load(query) != nil)
        try await client.clearCache()
        #expect(try await store.load(query) == nil)
    }
}

// MARK: - Helpers

private final class StubNetworkTransport: NetworkTransport, @unchecked Sendable {
    private let handler: @Sendable (Any) throws -> Any

    init(handler: @escaping @Sendable (Any) throws -> Any) {
        self.handler = handler
    }

    func send<Query: GraphQLQuery>(
        query: Query,
        fetchBehavior: FetchBehavior,
        requestConfiguration: RequestConfiguration
    ) throws -> AsyncThrowingStream<GraphQLResponse<Query>, any Error> {
        let response = try handler(query) as? GraphQLResponse<Query>
        return AsyncThrowingStream { continuation in
            if let response {
                continuation.yield(response)
            }
            continuation.finish()
        }
    }

    func send<Mutation: GraphQLMutation>(
        mutation: Mutation,
        requestConfiguration: RequestConfiguration
    ) throws -> AsyncThrowingStream<GraphQLResponse<Mutation>, any Error> {
        let response = try handler(mutation) as? GraphQLResponse<Mutation>
        return AsyncThrowingStream { continuation in
            if let response {
                continuation.yield(response)
            }
            continuation.finish()
        }
    }
}
