import CatalogInterface
import CoreModels

@MainActor
struct CourseRouter {
    let externalRouter: any CatalogExternalRouter

    func showLesson(_ lesson: ContinueWatching) {
        externalRouter.openLessonPlayer(for: lesson)
    }
}
