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
    func toDomain(baseURL: URL = APIConfiguration.baseURL) throws -> User {
        guard let id = UUID(uuidString: id) else {
            throw DTOMappingError.invalidData(key: "id", value: id)
        }

        let parsedCreatedAt: Date?
        if let createdAt {
            guard let date = ISO8601DateParser.parse(createdAt) else {
                throw DTOMappingError.invalidData(key: "createdAt", value: createdAt)
            }
            parsedCreatedAt = date
        } else {
            parsedCreatedAt = nil
        }

        return User(
            id: id,
            email: email,
            name: displayName,
            avatarURL: APIURLResolver.resolve(avatarUrl, baseURL: baseURL),
            isPasswordSet: hasPassword,
            isGitHubLinked: githubLinked,
            createdAt: parsedCreatedAt
        )
    }
}
