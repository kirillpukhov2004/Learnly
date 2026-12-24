//
//  LiveCourseRepositoryTests.swift
//  CatalogTests
//
//  Created by Kirill Pukhov on 18.12.2026.
//

import Foundation
import Testing
@_spi(Execution) @_spi(Unsafe) import ApolloAPI
@testable import Catalog
import CatalogInterface
import CoreModels
import GraphQLAPI
import GraphQLInterface
import GraphQLTesting
import NetworkingInterface
import NetworkingTesting

@Suite
struct LiveCourseRepositoryTests {
    @Test("fetchCourseSummariesPage sends query items, maps valid DTOs, and skips invalid items")
    func fetchCourseSummariesPageMapsValidItemsAndSkipsInvalid() async throws {
        let json = """
        {
          "items": [
            {
              "id": "00000000-0000-4000-8000-000000000101",
              "title": "SwiftUI Basics", "description": "Build declarative UIs.",
              "category": "iOS", "coverUrl": "/covers/swiftui.png",
              "lessonsCount": 8, "totalDurationSec": 3600, "createdAt": "2026-12-01T10:00:00Z"
            },
            {
              "id": "not-a-uuid", "title": "Broken", "description": "Invalid",
              "category": "iOS", "coverUrl": null, "lessonsCount": 1,
              "totalDurationSec": 60, "createdAt": null
            }
          ],
          "nextCursor": "cursor-2"
        }
        """
        let apiClient = MockAPIClient { _ in Data(json.utf8) }
        let sut = LiveCourseRepository(apiClient: apiClient, graphQLClient: SpyGraphQLClient())

        let page = try await sut.fetchCourseSummariesPage(
            category: "iOS",
            search: "Swift",
            limit: 15,
            cursor: "cursor-1"
        )

        #expect(page.items.count == 1)
        let course = try #require(page.items.first)
        #expect(course.id == UUID(uuidString: "00000000-0000-4000-8000-000000000101"))
        #expect(course.title == "SwiftUI Basics")
        #expect(course.category == CourseCategory(rawValue: "iOS"))
        #expect(course.coverURL == URL(string: "https://example.test/covers/swiftui.png"))
        #expect(course.lessonsCount == 8)
        #expect(course.totalDuration == .seconds(3600))
        #expect(course.createdAt != nil)
        #expect(page.nextCursor == "cursor-2")

        let endpoint = try #require(await apiClient.receivedEndpoints.first)
        #expect(endpoint.path == "api/v1/courses")
        #expect(endpoint.method == .get)
        #expect(endpoint.requiresAuth == true)
        #expect(endpoint.body == nil)
        #expect(endpoint.queryItems == [
            URLQueryItem(name: "limit", value: "15"),
            URLQueryItem(name: "category", value: "iOS"),
            URLQueryItem(name: "search", value: "Swift"),
            URLQueryItem(name: "cursor", value: "cursor-1")
        ])
    }

    @Test("fetchCourseSummariesPage omits empty optional filter query items")
    func fetchCourseSummariesPageOmitsEmptyFilters() async throws {
        let json = #"{"items": [], "nextCursor": null}"#
        let apiClient = MockAPIClient { _ in Data(json.utf8) }
        let sut = LiveCourseRepository(apiClient: apiClient, graphQLClient: SpyGraphQLClient())

        let page = try await sut.fetchCourseSummariesPage(
            category: "",
            search: nil,
            limit: 20,
            cursor: ""
        )

        #expect(page.items.isEmpty)
        #expect(page.nextCursor == nil)
        let endpoint = try #require(await apiClient.receivedEndpoints.first)
        #expect(endpoint.queryItems == [URLQueryItem(name: "limit", value: "20")])
    }

    @Test("fetchCourseDetails maps course, lessons, and progress")
    func fetchCourseDetailsMapsCourseAndLessons() async throws {
        let courseID = try #require(UUID(uuidString: "00000000-0000-4000-8000-000000000101"))
        let lessonID = try #require(UUID(uuidString: "00000000-0000-4000-8000-000000001001"))
        let json = """
        {
          "id": "\(courseID.uuidString)",
          "title": "Swift Concurrency",
          "description": "Actors and async/await.",
          "category": "Swift",
          "coverUrl": "/covers/concurrency.png",
          "createdAt": "2026-12-01T10:00:00Z",
          "lessons": [
            {
              "id": "\(lessonID.uuidString)",
              "courseId": "\(courseID.uuidString)",
              "title": "Structured Concurrency",
              "position": 1,
              "durationSec": 420,
              "hlsUrl": "/videos/lesson-1/master.m3u8",
              "progress": {
                "lessonId": "\(lessonID.uuidString)",
                "positionSec": 120,
                "completed": true,
                "updatedAt": "2026-12-02T12:00:00Z"
              }
            }
          ]
        }
        """
        let apiClient = MockAPIClient { _ in Data(json.utf8) }
        let sut = LiveCourseRepository(apiClient: apiClient, graphQLClient: SpyGraphQLClient())

        let details = try #require(try await sut.fetchCourseDetails(with: courseID))
        #expect(details.id == courseID)
        #expect(details.title == "Swift Concurrency")
        #expect(details.coverURL == URL(string: "https://example.test/covers/concurrency.png"))
        #expect(details.lessons.count == 1)

        let lesson = try #require(details.lessons.first)
        #expect(lesson.id == lessonID)
        #expect(lesson.courseID == courseID)
        #expect(lesson.duration == .seconds(420))
        #expect(lesson.hlsURL == URL(string: "https://example.test/videos/lesson-1/master.m3u8"))
        #expect(lesson.progress?.lessonID == lessonID)
        #expect(lesson.progress?.position == .seconds(120))
        #expect(lesson.progress?.isCompleted == true)
        #expect(lesson.progress?.updatedAt != nil)

        let endpoint = try #require(await apiClient.receivedEndpoints.first)
        #expect(endpoint.path == "api/v1/courses/\(courseID.uuidString)")
        #expect(endpoint.method == .get)
        #expect(endpoint.requiresAuth == true)
    }

    @Test("fetchCourseDetails throws DTOMappingError when DTO has invalid ID")
    func fetchCourseDetailsThrowsOnInvalidDTO() async throws {
        let courseID = UUID()
        let json = """
        {
          "id": "invalid-uuid",
          "title": "Broken",
          "description": "Invalid",
          "category": "Swift",
          "coverUrl": null,
          "createdAt": null,
          "lessons": []
        }
        """
        let apiClient = MockAPIClient { _ in Data(json.utf8) }
        let sut = LiveCourseRepository(apiClient: apiClient, graphQLClient: SpyGraphQLClient())

        await #expect(throws: DTOMappingError.self) {
            _ = try await sut.fetchCourseDetails(with: courseID)
        }
    }

    @Test("makeCourseSummariesPaginator wires repository and query filters")
    func makeCourseSummariesPaginatorForwardsConfiguration() async throws {
        let json = """
        {
          "items": [
            {
              "id": "00000000-0000-4000-8000-000000000101",
              "title": "SwiftUI",
              "description": "UI",
              "category": "iOS",
              "coverUrl": null,
              "lessonsCount": 4,
              "totalDurationSec": 1200,
              "createdAt": null
            }
          ],
          "nextCursor": "next"
        }
        """
        let apiClient = MockAPIClient { _ in Data(json.utf8) }
        let sut = LiveCourseRepository(apiClient: apiClient, graphQLClient: SpyGraphQLClient())
        let paginator = sut.makeCourseSummariesPaginator(category: "iOS", search: "UI", limit: 12)

        let (items, hasMore) = try await paginator.nextPage()
        #expect(items.count == 1)
        #expect(hasMore == true)

        let endpoint = try #require(await apiClient.receivedEndpoints.first)
        #expect(endpoint.queryItems == [
            URLQueryItem(name: "limit", value: "12"),
            URLQueryItem(name: "category", value: "iOS"),
            URLQueryItem(name: "search", value: "UI")
        ])
    }

    @Test("Invalid or empty coverUrl and createdAt map to nil in summaries and details")
    func invalidOptionalFieldsMapToNil() async throws {
        let courseID = try #require(UUID(uuidString: "00000000-0000-4000-8000-000000000101"))
        let secondID = try #require(UUID(uuidString: "00000000-0000-4000-8000-000000000102"))
        let pageJSON = """
        {
          "items": [
            {
              "id": "\(courseID.uuidString)", "title": "Empty Cover", "description": "Desc",
              "category": "iOS", "coverUrl": "", "lessonsCount": 1,
              "totalDurationSec": 60, "createdAt": "bad-date"
            },
            {
              "id": "\(secondID.uuidString)", "title": "Invalid Cover", "description": "Desc",
              "category": "iOS", "coverUrl": "not a valid url", "lessonsCount": 1,
              "totalDurationSec": 60, "createdAt": "   "
            }
          ],
          "nextCursor": null
        }
        """
        let pageClient = MockAPIClient { _ in Data(pageJSON.utf8) }
        let pageSUT = LiveCourseRepository(apiClient: pageClient, graphQLClient: SpyGraphQLClient())

        let page = try await pageSUT.fetchCourseSummariesPage(category: nil, search: nil, limit: 10, cursor: nil)
        #expect(page.items.count == 2)
        #expect(page.items[0].coverURL == nil)
        #expect(page.items[0].createdAt == nil)
        #expect(page.items[1].coverURL == nil)
        #expect(page.items[1].createdAt == nil)

        let detailJSON = """
        {
          "id": "\(courseID.uuidString)",
          "title": "Empty Cover",
          "description": "Desc",
          "category": "iOS",
          "coverUrl": "",
          "createdAt": "bad-date",
          "lessons": []
        }
        """
        let detailClient = MockAPIClient { _ in Data(detailJSON.utf8) }
        let detailSUT = LiveCourseRepository(apiClient: detailClient, graphQLClient: SpyGraphQLClient())
        let details = try #require(try await detailSUT.fetchCourseDetails(with: courseID))
        #expect(details.coverURL == nil)
        #expect(details.createdAt == nil)
    }
}

extension LiveCourseRepositoryTests {
    @Test("updateLessonProgress performs SaveProgressMutation without REST request")
    func updateLessonProgressPerformsSaveProgressMutation() async throws {
        let lessonID = try #require(UUID(uuidString: "00000000-0000-4000-8000-000000001001"))
        let apiClient = MockAPIClient { _ in Data() }
        let recorder = MutationRecorder()
        let graphQLClient = SpyGraphQLClient(
            performHandler: { mutation in
                guard let saveMutation = mutation as? SaveProgressMutation else {
                    throw GraphQLClientError.noData
                }
                await recorder.append(saveMutation)
                return SaveProgressMutation.Data(unsafelyWithData: ["__typename": "Mutation"])
            }
        )
        let sut = LiveCourseRepository(apiClient: apiClient, graphQLClient: graphQLClient)

        try await sut.updateLessonProgress(for: lessonID, position: .seconds(125), completed: true)

        let mutations = await recorder.mutations
        #expect(mutations.count == 1)
        let mutation = try #require(mutations.first)
        #expect(mutation.lessonId == lessonID.uuidString)
        #expect(mutation.positionSec == 125)
        #expect(mutation.completed == .some(true))
        #expect(await apiClient.receivedEndpoints.isEmpty)
    }

    @Test("updateLessonProgress clamps negative position to zero")
    func updateLessonProgressClampsNegativePosition() async throws {
        let lessonID = try #require(UUID(uuidString: "00000000-0000-4000-8000-000000001001"))
        let apiClient = MockAPIClient { _ in Data() }
        let recorder = MutationRecorder()
        let graphQLClient = SpyGraphQLClient(
            performHandler: { mutation in
                guard let saveMutation = mutation as? SaveProgressMutation else {
                    throw GraphQLClientError.noData
                }
                await recorder.append(saveMutation)
                return SaveProgressMutation.Data(unsafelyWithData: ["__typename": "Mutation"])
            }
        )
        let sut = LiveCourseRepository(apiClient: apiClient, graphQLClient: graphQLClient)

        try await sut.updateLessonProgress(for: lessonID, position: .seconds(-15), completed: false)

        let mutation = try #require(await recorder.mutations.first)
        #expect(mutation.positionSec == 0)
        #expect(mutation.completed == .some(false))
    }

    @Test("updateLessonProgress propagates GraphQL errors")
    func updateLessonProgressPropagatesGraphQLError() async throws {
        let lessonID = try #require(UUID(uuidString: "00000000-0000-4000-8000-000000001001"))
        let apiClient = MockAPIClient { _ in Data() }
        let expectedError = GraphQLClientError.graphQL(
            errors: [GraphQLOperationError(message: "Unauthorized", code: "UNAUTHENTICATED")]
        )
        let graphQLClient = SpyGraphQLClient(
            performHandler: { _ in
                throw expectedError
            }
        )
        let sut = LiveCourseRepository(apiClient: apiClient, graphQLClient: graphQLClient)

        await #expect(throws: expectedError) {
            try await sut.updateLessonProgress(for: lessonID, position: .seconds(42), completed: true)
        }
    }
}

private actor MutationRecorder {
    private(set) var mutations: [SaveProgressMutation] = []

    func append(_ mutation: SaveProgressMutation) {
        mutations.append(mutation)
    }
}
