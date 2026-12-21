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
    private let courseID: UUID
    private let repository: any CourseRepository
    private let router: any CatalogExternalRouter

    init(courseID: UUID, repository: any CourseRepository, router: any CatalogExternalRouter) {
        self.courseID = courseID
        self.repository = repository
        self.router = router
    }

    var nextLesson: ContinueWatching? {
        guard case .loaded(_, let lessons) = state else { return nil }
        return lessons.first { !$0.isCompleted }
    }

    func load() async {
        state = .loading
        do {
            let course = try await repository.fetchCourseDetails(with: courseID)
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
            state = .loaded(course, lessons)
        } catch {
            if !Task.isCancelled {
                state = .error
            }
        }
    }

    func continueCourse() {
        guard let nextLesson else { return }
        select(nextLesson)
    }

    func select(_ lesson: ContinueWatching) {
        router.openLessonPlayer(for: lesson)
    }
}
