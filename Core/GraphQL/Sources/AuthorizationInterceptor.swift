//
//  AuthorizationInterceptor.swift
//  GraphQL
//

import Foundation
import Apollo
import GraphQLInterface

public struct AuthorizationInterceptor: HTTPInterceptor {
    private let tokenProvider: any GraphQLAuthTokenProvider

    public init(tokenProvider: any GraphQLAuthTokenProvider) {
        self.tokenProvider = tokenProvider
    }

    public func intercept(
        request: URLRequest,
        next: NextHTTPInterceptorFunction
    ) async throws -> HTTPResponse {
        let accessToken = try await tokenProvider.validAccessToken()
        var authenticatedRequest = request
        authenticatedRequest.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")

        let httpResponse = try await next(authenticatedRequest)
        if httpResponse.response.statusCode == 401 {
            let newToken = try await tokenProvider.refreshAccessToken(afterUnauthorizedToken: accessToken)
            authenticatedRequest.setValue("Bearer \(newToken)", forHTTPHeaderField: "Authorization")
            return try await next(authenticatedRequest)
        }

        return httpResponse
    }
}
