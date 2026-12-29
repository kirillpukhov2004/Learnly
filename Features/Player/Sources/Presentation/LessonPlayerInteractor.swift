import AVFoundation

@MainActor
final class LessonPlayerInteractor {
    let player = AVPlayer()

    func prepare(url: URL, quality: LessonQuality) {
        let item = AVPlayerItem(url: url)
        item.preferredPeakBitRate = quality.peakBitRate
        player.replaceCurrentItem(with: item)
    }

    func seek(to seconds: Double) {
        let time = CMTime(seconds: seconds, preferredTimescale: 600)
        player.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero)
    }
}
