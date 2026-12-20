//
//  ProfileInteractor.swift
//  Learnly
//
//  Created by Kirill Pukhov on 07.12.2026.
//

import Foundation
import CoreModels
import NetworkingInterface
import ProfileInterface
import AuthenticationInterface

struct ProfileLoadResult: Sendable {
    let user: User
    let continueWatchingResult: Result<[ContinueWatching], any Error>
}

final class ProfileInteractor: Sendable {
    private let profileRepository: any ProfileRepository
    private let authSessionService: any AuthSessionService
    private let avatarImageProcessor: any AvatarImageProcessor

    init(
        profileRepository: any ProfileRepository,
        authSessionService: any AuthSessionService,
        avatarImageProcessor: any AvatarImageProcessor
    ) {
        self.profileRepository = profileRepository
        self.authSessionService = authSessionService
        self.avatarImageProcessor = avatarImageProcessor
    }

    func loadProfileData() async throws -> ProfileLoadResult {
        async let user = profileRepository.fetchProfile()
        async let continueWatchingResult = fetchContinueWatchingResult()
        let loadedUser = try await user
        let loadedContinueWatching = await continueWatchingResult
        if case .failure(let error) = loadedContinueWatching, error is CancellationError {
            throw error
        }
        return ProfileLoadResult(
            user: loadedUser,
            continueWatchingResult: loadedContinueWatching
        )
    }

    func fetchContinueWatchingResult() async -> Result<[ContinueWatching], any Error> {
        do {
            return .success(try await profileRepository.fetchContinueWatching())
        } catch {
            return .failure(error)
        }
    }

    func updateName(_ name: String) async throws -> User {
        try await profileRepository.updateName(name)
    }

    func prepareAndUploadAvatar(rawData: Data) async throws -> UploadTask<User> {
        let processor = avatarImageProcessor
        let jpegData = try await Task.detached(priority: .userInitiated) {
            try processor.prepareJPEGData(from: rawData)
        }.value

        return profileRepository.uploadAvatar(
            data: jpegData,
            filename: "avatar.jpg",
            mimeType: "image/jpeg"
        )
    }

    func deleteAvatar() async throws -> User {
        try await profileRepository.deleteAvatar()
    }

    // MARK: - Account Management

    func logOut() async throws {
        try await authSessionService.logOut()
    }

    func deleteAccount() async throws {
        try await authSessionService.deleteAccount()
    }

    func invalidateSession() async {
        await authSessionService.invalidateSession()
    }
}
