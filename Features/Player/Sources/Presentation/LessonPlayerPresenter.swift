import AVFoundation
import CoreModels
import Observation

@MainActor
@Observable
final class LessonPlayerPresenter {
    private let interactor: LessonPlayerInteractor
    let router: LessonPlayerRouter
    var player: AVPlayer { interactor.player }

    init(interactor: LessonPlayerInteractor = .init(), router: LessonPlayerRouter = .init()) {
        self.interactor = interactor
        self.router = router
    }

    private(set) var isPlaying = false
    private(set) var isBuffering = false
    private(set) var hasFailed = false
    private(set) var hasEnded = false
    private var itemObserver: NSKeyValueObservation?
    private var notifications: [any NSObjectProtocol] = []
    private var observationID = UUID()
    private(set) var position = 0.0
    private(set) var duration = 0.0
    private var timeObserver: Any?
    private var statusObserver: NSKeyValueObservation?

    var speed: Float = 1 {
        didSet {
            player.defaultRate = speed
            if player.rate != 0 { player.rate = speed }
        }
    }

    var quality = LessonQuality.automatic {
        didSet { player.currentItem?.preferredPeakBitRate = quality.peakBitRate }
    }

    func start(_ lesson: ContinueWatching) {
        guard let url = lesson.hlsURL, timeObserver == nil else { return }
        if player.currentItem == nil {
            interactor.prepare(url: url, quality: quality)
            duration = Double(max(0, lesson.durationSeconds))
            if !lesson.isCompleted && lesson.positionSeconds > 0 {
                seek(to: Double(lesson.positionSeconds))
            }
        }

        guard let item = player.currentItem else { return }
        let id = observationID
        statusObserver = player.observe(\.timeControlStatus, options: [.initial, .new]) { [weak self] _, _ in
            Task { @MainActor in self?.updateStatus(id: id) }
        }
        itemObserver = item.observe(\.status, options: [.initial, .new]) { [weak self] _, _ in
            Task { @MainActor in self?.updateStatus(id: id) }
        }
        let center = NotificationCenter.default
        notifications = [
            center.addObserver(
                forName: AVPlayerItem.didPlayToEndTimeNotification, object: item, queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, self.observationID == id else { return }
                    self.hasEnded = true
                    self.isPlaying = false
                    self.isBuffering = false
                }
            },
            center.addObserver(
                forName: AVPlayerItem.failedToPlayToEndTimeNotification, object: item, queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, self.observationID == id else { return }
                    self.markFailed()
                }
            }
        ]
        let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                if self?.observationID == id { self?.updateProgress() }
            }
        }
        if !hasEnded && !hasFailed { player.play() }
    }

    private func updateStatus(id: UUID) {
        guard id == observationID, !hasFailed else { return }
        if player.currentItem?.status == .failed {
            markFailed()
            return
        }
        isPlaying = !hasEnded && player.timeControlStatus != .paused
        isBuffering = isPlaying && player.timeControlStatus == .waitingToPlayAtSpecifiedRate
    }

    private func markFailed() {
        hasFailed = true
        isPlaying = false
        isBuffering = false
        player.pause()
    }

    func retry(_ lesson: ContinueWatching) {
        let resumePosition = position
        stop()
        player.replaceCurrentItem(with: nil)
        hasFailed = false
        hasEnded = false
        start(lesson)
        seek(to: resumePosition)
    }

    func stop() {
        observationID = UUID()
        itemObserver = nil
        notifications.forEach { NotificationCenter.default.removeObserver($0) }
        notifications.removeAll()
        isBuffering = false
        player.pause()
        statusObserver = nil
        if let timeObserver {
            player.removeTimeObserver(timeObserver)
            self.timeObserver = nil
        }
        isPlaying = false
    }

    func togglePlayback() {
        guard !hasFailed else { return }
        if hasEnded || player.timeControlStatus == .paused {
            if hasEnded || (duration > 0 && position >= duration) {
                seek(to: 0)
            }
            player.play()
        } else {
            player.pause()
        }
    }

    func skip(by seconds: Double) {
        let current = player.currentTime().seconds
        seek(to: (current.isFinite ? current : position) + seconds)
    }

    func seek(to seconds: Double) {
        guard seconds.isFinite else { return }
        hasEnded = false
        position = max(0, duration > 0 ? min(seconds, duration) : seconds)
        interactor.seek(to: position)
    }

    private func updateProgress() {
        if let length = player.currentItem?.duration.seconds, length.isFinite, length > 0 {
            duration = length
        }
        let current = player.currentTime().seconds
        if current.isFinite { position = max(0, current) }
    }
}
