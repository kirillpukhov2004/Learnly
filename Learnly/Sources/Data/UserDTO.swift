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

extension UserDTO {
    func toDomain() throws -> User {
        guard let id = UUID(uuidString: id) else {
            throw DTOMappingError.invalidData(key: "id", value: id)
        }

        let parsedCreatedAt: Date?
        if let createdAt {
            guard let date = Self.parseISO8601Date(createdAt) else {
                throw DTOMappingError.invalidData(key: "createdAt", value: createdAt)
            }
            parsedCreatedAt = date
        } else {
            parsedCreatedAt = nil
        }

        return User(
            id: id,
            email: email,
            displayName: displayName,
            avatarURL: avatarUrl.flatMap(URL.init(string:)),
            isPasswordSet: hasPassword,
            isGitHubLinked: githubLinked,
            createdAt: parsedCreatedAt
        )
    }

    private static func parseISO8601Date(_ string: String) -> Date? {
        let withFractional = ISO8601DateFormatter()
        withFractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = withFractional.date(from: string) {
            return date
        }

        let standard = ISO8601DateFormatter()
        standard.formatOptions = [.withInternetDateTime]
        return standard.date(from: string)
    }
}
