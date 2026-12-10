//
//  CatalogPresenter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import Observation
import Core

enum CatalogState: Equatable {
    case loading
    case loaded([Course])
    case empty
    case error(String)
}

@MainActor
@Observable
final class CatalogPresenter {
    private let interactor: CatalogInteractor
    private let router: CatalogRouter

    private(set) var state: CatalogState = .loading

    init(interactor: CatalogInteractor, router: CatalogRouter) {
        self.interactor = interactor
        self.router = router
    }

    func loadIfNeeded() async {
      guard case .loading = state else { return }

      await fetchCourses()
    }

    func reload() async {
        state = .loading
        await fetchCourses()
    }

    func refresh() async {
        await fetchCourses()
    }

    private func fetchCourses() async {
        do {
            let courses = try await interactor.loadCourses()
            state = courses.isEmpty ? .empty : .loaded(courses)
        } catch is CancellationError {
            return
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    func didSelectCourse(with id: Course.ID) {
        router.showCourseDetails(with: id)
    }
}
