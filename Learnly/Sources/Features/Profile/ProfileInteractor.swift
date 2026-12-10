//
//  ProfileInteractor.swift
//  Learnly
//
//  Created by Kirill Pukhov on 07.12.2026.
//

import Foundation

final class ProfileInteractor: Sendable {
    private let profileRepository: any ProfileRepositoring
    private let authSessionService: any AuthSessionServicing
    private let avatarImageProcessor: any AvatarImageProcessing

    // MARK: - Lifecycle

    init(
        profileRepository: any ProfileRepositoring,
        authSessionService: any AuthSessionServicing,
        avatarImageProcessor: any AvatarImageProcessing = AvatarImageProcessor()
    ) {
        self.profileRepository = profileRepository
        self.authSessionService = authSessionService
        self.avatarImageProcessor = avatarImageProcessor
    }

    // MARK: - Profile Data

    func loadProfileData() async throws -> (User, [ContinueWatching]) {
        async let user = profileRepository.fetchProfile()
        async let continueWatching = profileRepository.fetchContinueWatching()
        return try await (user, continueWatching)
    }

    func updateName(_ name: String) async throws -> User {
        try await profileRepository.updateName(name)
    }

    // MARK: - Avatar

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
}
