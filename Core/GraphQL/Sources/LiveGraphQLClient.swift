//
//  LiveGraphQLClient.swift
//  GraphQL
//

import Foundation
import Apollo
import ApolloAPI
import GraphQLInterface
import NetworkingInterface

public final class LiveGraphQLClient: GraphQLClient {
    private let apolloClient: ApolloClient

    public var store: ApolloStore {
        apolloClient.store
    }

    // MARK: - Lifecycle

    public init(apolloClient: ApolloClient) {
        self.apolloClient = apolloClient
    }

    public convenience init(
        endpointURL: URL,
        normalizedCache: any NormalizedCache = InMemoryNormalizedCache(),
        interceptorProvider: any InterceptorProvider = DefaultInterceptorProvider.shared,
        requestTimeout: TimeInterval = 90
    ) {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = requestTimeout
        configuration.timeoutIntervalForResource = requestTimeout

        let store = ApolloStore(cache: normalizedCache)
        let transport = RequestChainNetworkTransport(
            urlSession: URLSession(configuration: configuration),
            interceptorProvider: interceptorProvider,
            store: store,
            endpointURL: endpointURL
        )
        let client = ApolloClient(
            networkTransport: transport,
            store: store,
            defaultRequestConfiguration: RequestConfiguration(requestTimeout: requestTimeout)
        )
        self.init(apolloClient: client)
    }

    // MARK: - GraphQLClient

    public func fetch<Query: GraphQLQuery>(
        _ query: Query,
        cachePolicy: GraphQLCachePolicy
    ) async throws -> Query.Data
    where Query.ResponseFormat == SingleResponseFormat {
        let response: GraphQLResponse<Query>
        do {
            switch cachePolicy {
            case .cacheFirst:
                response = try await apolloClient.fetch(query: query, cachePolicy: .cacheFirst)
            case .networkFirst:
                response = try await apolloClient.fetch(query: query, cachePolicy: .networkFirst)
            case .networkOnly:
                response = try await apolloClient.fetch(query: query, cachePolicy: .networkOnly)
            case .cacheOnly:
                guard let cached = try await apolloClient.fetch(query: query, cachePolicy: .cacheOnly) else {
                    throw GraphQLClientError.cacheMiss
                }
                response = cached
            }
        } catch {
            throw mapError(error)
        }

        return try unwrap(response)
    }

    public func perform<Mutation: GraphQLMutation>(
        _ mutation: Mutation
    ) async throws -> Mutation.Data
    where Mutation.ResponseFormat == SingleResponseFormat {
        let response: GraphQLResponse<Mutation>
        do {
            response = try await apolloClient.perform(mutation: mutation)
        } catch {
            throw mapError(error)
        }

        return try unwrap(response)
    }

    public func clearCache() async throws {
        try await apolloClient.clearCache()
    }

    // MARK: - Helpers

    private func mapError(_ error: any Error) -> any Error {
        if error is CancellationError || error is GraphQLClientError || error is HTTPClientError {
            return error
        }

        if let urlError = error as? URLError {
            switch urlError.code {
            case .cancelled:
                return CancellationError()
            case .notConnectedToInternet, .networkConnectionLost:
                return HTTPClientError.noInternet
            case .timedOut:
                return HTTPClientError.timeout
            case .badURL, .unsupportedURL:
                return HTTPClientError.invalidURL
            case .badServerResponse, .cannotParseResponse:
                return HTTPClientError.invalidResponse
            case .userAuthenticationRequired:
                return HTTPClientError.authenticationRequired
            default:
                return HTTPClientError.network(urlError.localizedDescription)
            }
        }

        return GraphQLClientError.transport(error.localizedDescription)
    }

    private func unwrap<Operation: GraphQLOperation>(
        _ response: GraphQLResponse<Operation>
    ) throws -> Operation.Data {
        if let errors = response.errors, !errors.isEmpty {
            let mapped = errors.map { error in
                GraphQLOperationError(
                    message: error.message ?? "Unknown GraphQL error",
                    code: error.extensions?["code"] as? String
                )
            }
            throw GraphQLClientError.graphQL(errors: mapped)
        }

        guard let data = response.data else {
            throw GraphQLClientError.noData
        }

        return data
    }
}
