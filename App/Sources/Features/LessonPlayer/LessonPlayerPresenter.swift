import AVFoundation
import CoreModels
import Observation

@MainActor
@Observable
final class LessonPlayerPresenter {
    let player = AVPlayer()
    private(set) var isPlaying = false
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
            let item = AVPlayerItem(url: url)
            item.preferredPeakBitRate = quality.peakBitRate
            player.replaceCurrentItem(with: item)
            duration = Double(max(0, lesson.durationSeconds))
            if !lesson.isCompleted && lesson.positionSeconds > 0 {
                seek(to: Double(lesson.positionSeconds))
            }
        }

        statusObserver = player.observe(\.timeControlStatus, options: [.initial, .new]) { [weak self] _, _ in
            Task { @MainActor in
                guard let self else { return }
                self.isPlaying = self.player.timeControlStatus != .paused
            }
        }
        let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.updateProgress()
            }
        }
        player.play()
    }

    func stop() {
        player.pause()
        statusObserver = nil
        if let timeObserver {
            player.removeTimeObserver(timeObserver)
            self.timeObserver = nil
        }
        isPlaying = false
    }

    func togglePlayback() {
        if player.timeControlStatus == .paused {
            if duration > 0 && position >= duration {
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
        position = max(0, duration > 0 ? min(seconds, duration) : seconds)
        let time = CMTime(seconds: position, preferredTimescale: 600)
        player.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero)
    }

    private func updateProgress() {
        if let length = player.currentItem?.duration.seconds, length.isFinite, length > 0 {
            duration = length
        }
        let current = player.currentTime().seconds
        if current.isFinite { position = max(0, current) }
    }
}
