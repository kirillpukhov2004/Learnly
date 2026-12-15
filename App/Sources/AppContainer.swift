//
//  AppContainer.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import Foundation
import CoreModels
import Networking
import NetworkingInterface
import Authentication
import AuthenticationInterface
import Auth
import AuthInterface
import Catalog
import CatalogInterface
import Profile
import ProfileInterface

@MainActor
protocol AppContainer: AnyObject {
    var appTabAssembly: any AppTabAssembly { get }
    var authAssembly: any AuthAssembly { get }
    var catalogAssembly: any CatalogAssembly { get }
    var profileAssembly: any ProfileAssembly { get }

    var authSessionService: any AuthSessionService { get }
    var courseRepository: any CourseRepository { get }
    var profileRepository: any ProfileRepository { get }

    var sessionExpiredStream: AsyncStream<Void> { get }
}

final class LiveAppContainer: AppContainer {
    static let baseURL = URL(string: "https://learnly-backend-ydxa.onrender.com/")!

    let appTabAssembly: any AppTabAssembly
    let authAssembly: any AuthAssembly
    let catalogAssembly: any CatalogAssembly
    let profileAssembly: any ProfileAssembly

    let authSessionService: any AuthSessionService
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
        self.courseRepository = LiveCourseRepository(apiClient: apiClient)
        self.profileRepository = LiveProfileRepository(apiClient: apiClient)
        self.sessionExpiredStream = sessionExpiredStream

        self.appTabAssembly = LiveAppTabAssembly()
        self.authAssembly = LiveAuthAssembly()
        self.catalogAssembly = LiveCatalogAssembly()
        self.profileAssembly = LiveProfileAssembly()
    }
}
