//
//  UserDTO.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

public struct UserDTO: Decodable, Sendable {
    public let id: String
    public let email: String
    public let displayName: String
    public let avatarUrl: String?
    public let hasPassword: Bool
    public let githubLinked: Bool
    public let createdAt: String?
}

// MARK: - Domain Mapping

extension UserDTO {
    public func toDomain(baseURL: URL) throws -> User {
        guard let id = UUID(uuidString: id) else {
            throw DTOMappingError.invalidData(key: "id", value: id)
        }

        return User(
            id: id,
            email: email,
            name: displayName,
            avatarURL: APIURLResolver.optionalURL(avatarUrl, baseURL: baseURL),
            isPasswordSet: hasPassword,
            isGitHubLinked: githubLinked,
            createdAt: ISO8601DateParser.optionalDate(createdAt)
        )
    }
}
