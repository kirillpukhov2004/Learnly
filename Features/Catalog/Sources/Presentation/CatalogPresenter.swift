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

    private var hasMoreCourseSummaries: Bool = true

    init(interactor: CatalogInteractor, router: CatalogRouter) {
        self.interactor = interactor
        self.router = router
    }

    func loadIfNeeded() async {
      guard case .loading = state else { return }

      await reload()
    }

    func reload() async {
        state = .loading
        do {
            let (courseSummaries, hasMore) = try await interactor.loadCourseSummaries(category: nil, search: nil)
            state = courseSummaries.isEmpty ? .empty : .loaded(courseSummaries)
            hasMoreCourseSummaries = hasMore
        } catch is CancellationError {
            return
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    func refresh() async {
        do {
            let (courseSummaries, hasMore) = try await interactor.reloadCourseSummaries()
            state = courseSummaries.isEmpty ? .empty : .loaded(courseSummaries)
            hasMoreCourseSummaries = hasMore
        } catch is CancellationError {
            return
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    func didSelectCourse(with id: UUID) {
        router.showCourseDetails(with: id)
    }
}
