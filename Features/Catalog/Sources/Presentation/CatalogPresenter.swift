//
//  CatalogPresenter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Foundation
import Observation
import CatalogInterface

enum CatalogState: Equatable {
    case loading
    case loaded([CourseSummary])
    case empty
    case error(String)
}

@MainActor
@Observable
final class CatalogPresenter {
    private let interactor: CatalogInteractor
    private let router: CatalogRouter

    private(set) var state: CatalogState = .loading
    private(set) var isLoadingMore = false
    var alertMessage: String?

    private var completedCounts: [UUID: Int] = [:]
    private var activeID: UUID?
    private var restoredCourse: CourseSummary?
    private var progressRevision = 0

    private func restoreProgress(generation: Int) async {
        let revision = progressRevision
        do {
            let course = try await interactor.activeCourse()
            guard generation == loadGeneration, revision == progressRevision, !Task.isCancelled else { return }
            guard let course else {
                activeID = nil
                restoredCourse = nil
                return
            }
            let completed = course.lessons.filter { $0.progress?.isCompleted == true }.count
            restoredCourse = CourseSummary(
                id: course.id, title: course.title, description: course.description,
                category: course.category, coverURL: course.coverURL,
                lessonsCount: course.lessonsCount, totalDuration: course.totalDuration,
                createdAt: course.createdAt
            )
            recordProgress(for: course.id, completed: completed, inProgress: completed < course.lessonsCount)
        } catch {
            // Progress is optional. Keep the last known state if the request fails.
        }
    }

    struct Card: Identifiable {
        let course: CourseSummary
        let completed: Int?
        let isActive: Bool

        var id: UUID { course.id }

        var fraction: Double? {
            guard let completed, course.lessonsCount > 0 else { return nil }
            return Double(completed) / Double(course.lessonsCount)
        }
    }

    var featured: Card? {
        guard case .loaded(let courses) = state else { return nil }
        let restored = restoredCourse?.id == activeID ? restoredCourse : nil
        return (courses.first { $0.id == activeID } ?? restored ?? courses.first).map(card)
    }

    var moreCourses: [Card] {
        guard case .loaded(let courses) = state else { return [] }
        let featuredID = featured?.id
        return courses.filter { $0.id != featuredID }.map(card)
    }

    private func card(for course: CourseSummary) -> Card {
        Card(course: course, completed: completedCounts[course.id], isActive: course.id == activeID)
    }

    func recordProgress(for id: UUID, completed: Int, inProgress: Bool) {
        progressRevision += 1
        completedCounts[id] = completed
        if inProgress {
            activeID = id
        } else if activeID == id {
            activeID = nil
        }
    }

    private var hasMoreCourseSummaries = true
    private var loadGeneration = 0

    init(interactor: CatalogInteractor, router: CatalogRouter) {
        self.interactor = interactor
        self.router = router
    }

    func dismissAlert() {
        alertMessage = nil
    }

    func loadIfNeeded() async {
        guard case .loading = state else { return }

        await reload()
    }

    func reload() async {
        loadGeneration += 1
        let generation = loadGeneration
        isLoadingMore = false
        state = .loading

        await interactor.reset(category: nil, search: nil)
        do {
            let (courseSummaries, hasMore) = try await interactor.loadNextPage()
            guard generation == loadGeneration else { return }
            state = courseSummaries.isEmpty ? .empty : .loaded(courseSummaries)
            hasMoreCourseSummaries = hasMore
            await restoreProgress(generation: generation)
        } catch is CancellationError {
            return
        } catch {
            guard generation == loadGeneration else { return }
            state = .error(error.localizedDescription)
        }
    }

    func refresh() async {
        loadGeneration += 1
        let generation = loadGeneration
        isLoadingMore = false

        do {
            let (courseSummaries, hasMore) = try await interactor.refreshFirstPage()
            guard generation == loadGeneration else { return }
            state = courseSummaries.isEmpty ? .empty : .loaded(courseSummaries)
            hasMoreCourseSummaries = hasMore
            await restoreProgress(generation: generation)
        } catch is CancellationError {
            return
        } catch {
            guard generation == loadGeneration else { return }
            if case .loaded = state {
                alertMessage = error.localizedDescription
            } else {
                state = .error(error.localizedDescription)
            }
        }
    }

    func loadMoreIfNeeded(after course: CourseSummary) async {
        guard case .loaded = state,
              hasMoreCourseSummaries,
              !isLoadingMore,
              (moreCourses.last?.id ?? featured?.id) == course.id else {
            return
        }

        let generation = loadGeneration
        isLoadingMore = true
        defer {
            if generation == loadGeneration {
                isLoadingMore = false
            }
        }

        do {
            let (nextCourses, hasMore) = try await interactor.loadNextPage()
            guard generation == loadGeneration, case .loaded(let currentCourses) = state else { return }
            state = .loaded(currentCourses + nextCourses)
            hasMoreCourseSummaries = hasMore
        } catch is CancellationError {
            return
        } catch {
            guard generation == loadGeneration else { return }
            alertMessage = error.localizedDescription
        }
    }

    func didSelectCourse(with id: UUID) {
        router.showCourseDetails(with: id)
    }
}
