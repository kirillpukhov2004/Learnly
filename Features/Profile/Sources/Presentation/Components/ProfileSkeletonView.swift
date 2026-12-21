//
//  ProfileSkeletonView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 08.12.2026.
//

import SwiftUI

struct ProfileSkeletonView: View {
    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerPlaceholder
                continueWatchingPlaceholder
                accountPlaceholder
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground))
        .redacted(reason: .placeholder)
    }
}

// MARK: - Placeholders

private extension ProfileSkeletonView {
    var headerPlaceholder: some View {
        VStack(spacing: 12) {
            Circle()
                .fill(Color(.systemGray5))
                .frame(width: 88, height: 88)

            Text("Placeholder Display Name")
                .font(.title2.weight(.semibold))

            Text("placeholder@learnly.test")
                .font(.subheadline)

            Text("Member since Oct 15, 2026")
                .font(.caption)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    var continueWatchingPlaceholder: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Continue Watching")
                .font(.title3.weight(.semibold))

            HStack(spacing: 12) {
                ForEach(0..<2, id: \.self) { _ in
                    VStack(alignment: .leading, spacing: 8) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(.systemGray5))
                            .frame(height: 120)

                        Text("SwiftUI Course Title")
                            .font(.caption)

                        Text("Lesson Title Placeholder")
                            .font(.subheadline.weight(.semibold))
                    }
                    .frame(width: 220)
                    .padding(10)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var accountPlaceholder: some View {
        VStack(spacing: 12) {
            Text("Log Out")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}
