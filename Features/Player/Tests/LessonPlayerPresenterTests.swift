import AVFoundation
import CoreModels
import Testing
@testable import Player

@MainActor
struct LessonPlayerPresenterTests {
    private let lesson = ContinueWatching(
        lessonID: UUID(), lessonTitle: "Lesson", lessonPosition: 1, durationSeconds: 60,
        hlsURL: URL(fileURLWithPath: "/tmp/learnly-test.m3u8"), courseID: UUID(),
        courseTitle: "Course", coverURL: nil, positionSeconds: 15, isCompleted: false, updatedAt: nil
    )

    @Test
    func fullScreenKeepsPausedSessionAndSettings() throws {
        let presenter = LessonPlayerPresenter()
        presenter.start(lesson)
        defer { presenter.stop() }
        let item = try #require(presenter.player.currentItem)
        presenter.player.pause()
        presenter.speed = 1.5
        presenter.quality = .p720
        presenter.router.toggleFullScreen()
        #expect(presenter.router.isFullScreen)
        presenter.router.toggleFullScreen()
        presenter.start(lesson)
        #expect(!presenter.router.isFullScreen)
        #expect(presenter.player.currentItem === item)
        #expect(presenter.player.rate == 0)
        #expect(presenter.player.defaultRate == 1.5)
        #expect(item.preferredPeakBitRate == LessonQuality.p720.peakBitRate)
        #expect(presenter.position == 15)
    }

    @Test
    func resumesAndClampsSeeks() {
        let presenter = LessonPlayerPresenter()
        presenter.start(lesson)
        defer { presenter.stop() }
        #expect(presenter.position == 15)
        presenter.seek(to: -10)
        #expect(presenter.position == 0)
        presenter.seek(to: 75)
        #expect(presenter.position == 60)
    }

    @Test
    func selectedSpeedSurvivesPause() {
        let presenter = LessonPlayerPresenter()
        presenter.start(lesson)
        defer { presenter.stop() }
        presenter.speed = 1.5
        presenter.player.pause()
        #expect(presenter.player.rate == 0)
        presenter.togglePlayback()
        #expect(presenter.player.defaultRate == 1.5)
        #expect(presenter.player.rate == 1.5)
    }

    @Test
    func endNotificationRestartsEvenWhenPositionIsShortOfDuration() throws {
        let presenter = LessonPlayerPresenter()
        presenter.start(lesson)
        defer { presenter.stop() }
        let item = try #require(presenter.player.currentItem)
        presenter.seek(to: 59.92)
        NotificationCenter.default.post(name: AVPlayerItem.didPlayToEndTimeNotification, object: item)
        #expect(presenter.hasEnded)
        presenter.togglePlayback()
        #expect(presenter.position == 0)
        #expect(!presenter.hasEnded)
    }

    @Test
    func retryReplacesFailedItemAndIgnoresOldNotifications() throws {
        let presenter = LessonPlayerPresenter()
        presenter.start(lesson)
        defer { presenter.stop() }
        let old = try #require(presenter.player.currentItem)
        NotificationCenter.default.post(name: AVPlayerItem.failedToPlayToEndTimeNotification, object: old)
        #expect(presenter.hasFailed)
        presenter.retry(lesson)
        #expect(presenter.player.currentItem !== old)
        #expect(presenter.position == 15)
        NotificationCenter.default.post(name: AVPlayerItem.failedToPlayToEndTimeNotification, object: old)
        #expect(!presenter.hasFailed)
    }
}
