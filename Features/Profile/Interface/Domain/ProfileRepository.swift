//
//  ProfileRepository.swift
//  ProfileInterface
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import Foundation
import CoreModels
import NetworkingInterface

public protocol ProfileRepository: Sendable {
    func fetchProfile() async throws -> User
    func fetchContinueWatching() async throws -> [ContinueWatching]
    func updateName(_ name: String) async throws -> User
    func uploadAvatar(data: Data, filename: String, mimeType: String) -> UploadTask<User>
    func deleteAvatar() async throws -> User
}
