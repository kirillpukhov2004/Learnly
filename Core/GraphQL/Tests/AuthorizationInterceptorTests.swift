//
//  AuthorizationInterceptorTests.swift
//  GraphQLTests
//

import Foundation
import Testing
import Apollo
import GraphQL
import GraphQLAPI
import GraphQLInterface

@Suite
struct AuthorizationInterceptorTests {
    private let endpointURL = URL(string: "https://example.test/graphql")!

    @Test("Attaches Bearer token header on a successful request")
    func attachesBearerTokenHeader() async throws {
        let provider = StubAuthTokenProvider(token: "access-1")
        let profileJSON = """
        {"data":{"profile":{"__typename":"Profile","id":"user-1","displayName":"Alice","avatarUrl":null}}}
        """
        let session = StubApolloURLSession { _ in
            (200, Data(profileJSON.utf8))
        }
        let client = makeClient(provider: provider, session: session)

        let data = try await client.fetch(ProfileQuery(id: "user-1"), cachePolicy: .networkOnly)

        let requests = await session.requests
        #expect(requests.count == 1)
        #expect(requests[0].value(forHTTPHeaderField: "Authorization") == "Bearer access-1")
        #expect(data.profile?.id == "user-1")
        #expect(await provider.refreshCallCount == 0)
    }

    @Test("Refreshes token and retries once on HTTP 401")
    func refreshesAndRetriesOn401() async throws {
        let provider = StubAuthTokenProvider(token: "stale-token", refreshedToken: "fresh-token")
        let profileJSON = """
        {"data":{"profile":{"__typename":"Profile","id":"user-1","displayName":"Alice","avatarUrl":null}}}
        """
        let session = StubApolloURLSession { attempt in
            if attempt == 1 {
                return (401, Data(#"{"errors":[{"message":"Unauthorized"}]}"#.utf8))
            }
            return (200, Data(profileJSON.utf8))
        }
        let client = makeClient(provider: provider, session: session)

        let data = try await client.fetch(ProfileQuery(id: "user-1"), cachePolicy: .networkOnly)

        let requests = await session.requests
        #expect(requests.count == 2)
        #expect(requests[0].value(forHTTPHeaderField: "Authorization") == "Bearer stale-token")
        #expect(requests[1].value(forHTTPHeaderField: "Authorization") == "Bearer fresh-token")
        #expect(await provider.receivedStaleTokens == ["stale-token"])
        #expect(data.profile?.id == "user-1")
    }

    @Test("Propagates error when token provider throws and skips network call")
    func propagatesTokenErrorWithoutCallingNetwork() async throws {
        enum TestError: Error, Equatable {
            case authRequired
        }

        let provider = StubAuthTokenProvider(validTokenError: TestError.authRequired)
        let session = StubApolloURLSession { _ in
            (200, Data())
        }
        let client = makeClient(provider: provider, session: session)

        await #expect(throws: GraphQLClientError.self) {
            _ = try await client.fetch(ProfileQuery(id: "user-1"), cachePolicy: .networkOnly)
        }

        #expect(await session.requests.isEmpty)
    }

    @Test("AuthorizedInterceptorProvider puts AuthorizationInterceptor before ResponseCodeInterceptor")
    func providerOrdersAuthorizationBeforeResponseCode() {
        let provider = AuthorizedInterceptorProvider(tokenProvider: StubAuthTokenProvider(token: "token"))
        let interceptors = provider.httpInterceptors(for: ProfileQuery(id: "user-1"))

        #expect(interceptors.count == 2)
        #expect(interceptors[0] is AuthorizationInterceptor)
        #expect(interceptors[1] is ResponseCodeInterceptor)
    }

    private func makeClient(
        provider: StubAuthTokenProvider,
        session: StubApolloURLSession
    ) -> LiveGraphQLClient {
        let store = ApolloStore(cache: InMemoryNormalizedCache())
        let transport = RequestChainNetworkTransport(
            urlSession: session,
            interceptorProvider: AuthorizedInterceptorProvider(tokenProvider: provider),
            store: store,
            endpointURL: endpointURL
        )
        return LiveGraphQLClient(apolloClient: ApolloClient(networkTransport: transport, store: store))
    }
}

// MARK: - Helpers

private actor StubAuthTokenProvider: GraphQLAuthTokenProvider {
    private var token: String
    private let refreshedToken: String
    private let validTokenError: (any Error)?
    private(set) var receivedStaleTokens: [String] = []

    var refreshCallCount: Int {
        receivedStaleTokens.count
    }

    init(
        token: String = "token",
        refreshedToken: String = "refreshed-token",
        validTokenError: (any Error)? = nil
    ) {
        self.token = token
        self.refreshedToken = refreshedToken
        self.validTokenError = validTokenError
    }

    func validAccessToken() async throws -> String {
        if let validTokenError {
            throw validTokenError
        }
        return token
    }

    func refreshAccessToken(afterUnauthorizedToken staleToken: String) async throws -> String {
        receivedStaleTokens.append(staleToken)
        token = refreshedToken
        return refreshedToken
    }
}

private actor StubApolloURLSession: ApolloURLSession {
    private let handler: @Sendable (Int) -> (Int, Data)
    private(set) var requests: [URLRequest] = []

    init(handler: @escaping @Sendable (Int) -> (Int, Data)) {
        self.handler = handler
    }

    func chunks(for request: URLRequest) async throws -> (any AsyncChunkSequence, URLResponse) {
        requests.append(request)
        let (statusCode, body) = handler(requests.count)
        let url = request.url ?? URL(string: "https://example.test/graphql")!
        let response = HTTPURLResponse(
            url: url,
            statusCode: statusCode,
            httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": "application/json"]
        )!
        return (SingleChunkSequence(data: body), response)
    }
}

private struct SingleChunkSequence: AsyncChunkSequence {
    let data: Data

    func makeAsyncIterator() -> AsyncIterator {
        AsyncIterator(data: data)
    }

    struct AsyncIterator: AsyncIteratorProtocol {
        var data: Data?

        mutating func next() async throws -> Data? {
            defer { data = nil }
            return data
        }
    }
}
