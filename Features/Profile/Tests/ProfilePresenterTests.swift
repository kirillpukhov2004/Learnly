//
//  ProfilePresenterTests.swift
//  ProfileTests
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import Foundation
import Testing
import UIKit
@testable import Profile
import ProfileInterface
import ProfileTesting
import CoreModels
import NetworkingInterface
import AuthenticationInterface
import AuthenticationTesting

@Suite
@MainActor
struct ProfilePresenterTests {
    @Test("loadIfNeeded fetches profile and continue watching in parallel")
    func loadIfNeededLoadsContent() async throws {
        let user = ProfileFixtures.user()
        let item = ProfileFixtures.continueWatching()
        let repository = MockProfileRepository(
            fetchProfileResult: .success(user),
            fetchContinueWatchingResult: .success([item])
        )
        let sut = makeSUT(profileRepository: repository)

        await sut.loadIfNeeded()

        #expect(sut.state == .loaded(ProfileContent(user: user, continueWatching: .loaded([item]))))
    }

    @Test("Initial load failure enters error state and reload recovers")
    func initialLoadFailureAndReload() async {
        let user = ProfileFixtures.user()
        let repository = MockProfileRepository(
            fetchProfileResult: .failure(HTTPClientError.noInternet),
            fetchContinueWatchingResult: .success([])
        )
        let sut = makeSUT(profileRepository: repository)

        await sut.loadIfNeeded()
        if case .error = sut.state {
            // Expected error state on initial load failure.
        } else {
            Issue.record("Expected error state, got \(sut.state)")
        }

        await repository.setFetchProfileResult(.success(user))
        await sut.reload()

        #expect(sut.state == .loaded(ProfileContent(user: user, continueWatching: .loaded([]))))
    }

    @Test("Continue watching failure keeps profile loaded and retryContinueWatching recovers")
    func continueWatchingFailureAndRetry() async {
        let user = ProfileFixtures.user()
        let item = ProfileFixtures.continueWatching()
        let repository = MockProfileRepository(
            fetchProfileResult: .success(user),
            fetchContinueWatchingResult: .failure(HTTPClientError.noInternet)
        )
        let sut = makeSUT(profileRepository: repository)

        await sut.loadIfNeeded()
        guard case .loaded(let content) = sut.state,
              case .error = content.continueWatching else {
            Issue.record("Expected loaded profile with continueWatching error, got \(sut.state)")
            return
        }
        #expect(content.user == user)

        await repository.setFetchContinueWatchingResult(.success([item]))
        await sut.retryContinueWatching()

        #expect(sut.state == .loaded(ProfileContent(user: user, continueWatching: .loaded([item]))))
    }

    @Test("authenticationRequired during initial load exits loading state and invalidates session")
    func authenticationRequiredInvalidatesSession() async {
        let repository = MockProfileRepository(
            fetchProfileResult: .failure(HTTPClientError.authenticationRequired),
            fetchContinueWatchingResult: .success([])
        )
        let authService = MockAuthSessionService()
        let sut = makeSUT(profileRepository: repository, authSessionService: authService)

        await sut.loadIfNeeded()

        if case .error = sut.state {
            // Expected error state instead of staying on skeleton.
        } else {
            Issue.record("Expected error state, got \(sut.state)")
        }
        #expect(await authService.invalidateSessionCallCount == 1)
    }

    @Test("Log out from error state presents confirmation and calls session service")
    func logOutFromErrorState() async {
        let repository = MockProfileRepository(
            fetchProfileResult: .failure(HTTPClientError.noInternet),
            fetchContinueWatchingResult: .success([])
        )
        let authService = MockAuthSessionService()
        let sut = makeSUT(profileRepository: repository, authSessionService: authService)

        await sut.loadIfNeeded()
        sut.didTapLogOut()
        #expect(sut.isLogOutConfirmationPresented == true)

        await sut.confirmLogOut()
        #expect(await authService.logOutCallCount == 1)
    }

    @Test("Refresh failure preserves loaded content and sets alertMessage")
    func refreshFailurePreservesContent() async {
        let user = ProfileFixtures.user()
        let item = ProfileFixtures.continueWatching()
        let repository = MockProfileRepository(
            fetchProfileResult: .success(user),
            fetchContinueWatchingResult: .success([item])
        )
        let sut = makeSUT(profileRepository: repository)
        await sut.loadIfNeeded()

        await repository.setFetchProfileResult(.failure(HTTPClientError.timeout))
        await sut.refresh()

        #expect(sut.state == .loaded(ProfileContent(user: user, continueWatching: .loaded([item]))))
        #expect(sut.alertMessage != nil)
    }

    @Test("Name validation enforces 1-50 chars and changed value")
    func nameValidationAndSave() async {
        let user = ProfileFixtures.user(name: "Alice")
        let updatedUser = ProfileFixtures.user(name: "Alice Updated")
        let repository = MockProfileRepository(
            fetchProfileResult: .success(user),
            fetchContinueWatchingResult: .success([]),
            updateNameResult: .success(updatedUser)
        )
        let sut = makeSUT(profileRepository: repository)
        await sut.loadIfNeeded()

        sut.presentEditName()
        #expect(sut.isEditNameSheetPresented == true)
        #expect(sut.canSaveName == false)

        sut.editedName = "   "
        #expect(sut.canSaveName == false)
        sut.editedName = String(repeating: "a", count: 51)
        #expect(sut.canSaveName == false)
        sut.editedName = "  Alice  "
        #expect(sut.canSaveName == false)
        sut.editedName = "Alice Updated"
        #expect(sut.canSaveName == true)

        await sut.saveName()
        #expect(sut.isEditNameSheetPresented == false)
        #expect(sut.currentUser?.name == "Alice Updated")
    }

    @Test("Name 400 error keeps sheet open with server reason")
    func nameErrorKeepsSheetOpen() async {
        let user = ProfileFixtures.user(name: "Alice")
        let repository = MockProfileRepository(
            fetchProfileResult: .success(user),
            fetchContinueWatchingResult: .success([]),
            updateNameResult: .failure(APIClientError.server(statusCode: 400, reason: "Invalid displayName"))
        )
        let sut = makeSUT(profileRepository: repository)
        await sut.loadIfNeeded()

        sut.presentEditName()
        sut.editedName = "New Name"
        await sut.saveName()

        #expect(sut.isEditNameSheetPresented == true)
        #expect(sut.editNameError == "Invalid displayName")
        #expect(sut.currentUser?.name == "Alice")
    }

    @Test("Avatar upload 413/415 and invalid data show format/size error; delete clears avatarURL")
    func avatarUploadErrorAndDelete() async throws {
        let avatarURL = URL(string: "https://example.test/files/avatars/a.jpg")!
        let user = ProfileFixtures.user(avatarURL: avatarURL)
        let clearedUser = ProfileFixtures.user(avatarURL: nil)
        let repository = MockProfileRepository(
            fetchProfileResult: .success(user),
            fetchContinueWatchingResult: .success([]),
            uploadAvatarResult: .failure(APIClientError.server(statusCode: 413, reason: "Payload Too Large")),
            deleteAvatarResult: .success(clearedUser)
        )
        let sut = makeSUT(profileRepository: repository)
        await sut.loadIfNeeded()

        await sut.didPickPhotoData(Data("not-an-image".utf8))
        #expect(sut.alertMessage == "Only JPEG and PNG images up to 2 MB are supported.")
        sut.dismissAlert()

        let pngData = try #require(Self.makeTinyPNGData())
        await sut.didPickPhotoData(pngData)
        #expect(sut.alertMessage == "Only JPEG and PNG images up to 2 MB are supported.")
        sut.dismissAlert()

        await sut.deleteAvatar()
        #expect(sut.currentUser?.avatarURL == nil)
    }

    @Test("Delete account failure keeps profile and shows alert; success calls session service")
    func deleteAccountFailureAndSuccess() async {
        let user = ProfileFixtures.user()
        let repository = MockProfileRepository(
            fetchProfileResult: .success(user),
            fetchContinueWatchingResult: .success([])
        )
        let authService = MockAuthSessionService(
            deleteAccountError: HTTPClientError.noInternet
        )
        let sut = makeSUT(profileRepository: repository, authSessionService: authService)
        await sut.loadIfNeeded()

        await sut.confirmDeleteAccount()
        #expect(sut.isDeletingAccount == false)
        #expect(sut.alertMessage?.contains("Could not delete your account.") == true)
        #expect(await authService.deleteAccountCallCount == 1)

        sut.dismissAlert()
        await authService.setDeleteAccountError(nil)
        await sut.confirmDeleteAccount()
        #expect(sut.alertMessage == nil)
        #expect(await authService.deleteAccountCallCount == 2)
    }
}

private extension ProfilePresenterTests {
    func makeSUT(
        profileRepository: MockProfileRepository,
        authSessionService: MockAuthSessionService = MockAuthSessionService(),
        externalRouter: MockProfileExternalRouter = MockProfileExternalRouter()
    ) -> ProfilePresenter {
        let interactor = ProfileInteractor(
            profileRepository: profileRepository,
            authSessionService: authSessionService,
            avatarImageProcessor: LiveAvatarImageProcessor()
        )
        let router = ProfileRouter(externalRouter: externalRouter)
        return ProfilePresenter(interactor: interactor, router: router)
    }

    static func makeTinyPNGData() -> Data? {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4), format: format)
        let image = renderer.image { context in
            UIColor.systemBlue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        }
        return image.pngData()
    }
}
