//
//  ContinueWatchingSectionView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import SwiftUI
import CoreModels

struct ContinueWatchingSectionView: View {
    let state: ContinueWatchingSectionState
    let onSelectLesson: (ContinueWatching) -> Void
    let onTapExploreCourses: () -> Void
    let onRetry: () -> Void

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Continue Watching")
                .font(.title3.weight(.semibold))

            switch state {
            case .loaded(let items):
                if items.isEmpty {
                    emptyStateCard
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 12) {
                            ForEach(items) { item in
                                Button {
                                    onSelectLesson(item)
                                } label: {
                                    ContinueWatchingCard(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            case .error(let message):
                errorStateCard(message: message)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func errorStateCard(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.title2)
                .foregroundStyle(.secondary)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Retry", action: onRetry)
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .padding(.horizontal, 16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private var emptyStateCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "play.rectangle.on.rectangle")
                .font(.title2)
                .foregroundStyle(.secondary)

            Text("You haven't started any lessons yet")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Explore Courses", action: onTapExploreCourses)
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .padding(.horizontal, 16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct ContinueWatchingCard: View {
    let item: ContinueWatching

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            coverImage

            VStack(alignment: .leading, spacing: 4) {
                Text(item.courseTitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Text(item.lessonTitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            ProgressView(value: item.progress)
                .tint(item.isCompleted ? .green : .accentColor)
        }
        .padding(12)
        .frame(width: 248)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private var coverImage: some View {
        ZStack(alignment: .topTrailing) {
            Group {
                if let coverURL = item.coverURL {
                    AsyncImage(url: coverURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        default:
                            coverPlaceholder
                        }
                    }
                } else {
                    coverPlaceholder
                }
            }
            .frame(height: 126)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 10))

            statusBadge
                .padding(8)
        }
    }

    private var coverPlaceholder: some View {
        LinearGradient(
            colors: [.accentColor.opacity(0.28), .accentColor.opacity(0.1)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay {
            Image(systemName: "play.tv")
                .font(.title2)
                .foregroundStyle(Color.accentColor)
        }
    }

    @ViewBuilder
    private var statusBadge: some View {
        if item.isCompleted {
            Label("Completed", systemImage: "checkmark.circle.fill")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.green, in: Capsule())
        } else if item.durationSeconds > 0 {
            Text("\(formattedTime(item.positionSeconds)) / \(formattedTime(item.durationSeconds))")
                .font(.caption2.weight(.medium).monospacedDigit())
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.black.opacity(0.65), in: Capsule())
        }
    }

    private func formattedTime(_ seconds: Int) -> String {
        let clamped = max(0, seconds)
        let minutes = clamped / 60
        let remainingSeconds = clamped % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }
}
