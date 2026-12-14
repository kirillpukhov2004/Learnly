import SwiftUI

@main
struct LearnlyApp: App {
    // MARK: - Dependencies

    private let container: AppContainer = {
        let (sessionExpiredStream, sessionExpiredContinuation) = AsyncStream<Void>.makeStream()

        let publicClient = URLSessionHTTPClient()
        let tokenStorage = KeychainAuthTokenStorage()
        let authenticatedClient = AuthenticatedHTTPClient(
            decoratee: publicClient,
            tokenStorage: tokenStorage
        ) { refreshToken in
            try await Self.refreshTokens(
                refreshToken: refreshToken,
                baseURL: APIConfiguration.baseURL,
                client: publicClient,
                onSessionExpired: { sessionExpiredContinuation.yield() }
            )
        }
        let apiClient = APIClient(publicClient: publicClient, authenticatedClient: authenticatedClient)
        let authRepository = AuthRepository(apiClient: apiClient, tokenStorage: tokenStorage)
        let authSessionService = AuthSessionService(repository: authRepository)
        let courseRepository = CourseRepository(apiClient: apiClient)
        let profileRepository = ProfileRepository(apiClient: apiClient)

        return AppContainer(
            authSessionService: authSessionService,
            courseRepository: courseRepository,
            profileRepository: profileRepository,
            sessionExpiredStream: sessionExpiredStream
        )
    }()

    // MARK: - Scene

    var body: some Scene {
        WindowGroup {
            AuthGateAssembly.build(container: container)
                .task {
                    for await _ in container.sessionExpiredStream {
                        await container.authSessionService.invalidateSession()
                    }
                }
        }
    }
}

// MARK: - Token Refresh

extension LearnlyApp {
    static func refreshTokens(
        refreshToken: String,
        baseURL: URL,
        client: any HTTPClient,
        onSessionExpired: @Sendable () -> Void
    ) async throws -> AuthTokens {
        let endpoint = AuthEndpoint.refresh(RefreshTokenRequestDTO(refreshToken: refreshToken))
        let request = try endpoint.asURLRequest(baseURL: baseURL)
        let (data, response) = try await client.data(request)

        if response.statusCode == 401 {
            onSessionExpired()
            throw HTTPClientError.authenticationRequired
        }

        guard (200..<300).contains(response.statusCode) else {
            let reason = (try? JSONDecoder().decode(APIErrorDTO.self, from: data))?.reason
            ?? HTTPURLResponse.localizedString(forStatusCode: response.statusCode)
            throw APIClientError.server(statusCode: response.statusCode, reason: reason)
        }

        let dto = try JSONDecoder().decode(AuthResponseDTO.self, from: data)
        return AuthTokens(
            accessToken: dto.accessToken,
            refreshToken: dto.refreshToken,
            expiresAt: dto.expiresAt
        )
    }
}
