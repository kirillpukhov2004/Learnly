import Observation

@MainActor
@Observable
final class LessonPlayerRouter {
    var isFullScreen = false

    func toggleFullScreen() {
        isFullScreen.toggle()
    }
}
