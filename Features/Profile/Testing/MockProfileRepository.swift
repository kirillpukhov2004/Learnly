//
//  MockProfileRepository.swift
//  ProfileTesting
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import Foundation
import CoreModels
import NetworkingInterface
import ProfileInterface

public actor MockProfileRepository: ProfileRepository {
    private var fetchProfileResult: Result<User, any Error>
    private var fetchContinueWatchingResult: Result<[ContinueWatching], any Error>
    private var updateNameResult: Result<User, any Error>
    private var uploadAvatarResult: Result<User, any Error>
    private var deleteAvatarResult: Result<User, any Error>

    public init(
        fetchProfileResult: Result<User, any Error> = .success(ProfileFixtures.defaultUser),
        fetchContinueWatchingResult: Result<[ContinueWatching], any Error> = .success(
            [ProfileFixtures.defaultContinueWatching]
        ),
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

    public func setFetchProfileResult(_ result: Result<User, any Error>) {
        fetchProfileResult = result
    }

    public func setFetchContinueWatchingResult(_ result: Result<[ContinueWatching], any Error>) {
        fetchContinueWatchingResult = result
    }

    public func setUpdateNameResult(_ result: Result<User, any Error>) {
        updateNameResult = result
    }

    public func setUploadAvatarResult(_ result: Result<User, any Error>) {
        uploadAvatarResult = result
    }

    public func setDeleteAvatarResult(_ result: Result<User, any Error>) {
        deleteAvatarResult = result
    }

    public func fetchProfile() async throws -> User {
        try fetchProfileResult.get()
    }

    public func fetchContinueWatching() async throws -> [ContinueWatching] {
        try fetchContinueWatchingResult.get()
    }

    public func updateName(_ name: String) async throws -> User {
        try updateNameResult.get()
    }

    public nonisolated func uploadAvatar(data: Data, filename: String, mimeType: String) -> UploadTask<User> {
        let (stream, continuation) = AsyncStream<UploadProgress>.makeStream()
        let task = Task<User, any Error> {
            defer { continuation.finish() }
            return try await self.resolveUploadAvatar()
        }
        return UploadTask(progress: stream, task: task)
    }

    public func deleteAvatar() async throws -> User {
        try deleteAvatarResult.get()
    }

    private func resolveUploadAvatar() throws -> User {
        try uploadAvatarResult.get()
    }
}
