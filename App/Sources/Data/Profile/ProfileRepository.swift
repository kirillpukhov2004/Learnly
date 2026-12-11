//
//  ProfileRepository.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import Foundation

// MARK: - Protocol

public protocol ProfileRepositoring: Sendable {
    func fetchProfile() async throws -> User
    func fetchContinueWatching() async throws -> [ContinueWatching]
    func updateName(_ name: String) async throws -> User
    func uploadAvatar(data: Data, filename: String, mimeType: String) -> UploadTask<User>
    func deleteAvatar() async throws -> User
}

// MARK: - ProfileRepository

public final class ProfileRepository: ProfileRepositoring {
    private let apiClient: any APIClientProtocol

    // MARK: - Lifecycle

    public init(apiClient: any APIClientProtocol) {
        self.apiClient = apiClient
    }

    // MARK: - Profile

    public func fetchProfile() async throws -> User {
        let dto: UserDTO = try await apiClient.data(ProfileEndpoint.profile)
        return try dto.toDomain(baseURL: apiClient.baseURL)
    }

    public func fetchContinueWatching() async throws -> [ContinueWatching] {
        let dtos: [ContinueWatchingDTO] = try await apiClient.data(ProfileEndpoint.progress)
        return try dtos.map { try $0.toDomain(baseURL: apiClient.baseURL) }
    }

    public func updateName(_ name: String) async throws -> User {
        let dto: UserDTO = try await apiClient.data(
            ProfileEndpoint.changeName(ChangeNameRequestDTO(displayName: name))
        )
        return try dto.toDomain(baseURL: apiClient.baseURL)
    }

    // MARK: - Avatar

    public func uploadAvatar(data: Data, filename: String, mimeType: String) -> UploadTask<User> {
        let dtoTask: UploadTask<UserDTO> = apiClient.upload(
            ProfileEndpoint.uploadAvatar(data: data, filename: filename, mimeType: mimeType)
        )
        let userTask = Task<User, any Error> {
            let dto = try await withTaskCancellationHandler {
                try await dtoTask.value
            } onCancel: {
                dtoTask.cancel()
            }
            return try dto.toDomain(baseURL: apiClient.baseURL)
        }
        return UploadTask(progress: dtoTask.progressStream, task: userTask)
    }

    public func deleteAvatar() async throws -> User {
        let dto: UserDTO = try await apiClient.data(ProfileEndpoint.deleteAvatar)
        return try dto.toDomain(baseURL: apiClient.baseURL)
    }
}
