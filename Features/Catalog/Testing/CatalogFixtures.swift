//
//  CatalogFixtures.swift
//  CatalogTesting
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import Foundation
import CatalogInterface

public enum CatalogFixtures {
    public static func courseSummary(
        id: UUID = UUID(uuidString: "00000000-0000-4000-8000-000000000101")!,
        title: String = "SwiftUI Basics",
        description: String = "Build declarative iOS interfaces with SwiftUI.",
        category: CourseCategory = CourseCategory(rawValue: "iOS"),
        coverURL: URL? = nil,
        lessonsCount: Int = 8,
        totalDuration: Duration = .seconds(3600),
        createdAt: Date? = Date(timeIntervalSince1970: 1_760_000_000)
    ) -> CourseSummary {
        CourseSummary(
            id: id,
            title: title,
            description: description,
            category: category,
            coverURL: coverURL,
            lessonsCount: lessonsCount,
            totalDuration: totalDuration,
            createdAt: createdAt
        )
    }

    public static let defaultCourseSummaries: [CourseSummary] = [
        courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000101")!,
            title: "SwiftUI Basics",
            description: "Build declarative iOS interfaces with SwiftUI."
        ),
        courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000102")!,
            title: "Swift Concurrency",
            description: "Master async/await, actors, and structured concurrency."
        ),
        courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000103")!,
            title: "Modular Architecture with Tuist",
            description: "Structure scalable iOS apps using TMA and Tuist."
        )
    ]

    public static func lesson(
        id: UUID = UUID(uuidString: "00000000-0000-4000-8000-000000001001")!,
        courseID: UUID = UUID(uuidString: "00000000-0000-4000-8000-000000000101")!,
        title: String = "@State and @Binding",
        position: Int = 1,
        duration: Duration = .seconds(420),
        hlsURL: URL = URL(string: "https://example.test/master.m3u8")!,
        progress: Lesson.Progress? = nil
    ) -> Lesson {
        Lesson(
            id: id,
            courseID: courseID,
            title: title,
            position: position,
            duration: duration,
            hlsURL: hlsURL,
            progress: progress
        )
    }

    public static func courseDetails(
        id: UUID = UUID(uuidString: "00000000-0000-4000-8000-000000000101")!,
        title: String = "SwiftUI Basics",
        description: String = "Build declarative iOS interfaces with SwiftUI.",
        category: CourseCategory = CourseCategory(rawValue: "iOS"),
        coverURL: URL? = nil,
        createdAt: Date? = Date(timeIntervalSince1970: 1_760_000_000),
        lessons: [Lesson] = [lesson()]
    ) -> CourseDetails {
        CourseDetails(
            id: id,
            title: title,
            description: description,
            category: category,
            coverURL: coverURL,
            createdAt: createdAt,
            lessons: lessons
        )
    }

    public static let defaultCourseDetails = courseDetails()
}
