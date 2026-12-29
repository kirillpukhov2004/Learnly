import SwiftUI

struct LessonControls: View {
    @Bindable var presenter: LessonPlayerPresenter
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @State private var isVisible = true
    @State private var showsSettings = false
    @State private var scrubPosition: Double?
    @State private var interaction = 0

    private var hideTimerID: Int? {
        guard presenter.isPlaying, isVisible, !showsSettings,
              scrubPosition == nil, !voiceOverEnabled else { return nil }
        return interaction
    }

    var body: some View {
        ZStack {
            Color.black.opacity(isVisible ? 0.4 : 0)
                .contentShape(Rectangle())
                .onTapGesture { isVisible.toggle() }

            if isVisible || voiceOverEnabled || presenter.isBuffering {
                transport
                VStack {
                    HStack {
                        Button {
                            presenter.router.toggleFullScreen()
                        } label: {
                            Image(systemName: presenter.router.isFullScreen
                                ? "arrow.down.right.and.arrow.up.left"
                                : "arrow.up.left.and.arrow.down.right")
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .accessibilityLabel(
                            presenter.router.isFullScreen ? Text("Exit full screen") : Text("Full screen")
                        )
                        Spacer()
                        settings
                    }
                    Spacer()
                    timeline
                }
                .padding(.horizontal, 12)
            }
        }
        .foregroundStyle(.white)
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.2), value: isVisible)
        .onChange(of: presenter.isPlaying) { _, playing in
            if !playing { isVisible = true }
        }
        .task(id: hideTimerID) {
            guard hideTimerID != nil else { return }
            do {
                try await Task.sleep(for: .seconds(3))
                isVisible = false
            } catch {
                // A new interaction or leaving the screen cancels the countdown.
            }
        }
    }

    private var transport: some View {
        HStack(spacing: 24) {
            Button {
                presenter.skip(by: -10)
                interaction += 1
            } label: {
                Label("Back 10 seconds", systemImage: "gobackward.10")
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }

            Button {
                presenter.togglePlayback()
                interaction += 1
            } label: {
                ZStack {
                    if presenter.isBuffering {
                        ProgressView().tint(.white).accessibilityLabel("Buffering")
                    } else {
                        Image(systemName: presenter.isPlaying ? "pause.fill" : "play.fill")
                    }
                }
                .frame(width: 56, height: 56)
                .background(.black.opacity(0.5), in: Circle())
                .contentShape(Rectangle())
            }
            .accessibilityLabel(presenter.isPlaying ? Text("Pause") : Text("Play"))

            Button {
                presenter.skip(by: 10)
                interaction += 1
            } label: {
                Label("Forward 10 seconds", systemImage: "goforward.10")
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
        }
        .labelStyle(.iconOnly)
        .font(.title2.bold())
    }

    private var settings: some View {
        Button {
            showsSettings = true
        } label: {
            HStack(spacing: 8) {
                Text("\(presenter.speed, format: .number)×")
                Text(presenter.quality.title)
                Image(systemName: "gearshape.fill")
            }
            .font(.subheadline.weight(.semibold))
            .frame(minHeight: 44)
        }
        .accessibilityLabel("Playback settings")
        .popover(isPresented: $showsSettings) {
            VStack(spacing: 16) {
                Picker("Speed", selection: $presenter.speed) {
                    ForEach([Float(0.5), 0.75, 1, 1.25, 1.5, 1.75, 2], id: \.self) { speed in
                        Text("\(speed, format: .number)×").tag(speed)
                    }
                }
                Picker("Quality", selection: $presenter.quality) {
                    ForEach(LessonQuality.allCases, id: \.self) { quality in
                        Text(quality.title).tag(quality)
                    }
                }
            }
            .pickerStyle(.menu)
            .foregroundStyle(.primary)
            .padding()
            .presentationCompactAdaptation(.popover)
        }
    }

    private var timeline: some View {
        HStack {
            Text(timeLabel(scrubPosition ?? presenter.position))
            Slider(
                value: Binding(
                    get: { scrubPosition ?? min(presenter.position, presenter.duration) },
                    set: { scrubPosition = $0 }
                ),
                in: 0...max(1, presenter.duration)
            ) { editing in
                if !editing, let scrubPosition {
                    presenter.seek(to: scrubPosition)
                    self.scrubPosition = nil
                }
            }
            .accessibilityLabel("Playback position")
            .disabled(presenter.duration <= 0)
            .tint(.white)
            Text(timeLabel(presenter.duration))
        }
        .font(.caption.monospacedDigit())
        .frame(minHeight: 44)
    }

    private func timeLabel(_ seconds: Double) -> String {
        Duration.seconds(Int(seconds)).formatted(.time(pattern: .minuteSecond))
    }
}
