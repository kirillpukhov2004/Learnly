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
        guard case .loaded(let courses) = state,
              hasMoreCourseSummaries,
              !isLoadingMore,
              courses.last?.id == course.id else {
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
