//
//  ProfileHeaderView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import SwiftUI
import CoreModels

struct ProfileHeaderView: View {
    let user: User
    let isAvatarBusy: Bool
    let avatarUploadProgress: Double
    let isActionsDisabled: Bool
    let onTapAvatar: () -> Void
    let onTapEditName: () -> Void

    // MARK: - Body

    var body: some View {
        VStack(spacing: 14) {
            avatarButton
            identityDetails
            metadataBadges
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Avatar

private extension ProfileHeaderView {
    var avatarButton: some View {
        Button(action: onTapAvatar) {
            ZStack(alignment: .bottomTrailing) {
                avatarContent
                    .frame(width: 88, height: 88)
                    .clipShape(Circle())
                    .overlay {
                        if isAvatarBusy {
                            avatarBusyOverlay
                        }
                    }

                Image(systemName: "camera.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(6)
                    .background(Color.accentColor, in: Circle())
                    .overlay(Circle().stroke(Color(.secondarySystemGroupedBackground), lineWidth: 2))
            }
        }
        .buttonStyle(.plain)
        .disabled(isAvatarBusy || isActionsDisabled)
        .accessibilityLabel("Change profile photo")
    }

    @ViewBuilder
    var avatarContent: some View {
        if let avatarURL = user.avatarURL {
            AsyncImage(url: avatarURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                default:
                    initialsFallback
                }
            }
        } else {
            initialsFallback
        }
    }

    var initialsFallback: some View {
        Circle()
            .fill(avatarColor)
            .overlay {
                Text(userInitial)
                    .font(.title.weight(.semibold))
                    .foregroundStyle(.white)
            }
    }

    var avatarBusyOverlay: some View {
        Circle()
            .fill(.black.opacity(0.45))
            .overlay {
                if avatarUploadProgress > 0 {
                    ProgressView(value: avatarUploadProgress)
                        .progressViewStyle(.circular)
                        .tint(.white)
                } else {
                    ProgressView()
                        .tint(.white)
                }
            }
    }

    // MARK: - Identity & Metadata

    var identityDetails: some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                Text(user.name)
                    .font(.title2.weight(.semibold))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)

                Button(action: onTapEditName) {
                    Image(systemName: "pencil")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.accentColor)
                }
                .buttonStyle(.borderless)
                .disabled(isActionsDisabled)
                .accessibilityLabel("Edit display name")
            }

            Text(user.email)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }

    @ViewBuilder
    var metadataBadges: some View {
        HStack(spacing: 8) {
            if let createdAt = user.createdAt {
                Text("Member since \(createdAt.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if user.isGitHubLinked {
                Label("GitHub", systemImage: "link")
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.primary.opacity(0.08), in: Capsule())
            }
        }
    }

    // MARK: - Helpers

    var userInitial: String {
        let trimmed = user.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let first = trimmed.first else { return "?" }
        return String(first).uppercased()
    }

    var avatarColor: Color {
        let palette: [Color] = [.blue, .indigo, .teal, .orange, .pink, .purple]
        let scalarSum = user.name.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return palette[scalarSum % palette.count]
    }
}
