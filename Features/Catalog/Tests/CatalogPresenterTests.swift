//
//  CatalogPresenterTests.swift
//  CatalogTests
//
//  Created by Kirill Pukhov on 20.12.2026.
//

import Foundation
import Testing
import SwiftUI
import Navigation
import CoreModels
@testable import Catalog
import CatalogInterface
import CatalogTesting
import NetworkingInterface

@Suite
@MainActor
struct CatalogPresenterTests {
    @Test
    func restoresFeaturedCourseAndPaginatesFromLastVisibleCard() async {
        let courses = CatalogFixtures.defaultCourseSummaries
        let first = courses[0]
        let active = courses[1]
        let repository = MockCourseRepository { _, _, _ in
            MockCourseSummariesPaginator(pages: [.success(([first, active], true)), .success(([courses[2]], false))])
        }
        var lesson = CatalogFixtures.lesson()
        lesson.progress = .init(lessonID: lesson.id, position: lesson.duration, isCompleted: true)
        let details = CatalogFixtures.courseDetails(
            id: active.id,
            lessons: [lesson, CatalogFixtures.lesson(id: UUID())]
        )
        await repository.setFetchCourseDetailsResult(.success(details))
        let interactor = CatalogInteractor(repository: repository) {
            [ContinueWatching(
                lessonID: UUID(), lessonTitle: "Lesson", lessonPosition: 2, durationSeconds: 30,
                hlsURL: nil, courseID: active.id, courseTitle: active.title, coverURL: nil,
                positionSeconds: 10, isCompleted: false, updatedAt: nil
            )]
        }
        let presenter = CatalogPresenter(interactor: interactor, router: CatalogRouter(navigator: Navigator()))
        await presenter.loadIfNeeded()
        #expect(presenter.featured?.id == active.id)
        #expect(presenter.featured?.completed == 1)
        await presenter.loadMoreIfNeeded(after: active)
        #expect(presenter.moreCourses.count == 1)
        await presenter.loadMoreIfNeeded(after: first)
        #expect(presenter.moreCourses.map(\.id) == [first.id, courses[2].id])
    }

    @Test
    func featuredCourseFollowsProgressWithoutDuplicatingCards() async {
        let courses = CatalogFixtures.defaultCourseSummaries
        let repository = MockCourseRepository { _, _, _ in
            MockCourseSummariesPaginator(pages: [.success((courses, false))])
        }
        let presenter = makeSUT(repository: repository)
        await presenter.loadIfNeeded()
        #expect(presenter.featured?.id == courses[0].id)
        #expect(presenter.featured?.completed == nil)

        presenter.recordProgress(for: courses[1].id, completed: 2, inProgress: true)
        #expect(presenter.featured?.id == courses[1].id)
        #expect(presenter.featured?.isActive == true)
        #expect(presenter.featured?.fraction == 0.25)
        #expect(presenter.moreCourses.map(\.id) == [courses[0].id, courses[2].id])

        presenter.recordProgress(for: courses[1].id, completed: courses[1].lessonsCount, inProgress: false)
        #expect(presenter.featured?.id == courses[0].id)
        #expect(presenter.moreCourses.first?.fraction == 1)
    }

    final class Navigator: StackNavigator {
        var path = NavigationPath()
        func push(_ item: any Hashable) { path.append(item) }
        func pop() { path.removeLast() }
        func popToRoot() { path = NavigationPath() }
    }

    @Test
    func courseSelectionPushesInternalRoute() {
        let navigation = Navigator()
        let presenter = CatalogPresenter(
            interactor: CatalogInteractor(repository: MockCourseRepository()),
            router: CatalogRouter(navigator: navigation)
        )
        let id = UUID()
        presenter.didSelectCourse(with: id)
        #expect(navigation.path == NavigationPath([CatalogRoute.courseDetails(id)]))
    }

    @Test("loadIfNeeded enters empty state on empty page and reload recovers")
    func emptyStateAndReloadRecovery() async {
        let course = CatalogFixtures.courseSummary(title: "SwiftUI")
        let paginatorBox = PaginatorQueue(paginators: [
            MockCourseSummariesPaginator(pages: [.success(([], false))]),
            MockCourseSummariesPaginator(pages: [.success(([course], false))])
        ])
        let repository = MockCourseRepository { _, _, _ in
            paginatorBox.next()
        }
        let sut = makeSUT(repository: repository)

        await sut.loadIfNeeded()
        #expect(sut.state == .empty)

        await sut.reload()
        #expect(sut.state == .loaded([course]))
    }

    @Test("loadMoreIfNeeded triggers only for last item, appends page 2, and stops when exhausted")
    func paginationAppendsAndStops() async {
        let first = CatalogFixtures.courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000101")!,
            title: "First"
        )
        let second = CatalogFixtures.courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000102")!,
            title: "Second"
        )
        let third = CatalogFixtures.courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000103")!,
            title: "Third"
        )
        let paginator = MockCourseSummariesPaginator(pages: [
            .success(([first, second], true)),
            .success(([third], false))
        ])
        let repository = MockCourseRepository { _, _, _ in paginator }
        let sut = makeSUT(repository: repository)

        await sut.loadIfNeeded()
        #expect(sut.state == .loaded([first, second]))

        await sut.loadMoreIfNeeded(after: first)
        #expect(await paginator.nextPageCallCount == 1)

        await sut.loadMoreIfNeeded(after: second)
        #expect(sut.state == .loaded([first, second, third]))
        #expect(await paginator.nextPageCallCount == 2)

        await sut.loadMoreIfNeeded(after: third)
        #expect(await paginator.nextPageCallCount == 2)
    }

    @Test("loadMoreIfNeeded ignores duplicate calls while a page fetch is in flight")
    func loadMoreIgnoresDuplicateCalls() async {
        let first = CatalogFixtures.courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000101")!,
            title: "First"
        )
        let second = CatalogFixtures.courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000102")!,
            title: "Second"
        )
        let gate = AsyncGate()
        let paginator = GatedCourseSummariesPaginator(
            results: [
                .success(([first], true)),
                .success(([second], false))
            ],
            gateOnCallIndex: 2,
            gate: gate
        )
        let repository = MockCourseRepository { _, _, _ in paginator }
        let sut = makeSUT(repository: repository)

        await sut.loadIfNeeded()
        let loadMoreTask = Task { await sut.loadMoreIfNeeded(after: first) }
        await gate.waitUntilEntered()
        #expect(sut.isLoadingMore == true)

        await sut.loadMoreIfNeeded(after: first)
        #expect(await paginator.callCount == 2)

        await gate.release()
        await loadMoreTask.value
        #expect(sut.isLoadingMore == false)
        #expect(sut.state == .loaded([first, second]))
    }

    @Test("reload resets pagination back to the first page")
    func reloadResetsPagination() async {
        let page1 = CatalogFixtures.courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000101")!,
            title: "Page 1"
        )
        let page2 = CatalogFixtures.courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000102")!,
            title: "Page 2"
        )
        let refreshed = CatalogFixtures.courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000103")!,
            title: "Refreshed Page 1"
        )
        let paginatorBox = PaginatorQueue(paginators: [
            MockCourseSummariesPaginator(pages: [
                .success(([page1], true)),
                .success(([page2], true))
            ]),
            MockCourseSummariesPaginator(pages: [
                .success(([refreshed], false))
            ])
        ])
        let repository = MockCourseRepository { _, _, _ in paginatorBox.next() }
        let sut = makeSUT(repository: repository)

        await sut.loadIfNeeded()
        await sut.loadMoreIfNeeded(after: page1)
        #expect(sut.state == .loaded([page1, page2]))

        await sut.reload()
        #expect(sut.state == .loaded([refreshed]))
        #expect(paginatorBox.createdCount == 2)
    }

    @Test("Stale loadMoreIfNeeded response after refresh is discarded")
    func staleLoadMoreAfterRefreshIsDiscarded() async {
        let initial = CatalogFixtures.courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000101")!,
            title: "Initial"
        )
        let stalePage2 = CatalogFixtures.courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000102")!,
            title: "Stale Page 2"
        )
        let refreshed = CatalogFixtures.courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000103")!,
            title: "Refreshed"
        )
        let gate = AsyncGate()
        let firstPaginator = GatedCourseSummariesPaginator(
            results: [
                .success(([initial], true)),
                .success(([stalePage2], false))
            ],
            gateOnCallIndex: 2,
            gate: gate
        )
        let secondPaginator = MockCourseSummariesPaginator(pages: [
            .success(([refreshed], false))
        ])
        let paginatorBox = PaginatorQueue(paginators: [firstPaginator, secondPaginator])
        let repository = MockCourseRepository { _, _, _ in paginatorBox.next() }
        let sut = makeSUT(repository: repository)

        await sut.loadIfNeeded()
        let staleTask = Task { await sut.loadMoreIfNeeded(after: initial) }
        await gate.waitUntilEntered()

        await sut.refresh()
        #expect(sut.state == .loaded([refreshed]))

        await gate.release()
        await staleTask.value
        #expect(sut.state == .loaded([refreshed]))
    }

    @Test("refresh failure preserves loaded courses, sets alertMessage, and keeps pagination cursor")
    func refreshFailurePreservesContentAndCursor() async {
        let page1 = CatalogFixtures.courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000101")!,
            title: "Page 1"
        )
        let page2 = CatalogFixtures.courseSummary(
            id: UUID(uuidString: "00000000-0000-4000-8000-000000000102")!,
            title: "Page 2"
        )
        let paginatorBox = PaginatorQueue(paginators: [
            MockCourseSummariesPaginator(pages: [
                .success(([page1], true)),
                .success(([page2], false))
            ]),
            MockCourseSummariesPaginator(pages: [
                .failure(HTTPClientError.noInternet)
            ])
        ])
        let repository = MockCourseRepository { _, _, _ in paginatorBox.next() }
        let sut = makeSUT(repository: repository)

        await sut.loadIfNeeded()
        await sut.refresh()

        #expect(sut.state == .loaded([page1]))
        #expect(sut.alertMessage != nil)

        await sut.loadMoreIfNeeded(after: page1)
        #expect(sut.state == .loaded([page1, page2]))
    }
}

private extension CatalogPresenterTests {
    func makeSUT(
        repository: MockCourseRepository
    ) -> CatalogPresenter {
        let interactor = CatalogInteractor(repository: repository)
        let router = CatalogRouter(navigator: Navigator())
        return CatalogPresenter(interactor: interactor, router: router)
    }
}

private final class PaginatorQueue: @unchecked Sendable {
    private let lock = NSLock()
    private var paginators: [any CourseSummariesPaginator]
    private(set) var createdCount = 0

    init(paginators: [any CourseSummariesPaginator]) {
        self.paginators = paginators
    }

    func next() -> any CourseSummariesPaginator {
        lock.withLock {
            createdCount += 1
            return paginators.removeFirst()
        }
    }
}

private actor AsyncGate {
    private var entered = false
    private var enteredWaiters: [CheckedContinuation<Void, Never>] = []
    private var released = false
    private var releaseWaiters: [CheckedContinuation<Void, Never>] = []

    func enter() async {
        entered = true
        let pendingEntered = enteredWaiters
        enteredWaiters.removeAll()
        pendingEntered.forEach { $0.resume() }

        guard !released else { return }
        await withCheckedContinuation { continuation in
            releaseWaiters.append(continuation)
        }
    }

    func waitUntilEntered() async {
        guard !entered else { return }
        await withCheckedContinuation { continuation in
            enteredWaiters.append(continuation)
        }
    }

    func release() {
        released = true
        let pending = releaseWaiters
        releaseWaiters.removeAll()
        pending.forEach { $0.resume() }
    }
}

private actor GatedCourseSummariesPaginator: CourseSummariesPaginator {
    private var results: [Result<([CourseSummary], Bool), any Error>]
    private let gateOnCallIndex: Int
    private let gate: AsyncGate
    private(set) var callCount = 0

    init(
        results: [Result<([CourseSummary], Bool), any Error>],
        gateOnCallIndex: Int,
        gate: AsyncGate
    ) {
        self.results = results
        self.gateOnCallIndex = gateOnCallIndex
        self.gate = gate
    }

    func nextPage() async throws -> ([CourseSummary], Bool) {
        callCount += 1
        if callCount == gateOnCallIndex {
            await gate.enter()
        }
        guard !results.isEmpty else { return ([], false) }
        return try results.removeFirst().get()
    }
}
