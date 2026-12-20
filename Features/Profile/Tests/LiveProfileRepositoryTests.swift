//
//  LiveProfileRepositoryTests.swift
//  ProfileTests
//
//  Created by Kirill Pukhov on 18.12.2026.
//

import Foundation
import Testing
@testable import Profile
import NetworkingTesting

@Suite
struct LiveProfileRepositoryTests {
    @Test("fetchContinueWatching skips malformed items via compactMap and returns valid items")
    func fetchContinueWatchingSkipsMalformedItems() async throws {
        let validLessonID = "00000000-0000-4000-8000-000000000010"
        let validCourseID = "00000000-0000-4000-8000-000000000020"
        let payload = Self.continueWatchingPayload(
            validLessonID: validLessonID,
            validCourseID: validCourseID
        )

        let apiClient = MockAPIClient { _ in payload }
        let sut = LiveProfileRepository(apiClient: apiClient)

        let items = try await sut.fetchContinueWatching()

        #expect(items.count == 1)
        let item = try #require(items.first)
        #expect(item.lessonID == UUID(uuidString: validLessonID))
        #expect(item.courseID == UUID(uuidString: validCourseID))
        #expect(item.lessonTitle == "Valid Lesson")
    }

    @Test("fetchContinueWatching maps invalid optional URL and date fields to nil")
    func fetchContinueWatchingInvalidOptionalFieldsMapToNil() async throws {
        let lessonID = "00000000-0000-4000-8000-000000000010"
        let courseID = "00000000-0000-4000-8000-000000000020"
        let payload = Data("""
        [
          {
            "lessonId": "\(lessonID)",
            "lessonTitle": "Optional Fields",
            "lessonPosition": 1,
            "durationSec": 120,
            "hlsUrl": "not a valid url",
            "courseId": "\(courseID)",
            "courseTitle": "Swift",
            "coverUrl": "   ",
            "positionSec": 30,
            "completed": false,
            "updatedAt": "invalid-date"
          }
        ]
        """.utf8)

        let apiClient = MockAPIClient { _ in payload }
        let sut = LiveProfileRepository(apiClient: apiClient)

        let items = try await sut.fetchContinueWatching()

        #expect(items.count == 1)
        let item = try #require(items.first)
        #expect(item.hlsURL == nil)
        #expect(item.coverURL == nil)
        #expect(item.updatedAt == nil)
    }
}

private extension LiveProfileRepositoryTests {
    static func continueWatchingPayload(validLessonID: String, validCourseID: String) -> Data {
        Data("""
        [
          {
            "lessonId": "not-a-uuid",
            "lessonTitle": "Broken UUID",
            "lessonPosition": 1,
            "durationSec": 60,
            "hlsUrl": null,
            "courseId": "\(validCourseID)",
            "courseTitle": "Course",
            "coverUrl": null,
            "positionSec": 10,
            "completed": false,
            "updatedAt": "2026-12-08T08:00:00Z"
          },
          {
            "lessonId": "\(validLessonID)",
            "lessonTitle": "Broken Course UUID",
            "lessonPosition": 2,
            "durationSec": 60,
            "hlsUrl": null,
            "courseId": "not-a-uuid",
            "courseTitle": "Course",
            "coverUrl": null,
            "positionSec": 10,
            "completed": false,
            "updatedAt": "2026-12-08T08:00:00Z"
          },
          {
            "lessonId": "\(validLessonID)",
            "lessonTitle": "Valid Lesson",
            "lessonPosition": 3,
            "durationSec": 120,
            "hlsUrl": "/videos/lesson3.m3u8",
            "courseId": "\(validCourseID)",
            "courseTitle": "Swift",
            "coverUrl": "/covers/swift.jpg",
            "positionSec": 45,
            "completed": false,
            "updatedAt": "2026-12-08T08:00:00Z"
          }
        ]
        """.utf8)
    }
}
