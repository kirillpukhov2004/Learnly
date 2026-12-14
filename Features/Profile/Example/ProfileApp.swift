//
//  ProfileApp.swift
//  ProfileExample
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import SwiftUI
import Observation
import CoreModels
import Profile
import ProfileInterface
import ProfileTesting
import AuthenticationInterface
import AuthenticationTesting

@MainActor
@Observable
final class ExampleProfileExternalRouter: ProfileExternalRouter {
    var lastEvent: String?

    func openCatalog() {
        lastEvent = "Opened Catalog"
    }

    func openLessonPlayer(for item: ContinueWatching) {
        lastEvent = "Opened Lesson: \(item.lessonTitle)"
    }
}

@main
struct ProfileApp: App {
    @State private var externalRouter = ExampleProfileExternalRouter()

    private let assembly: any ProfileAssembly = LiveProfileAssembly()
    private let profileRepository: any ProfileRepository = MockProfileRepository(
        fetchProfileResult: .success(ProfileFixtures.defaultUser),
        fetchContinueWatchingResult: .success([ProfileFixtures.defaultContinueWatching]),
        updateNameResult: .success(ProfileFixtures.user(name: "Updated User")),
        deleteAvatarResult: .success(ProfileFixtures.user(avatarURL: nil))
    )
    private let authSessionService: any AuthSessionService = MockAuthSessionService()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                assembly.build(
                    externalRouter: externalRouter,
                    profileRepository: profileRepository,
                    authSessionService: authSessionService
                )
            }
            .alert(
                "Router Event",
                isPresented: Binding(
                    get: { externalRouter.lastEvent != nil },
                    set: { if !$0 { externalRouter.lastEvent = nil } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(externalRouter.lastEvent ?? "")
            }
        }
    }
}
