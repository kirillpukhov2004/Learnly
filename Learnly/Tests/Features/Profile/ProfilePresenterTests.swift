//
//  ProfilePresenterTests.swift
//  LearnlyTests
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import Foundation
import Testing
import UIKit
@testable import Learnly

@Suite
@MainActor
struct ProfilePresenterTests {
    @Test("loadIfNeeded fetches profile and continue watching in parallel")
    func loadIfNeededLoadsContent() async throws {
        let user = Self.makeUser()
        let item = Self.makeContinueWatching()
        let repository = MockProfileRepository(
            fetchProfileResult: .success(user),
            fetchContinueWatchingResult: .success([item])
        )
        let sut = makeSUT(profileRepository: repository)

        await sut.loadIfNeeded()

        #expect(sut.state == .loaded(ProfileContent(user: user, continueWatching: [item])))
    }

    @Test("Initial load failure enters error state and reload recovers")
    func initialLoadFailureAndReload() async {
        let user = Self.makeUser()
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

        #expect(sut.state == .loaded(ProfileContent(user: user, continueWatching: [])))
    }

    @Test("Refresh failure preserves loaded content and sets alertMessage")
    func refreshFailurePreservesContent() async {
        let user = Self.makeUser()
        let item = Self.makeContinueWatching()
        let repository = MockProfileRepository(
            fetchProfileResult: .success(user),
            fetchContinueWatchingResult: .success([item])
        )
        let sut = makeSUT(profileRepository: repository)
        await sut.loadIfNeeded()

        await repository.setFetchProfileResult(.failure(HTTPClientError.timeout))
        await sut.refresh()

        #expect(sut.state == .loaded(ProfileContent(user: user, continueWatching: [item])))
        #expect(sut.alertMessage != nil)
    }

    @Test("Name validation enforces 1-50 chars and changed value")
    func nameValidationAndSave() async {
        let user = Self.makeUser(name: "Alice")
        let updatedUser = Self.makeUser(name: "Alice Updated")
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
        let user = Self.makeUser(name: "Alice")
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
        let user = Self.makeUser(avatarURL: avatarURL)
        let clearedUser = Self.makeUser(avatarURL: nil)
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
        let user = Self.makeUser()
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
        authSessionService: MockAuthSessionService = MockAuthSessionService()
    ) -> ProfilePresenter {
        let interactor = ProfileInteractor(
            profileRepository: profileRepository,
            authSessionService: authSessionService
        )
        let router = ProfileRouter(tabRouter: MainTabRouter())
        return ProfilePresenter(interactor: interactor, router: router)
    }

    static func makeUser(
        name: String = "Alice",
        avatarURL: URL? = nil
    ) -> User {
        User(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000003")!,
            email: "alice@learnly.test",
            name: name,
            avatarURL: avatarURL,
            isPasswordSet: true,
            isGitHubLinked: false,
            createdAt: Date(timeIntervalSince1970: 1_760_000_000)
        )
    }

    static func makeContinueWatching() -> ContinueWatching {
        ContinueWatching(
            lessonID: UUID(uuidString: "00000000-0000-4000-8000-000000001001")!,
            lessonTitle: "@State and @Binding",
            lessonPosition: 3,
            durationSeconds: 420,
            hlsURL: URL(string: "https://example.test/master.m3u8"),
            courseID: UUID(uuidString: "00000000-0000-4000-8000-000000000101")!,
            courseTitle: "SwiftUI Basics",
            coverURL: nil,
            positionSeconds: 125,
            isCompleted: false
        )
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

private actor MockProfileRepository: ProfileRepositoring {
    private var fetchProfileResult: Result<User, any Error>
    private var fetchContinueWatchingResult: Result<[ContinueWatching], any Error>
    private var updateNameResult: Result<User, any Error>
    private var uploadAvatarResult: Result<User, any Error>
    private var deleteAvatarResult: Result<User, any Error>

    init(
        fetchProfileResult: Result<User, any Error>,
        fetchContinueWatchingResult: Result<[ContinueWatching], any Error>,
        updateNameResult: Result<User, any Error> = .failure(HTTPClientError.invalidResponse),
        uploadAvatarResult: Result<User, any Error> = .failure(HTTPClientError.invalidResponse),
        deleteAvatarResult: Result<User, any Error> = .failure(HTTPClientError.invalidResponse)
    ) {
        self.fetchProfileResult = fetchProfileResult
        self.fetchContinueWatchingResult = fetchContinueWatchingResult
        self.updateNameResult = updateNameResult
        self.uploadAvatarResult = uploadAvatarResult
        self.deleteAvatarResult = deleteAvatarResult
    }

    func setFetchProfileResult(_ result: Result<User, any Error>) {
        fetchProfileResult = result
    }

    func fetchProfile() async throws -> User {
        try fetchProfileResult.get()
    }

    func fetchContinueWatching() async throws -> [ContinueWatching] {
        try fetchContinueWatchingResult.get()
    }

    func updateName(_ name: String) async throws -> User {
        try updateNameResult.get()
    }

    nonisolated func uploadAvatar(data: Data, filename: String, mimeType: String) -> UploadTask<User> {
        let (stream, continuation) = AsyncStream<UploadProgress>.makeStream()
        let task = Task<User, any Error> {
            defer { continuation.finish() }
            return try await self.resolveUploadAvatar()
        }
        return UploadTask(progress: stream, task: task)
    }

    func deleteAvatar() async throws -> User {
        try deleteAvatarResult.get()
    }

    private func resolveUploadAvatar() throws -> User {
        try uploadAvatarResult.get()
    }
}
