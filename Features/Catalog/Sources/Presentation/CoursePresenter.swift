import Foundation
import Observation
import CatalogInterface
import CoreModels

@MainActor
@Observable
final class CoursePresenter {
    enum State: Equatable {
        case loading
        case empty
        case error
        case loaded(CourseDetails, [ContinueWatching])
    }

    private(set) var state: State = .loading
    private let interactor: CourseInteractor
    private let router: CourseRouter
    private let onProgress: (Int, Bool) -> Void
    private(set) var completedCount = 0
    private(set) var hasStarted = false

    init(interactor: CourseInteractor, router: CourseRouter, onProgress: @escaping (Int, Bool) -> Void) {
        self.interactor = interactor
        self.router = router
        self.onProgress = onProgress
    }

    var nextLesson: ContinueWatching? {
        guard case .loaded(_, let lessons) = state else { return nil }
        return lessons.first { !$0.isCompleted }
    }

    func load() async {
        let refreshing: Bool
        if case .loaded = state {
            refreshing = true
        } else {
            refreshing = false
            state = .loading
        }
        do {
            let course = try await interactor.load()
            try Task.checkCancellation()
            guard let course, !course.lessons.isEmpty else {
                state = .empty
                return
            }
            let lessons = course.lessons.sorted { $0.position < $1.position }.map { lesson in
                ContinueWatching(
                    lessonID: lesson.id,
                    lessonTitle: lesson.title,
                    lessonPosition: lesson.position,
                    durationSeconds: Int(lesson.duration.components.seconds),
                    hlsURL: lesson.hlsURL,
                    courseID: course.id,
                    courseTitle: course.title,
                    coverURL: course.coverURL,
                    positionSeconds: Int(lesson.progress?.position.components.seconds ?? 0),
                    isCompleted: lesson.progress?.isCompleted ?? false,
                    updatedAt: lesson.progress?.updatedAt
                )
            }
            completedCount = lessons.filter(\.isCompleted).count
            hasStarted = lessons.contains { $0.progress > 0 }
            state = .loaded(course, lessons)
            onProgress(completedCount, hasStarted && nextLesson != nil)
        } catch {
            if !refreshing && !Task.isCancelled {
                state = .error
            }
        }
    }

    func continueCourse() {
        guard let nextLesson else { return }
        select(nextLesson)
    }

    func select(_ lesson: ContinueWatching) {
        router.showLesson(lesson)
    }
}
