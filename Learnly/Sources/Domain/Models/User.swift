//
//  User.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

public struct User: Equatable, Codable, Sendable {
    public var id: UUID
    public var email: String
    public var name: String
    public var avatarURL: URL?
    public var isPasswordSet: Bool
    public var isGitHubLinked: Bool
    public var createdAt: Date?

    public init(
        id: UUID,
        email: String,
        name: String,
        avatarURL: URL? = nil,
        isPasswordSet: Bool,
        isGitHubLinked: Bool,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.email = email
        self.name = name
        self.avatarURL = avatarURL
        self.isPasswordSet = isPasswordSet
        self.isGitHubLinked = isGitHubLinked
        self.createdAt = createdAt
    }
}
