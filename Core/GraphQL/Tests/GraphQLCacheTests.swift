//
//  GraphQLCacheTests.swift
//  GraphQLTests
//

import Foundation
import Testing
@_spi(Execution) @_spi(Unsafe) import ApolloAPI
import Apollo
import GraphQLAPI

@Suite
struct GraphQLCacheTests {
    @Test("Resolves cache keys by id for entity schema types")
    func resolvesCacheKeysForEntities() {
        let entityTypes: [ApolloAPI.Object] = [
            GraphQLAPI.Objects.Course,
            GraphQLAPI.Objects.Lesson,
            GraphQLAPI.Objects.Profile,
            GraphQLAPI.Objects.Me,
            GraphQLAPI.Objects.ChatMessage,
            GraphQLAPI.Objects.Short
        ]

        for entityType in entityTypes {
            let objectData = ObjectData(
                _transformer: PassthroughTransformer(),
                _rawData: ["id": "abc-123"]
            )
            let keyInfo = GraphQLAPI.SchemaConfiguration.cacheKeyInfo(for: entityType, object: objectData)
            #expect(keyInfo?.id == "abc-123")
            #expect(keyInfo?.uniqueKeyGroup == nil)
        }
    }

    @Test("Returns nil cache key when id is missing or type is not an entity")
    func returnsNilForMissingIdOrValueTypes() {
        let missingIdData = ObjectData(
            _transformer: PassthroughTransformer(),
            _rawData: ["title": "Course without id"]
        )
        let missingKey = GraphQLAPI.SchemaConfiguration.cacheKeyInfo(
            for: GraphQLAPI.Objects.Course,
            object: missingIdData
        )
        #expect(missingKey == nil)

        let progressData = ObjectData(
            _transformer: PassthroughTransformer(),
            _rawData: ["id": "ignored-id", "positionSec": 42]
        )
        let progressKey = GraphQLAPI.SchemaConfiguration.cacheKeyInfo(
            for: GraphQLAPI.Objects.LessonProgress,
            object: progressData
        )
        let pageInfoKey = GraphQLAPI.SchemaConfiguration.cacheKeyInfo(
            for: GraphQLAPI.Objects.PageInfo,
            object: progressData
        )
        #expect(progressKey == nil)
        #expect(pageInfoKey == nil)
    }

    @Test("Normalizes entities in ApolloStore and updates lesson progress in place")
    func normalizesAndUpdatesLessonProgressInPlace() async throws {
        let store = ApolloStore(cache: InMemoryNormalizedCache())
        let lessonId = "lesson-1"
        let courseId = "course-1"
        let query = CourseQuery(id: courseId)
        let initialCourse = try await makeCourseData(courseId: courseId, lessonId: lessonId)

        try await store.withinReadWriteTransaction { transaction in
            try await transaction.write(data: initialCourse, for: query)
        }

        let updatedProgress = try await makeSaveProgressData(lessonId: lessonId)
        let mutation = SaveProgressMutation(lessonId: lessonId, positionSec: 250, completed: .some(true))
        try await store.withinReadWriteTransaction { transaction in
            try await transaction.write(data: updatedProgress, for: mutation)
        }

        let reloaded = try await store.load(query)
        let lesson = try #require(reloaded?.data?.course?.lessons.first)
        #expect(lesson.id == lessonId)
        #expect(lesson.progress?.positionSec == 250)
        #expect(lesson.progress?.completed == true)
        #expect(lesson.progress?.updatedAt == "2026-12-23T06:00:00Z")
    }

    // MARK: - Fixtures

    private func makeCourseData(courseId: String, lessonId: String) async throws -> CourseQuery.Data {
        try await CourseQuery.Data(data: [
            "course": [
                "__typename": "Course",
                "id": courseId,
                "title": "Swift Concurrency",
                "description": "Deep dive",
                "category": "ios",
                "coverUrl": NSNull(),
                "createdAt": NSNull(),
                "lessonsCount": 1,
                "totalDurationSec": 300,
                "lessons": [
                    [
                        "__typename": "Lesson",
                        "id": lessonId,
                        "courseId": courseId,
                        "position": 1,
                        "title": "Actors",
                        "durationSec": 300,
                        "hlsUrl": "https://example.test/lesson-1.m3u8",
                        "progress": [
                            "__typename": "LessonProgress",
                            "positionSec": 10,
                            "completed": false,
                            "updatedAt": NSNull()
                        ]
                    ]
                ]
            ]
        ])
    }

    private func makeSaveProgressData(lessonId: String) async throws -> SaveProgressMutation.Data {
        try await SaveProgressMutation.Data(data: [
            "saveProgress": [
                "__typename": "Lesson",
                "id": lessonId,
                "progress": [
                    "__typename": "LessonProgress",
                    "positionSec": 250,
                    "completed": true,
                    "updatedAt": "2026-12-23T06:00:00Z"
                ]
            ]
        ])
    }
}

// MARK: - Helpers

private struct PassthroughTransformer: _ObjectData_Transformer {
    func transform(_ value: any Hashable & Sendable) -> (any ScalarType)? {
        value as? any ScalarType
    }

    func transform(_ value: any Hashable & Sendable) -> ObjectData? {
        nil
    }

    func transform(_ value: any Hashable & Sendable) -> ListData? {
        nil
    }
}
