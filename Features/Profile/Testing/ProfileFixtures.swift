//
//  ProfileFixtures.swift
//  ProfileTesting
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import Foundation
import CoreModels

public enum ProfileFixtures {
    public static func user(
        id: UUID = UUID(uuidString: "00000000-0000-4000-8000-000000000003")!,
        email: String = "alice@learnly.test",
        name: String = "Alice",
        avatarURL: URL? = nil,
        isPasswordSet: Bool = true,
        isGitHubLinked: Bool = false,
        createdAt: Date? = Date(timeIntervalSince1970: 1_760_000_000)
    ) -> User {
        User(
            id: id,
            email: email,
            name: name,
            avatarURL: avatarURL,
            isPasswordSet: isPasswordSet,
            isGitHubLinked: isGitHubLinked,
            createdAt: createdAt
        )
    }

    public static let defaultUser = user()

    public static func continueWatching(
        lessonID: UUID = UUID(uuidString: "00000000-0000-4000-8000-000000001001")!,
        lessonTitle: String = "@State and @Binding",
        lessonPosition: Int = 3,
        durationSeconds: Int = 420,
        hlsURL: URL? = URL(string: "https://example.test/master.m3u8"),
        courseID: UUID = UUID(uuidString: "00000000-0000-4000-8000-000000000101")!,
        courseTitle: String = "SwiftUI Basics",
        coverURL: URL? = nil,
        positionSeconds: Int = 125,
        isCompleted: Bool = false,
        updatedAt: Date? = nil
    ) -> ContinueWatching {
        ContinueWatching(
            lessonID: lessonID,
            lessonTitle: lessonTitle,
            lessonPosition: lessonPosition,
            durationSeconds: durationSeconds,
            hlsURL: hlsURL,
            courseID: courseID,
            courseTitle: courseTitle,
            coverURL: coverURL,
            positionSeconds: positionSeconds,
            isCompleted: isCompleted,
            updatedAt: updatedAt
        )
    }

    public static let defaultContinueWatching = continueWatching()
}
