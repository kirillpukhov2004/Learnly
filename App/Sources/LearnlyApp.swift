import SwiftUI

@main
struct LearnlyApp: App {
    private let container: any AppContainer = LiveAppContainer()

    var body: some Scene {
        WindowGroup {
            AuthGateAssembly.build(container: container)
                .task {
                    for await _ in container.sessionExpiredStream {
                        await container.authSessionService.invalidateSession()
                    }
                }
                .task {
                    let stream = await container.authSessionService.stateStream()
                    for await state in stream {
                        if case .unauthenticated = state {
                            try? await container.graphQLClient.clearCache()
                        }
                    }
                }
        }
    }
}
