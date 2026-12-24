//
//  LiveAppContainer.swift
//  Learnly
//
//  Created by Kirill Pukhov on 15.12.2026.
//

import Foundation
import CoreModels
import Networking
import GraphQL
import GraphQLInterface
import Authentication
import AuthenticationInterface
import Auth
import AuthInterface
import Catalog
import CatalogInterface
import Profile
import ProfileInterface

final class LiveAppContainer: AppContainer {
    static let baseURL = URL(string: "https://learnly-backend-ydxa.onrender.com/")!

    let appTabAssembly: any AppTabAssembly
    let authAssembly: any AuthAssembly
    let catalogAssembly: any CatalogAssembly
    let profileAssembly: any ProfileAssembly

    let authSessionService: any AuthSessionService
    let graphQLClient: any GraphQLClient
    let courseRepository: any CourseRepository
    let profileRepository: any ProfileRepository

    let sessionExpiredStream: AsyncStream<Void>

    init() {
        let (sessionExpiredStream, sessionExpiredContinuation) = AsyncStream<Void>.makeStream()

        let publicClient = URLSessionHTTPClient()
        let publicAPIClient = LiveAPIClient(
            baseURL: LiveAppContainer.baseURL,
            publicClient: publicClient
        )
        let tokenStorage = KeychainAuthTokenStorage()
        let authenticatedClient = AuthenticatedHTTPClient(
            decoratee: publicClient,
            tokenStorage: tokenStorage,
            refreshClient: publicAPIClient,
            onSessionExpired: { sessionExpiredContinuation.yield() }
        )
        let apiClient = LiveAPIClient(
            baseURL: LiveAppContainer.baseURL,
            publicClient: publicClient,
            authenticatedClient: authenticatedClient
        )
        let authRepository = LiveAuthRepository(apiClient: apiClient, tokenStorage: tokenStorage)
        self.authSessionService = LiveAuthSessionService(repository: authRepository)
        self.graphQLClient = LiveGraphQLClient(
            endpointURL: LiveAppContainer.baseURL.appendingPathComponent("graphql")
        )
        self.courseRepository = LiveCourseRepository(apiClient: apiClient, graphQLClient: graphQLClient)
        self.profileRepository = LiveProfileRepository(apiClient: apiClient)
        self.sessionExpiredStream = sessionExpiredStream

        self.appTabAssembly = LiveAppTabAssembly()
        self.authAssembly = LiveAuthAssembly()
        self.catalogAssembly = LiveCatalogAssembly()
        self.profileAssembly = LiveProfileAssembly()
    }
}
