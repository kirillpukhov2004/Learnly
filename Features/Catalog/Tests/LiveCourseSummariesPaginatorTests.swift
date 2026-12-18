//
//  LiveCourseSummariesPaginatorTests.swift
//  CatalogTests
//
//  Created by Kirill Pukhov on 18.12.2026.
//

import Foundation
import Testing
@testable import Catalog
import CatalogInterface
import CatalogTesting
import CoreModels

@Suite
struct LiveCourseSummariesPaginatorTests {
    @Test("nextPage tracks cursor across pages and stops after last page")
    func firstAndSecondPageTrackCursorAndEndOfPages() async throws {
        let firstPageItems = [CatalogFixtures.courseSummary(title: "First")]
        let secondPageItems = [CatalogFixtures.courseSummary(title: "Second")]
        let repository = SpyCourseRepository { _, _, _, cursor in
            if cursor == nil {
                return Page(items: firstPageItems, nextCursor: "cursor-2")
            }
            return Page(items: secondPageItems, nextCursor: nil)
        }
        let sut = LiveCourseSummariesPaginator(
            repository: repository,
            category: "iOS",
            search: "Swift",
            limit: 10
        )

        let first = try await sut.nextPage()
        let second = try await sut.nextPage()
        let afterEnd = try await sut.nextPage()

        #expect(first.0 == firstPageItems)
        #expect(first.1 == true)
        #expect(second.0 == secondPageItems)
        #expect(second.1 == false)
        #expect(afterEnd.0.isEmpty)
        #expect(afterEnd.1 == false)

        let calls = await repository.pageCalls
        #expect(calls == [
            SpyCourseRepository.PageCall(category: "iOS", search: "Swift", limit: 10, cursor: nil),
            SpyCourseRepository.PageCall(category: "iOS", search: "Swift", limit: 10, cursor: "cursor-2")
        ])
    }

    @Test("Concurrent nextPage calls coalesce into a single repository fetch")
    func concurrentNextPageCallsShareSingleFetch() async throws {
        let expectedItems = CatalogFixtures.defaultCourseSummaries
        let gate = FetchGate()
        let repository = SpyCourseRepository { _, _, _, _ in
            await gate.waitForBothWaiters()
            return Page(items: expectedItems, nextCursor: "next")
        }
        let sut = LiveCourseSummariesPaginator(
            repository: repository,
            category: nil,
            search: nil,
            limit: 20
        )

        async let first = sut.nextPage()
        await gate.waitUntilFirstStarted()
        async let second = sut.nextPage()
        await gate.release()

        let (firstResult, secondResult) = try await (first, second)
        #expect(firstResult.0 == expectedItems)
        #expect(firstResult.1 == true)
        #expect(secondResult.0 == expectedItems)
        #expect(secondResult.1 == true)
        #expect(await repository.pageCalls.count == 1)
    }

    @Test("Failed fetch clears in-flight task and allows retry")
    func failedFetchAllowsSubsequentRetry() async throws {
        let attemptCounter = AttemptCounter()
        let expectedItems = [CatalogFixtures.courseSummary(title: "Recovered")]
        let repository = SpyCourseRepository { _, _, _, _ in
            let attempt = await attemptCounter.next()
            if attempt == 1 {
                throw TestError.transient
            }
            return Page(items: expectedItems, nextCursor: nil)
        }
        let sut = LiveCourseSummariesPaginator(
            repository: repository,
            category: nil,
            search: nil,
            limit: 5
        )

        await #expect(throws: TestError.transient) {
            _ = try await sut.nextPage()
        }

        let retry = try await sut.nextPage()
        #expect(retry.0 == expectedItems)
        #expect(retry.1 == false)
        #expect(await repository.pageCalls.count == 2)
    }
}

// MARK: - Helpers

private enum TestError: Error, Equatable {
    case transient
}

private actor AttemptCounter {
    private var count = 0

    func next() -> Int {
        count += 1
        return count
    }
}

private actor FetchGate {
    private var startedContinuation: CheckedContinuation<Void, Never>?
    private var releaseContinuation: CheckedContinuation<Void, Never>?
    private var hasStarted = false
    private var isReleased = false

    func waitUntilFirstStarted() async {
        guard !hasStarted else { return }
        await withCheckedContinuation { continuation in
            startedContinuation = continuation
        }
    }

    func waitForBothWaiters() async {
        hasStarted = true
        startedContinuation?.resume()
        startedContinuation = nil

        guard !isReleased else { return }
        await withCheckedContinuation { continuation in
            releaseContinuation = continuation
        }
    }

    func release() {
        isReleased = true
        releaseContinuation?.resume()
        releaseContinuation = nil
    }
}

private actor SpyCourseRepository: CourseRepository {
    struct PageCall: Equatable, Sendable {
        let category: String?
        let search: String?
        let limit: Int
        let cursor: String?
    }

    private(set) var pageCalls: [PageCall] = []
    private let handler: @Sendable (String?, String?, Int, String?) async throws -> Page<CourseSummary>

    init(handler: @Sendable @escaping (String?, String?, Int, String?) async throws -> Page<CourseSummary>) {
        self.handler = handler
    }

    func fetchCourseSummariesPage(
        category: String?,
        search: String?,
        limit: Int,
        cursor: String?
    ) async throws -> Page<CourseSummary> {
        pageCalls.append(PageCall(category: category, search: search, limit: limit, cursor: cursor))
        return try await handler(category, search, limit, cursor)
    }

    func fetchCourseDetails(with id: UUID) async throws -> CourseDetails? {
        nil
    }

    func updateLessonProgress(for lessonID: UUID, position: Duration, completed: Bool) async throws {}

    nonisolated func makeCourseSummariesPaginator(
        category: String?,
        search: String?,
        limit: Int
    ) -> any CourseSummariesPaginator {
        LiveCourseSummariesPaginator(repository: self, category: category, search: search, limit: limit)
    }
}
