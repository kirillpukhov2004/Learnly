//
//  User.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

public struct User: Codable, Sendable {
    public var id: UUID
    public var email: String
    public var displayName: String
    public var avatarURL: URL?
    public var isPasswordSet: Bool
    public var isGitHubLinked: Bool
    public var createdAt: Date?

    public init(
        id: UUID,
        email: String,
        displayName: String,
        avatarURL: URL? = nil,
        isPasswordSet: Bool,
        isGitHubLinked: Bool,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.avatarURL = avatarURL
        self.isPasswordSet = isPasswordSet
        self.isGitHubLinked = isGitHubLinked
        self.createdAt = createdAt
    }
}
