//
//  AuthorizedInterceptorProvider.swift
//  GraphQL
//

import Apollo
import ApolloAPI
import GraphQLInterface

public final class AuthorizedInterceptorProvider: InterceptorProvider {
    private let tokenProvider: any GraphQLAuthTokenProvider

    public init(tokenProvider: any GraphQLAuthTokenProvider) {
        self.tokenProvider = tokenProvider
    }

    public func httpInterceptors<Operation: GraphQLOperation>(
        for operation: Operation
    ) -> [any HTTPInterceptor] {
        [
            AuthorizationInterceptor(tokenProvider: tokenProvider),
            ResponseCodeInterceptor()
        ]
    }
}
