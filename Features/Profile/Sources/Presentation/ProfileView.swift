//
//  ProfileView.swift
//  Learnly
//
//  Created by Kirill Pukhov on 27.11.2026.
//

import PhotosUI
import SwiftUI

struct ProfileView: View {
    @State private var presenter: ProfilePresenter
    @State private var selectedPhotoItem: PhotosPickerItem?

    // MARK: - Lifecycle

    init(presenter: ProfilePresenter) {
        self._presenter = State(initialValue: presenter)
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            contentView
                .navigationTitle("Profile")
                .task { await presenter.loadIfNeeded() }

            if presenter.isDeletingAccount {
                deletingOverlay
            }
        }
        .sheet(isPresented: $presenter.isEditNameSheetPresented) {
            EditNameSheet(presenter: presenter)
        }
        .confirmationDialog(
            "Profile Photo",
            isPresented: $presenter.isAvatarActionSheetPresented,
            titleVisibility: .visible
        ) {
            avatarDialogActions
        }
        .photosPicker(
            isPresented: $presenter.isPhotoPickerPresented,
            selection: $selectedPhotoItem,
            matching: .images
        )
        .onChange(of: selectedPhotoItem) { _, newItem in
            handleSelectedPhoto(newItem)
        }
        .alert("Log Out?", isPresented: $presenter.isLogOutConfirmationPresented) {
            logOutAlertActions
        } message: {
            Text("You will need to sign in again to access your courses and profile.")
        }
        .alert("Delete Account?", isPresented: $presenter.isDeleteAccountConfirmationPresented) {
            deleteAccountAlertActions
        } message: {
            Text(
                "This will permanently delete your profile, course progress, chat messages, "
                    + "uploaded shorts, likes, and all files (avatar and videos). This action cannot be undone."
            )
        }
        .alert("Error", isPresented: isErrorAlertPresented) {
            Button("OK", role: .cancel) {
                presenter.dismissAlert()
            }
        } message: {
            Text(presenter.alertMessage ?? "")
        }
    }
}

// MARK: - Content Views

private extension ProfileView {
    @ViewBuilder
    var contentView: some View {
        switch presenter.state {
        case .loading:
            ProfileSkeletonView()
        case .error(let message):
            errorView(message: message)
        case .loaded(let content):
            loadedScrollView(content: content)
        }
    }

    func errorView(message: String) -> some View {
        ContentUnavailableView {
            Label("Could Not Load Profile", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
        } actions: {
            HStack(spacing: 12) {
                Button("Retry") {
                    Task { await presenter.reload() }
                }
                .buttonStyle(.borderedProminent)

                Button("Log Out", role: .destructive) {
                    presenter.didTapLogOut()
                }
                .buttonStyle(.bordered)
                .disabled(presenter.isAccountActionInProgress)
            }
        }
    }

    func loadedScrollView(content: ProfileContent) -> some View {
        ScrollView {
            VStack(spacing: 24) {
                ProfileHeaderView(
                    user: content.user,
                    isAvatarBusy: presenter.isAvatarBusy,
                    avatarUploadProgress: presenter.avatarUploadProgress,
                    isActionsDisabled: presenter.isAccountActionInProgress,
                    onTapAvatar: { presenter.didTapAvatar() },
                    onTapEditName: { presenter.presentEditName() }
                )

                ContinueWatchingSectionView(
                    state: content.continueWatching,
                    onSelectLesson: { presenter.didSelectLesson($0) },
                    onTapExploreCourses: { presenter.didTapExploreCourses() },
                    onRetry: { Task { await presenter.retryContinueWatching() } }
                )

                accountSection
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground))
        .refreshable {
            await presenter.refresh()
        }
    }

    var accountSection: some View {
        VStack(spacing: 1) {
            Button {
                presenter.didTapLogOut()
            } label: {
                HStack {
                    Label("Log Out", systemImage: "rectangle.portrait.and.arrow.right")
                    Spacer()
                    if presenter.isLoggingOut {
                        ProgressView()
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemGroupedBackground))
            }
            .tint(.primary)
            .disabled(presenter.isAccountActionInProgress)

            Button(role: .destructive) {
                presenter.didTapDeleteAccount()
            } label: {
                Label("Delete Account", systemImage: "trash")
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemGroupedBackground))
            }
            .disabled(presenter.isAccountActionInProgress)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    var deletingOverlay: some View {
        Color.black.opacity(0.35)
            .ignoresSafeArea()
            .overlay {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Deleting account...")
                        .font(.subheadline.weight(.medium))
                }
                .padding(24)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
            }
    }
}

// MARK: - Dialog & Alert Actions

private extension ProfileView {
    var isErrorAlertPresented: Binding<Bool> {
        Binding(
            get: { presenter.alertMessage != nil },
            set: { isPresented in
                if !isPresented { presenter.dismissAlert() }
            }
        )
    }

    @ViewBuilder
    var avatarDialogActions: some View {
        Button("Choose Photo from Library") {
            presenter.choosePhotoFromLibrary()
        }
        if presenter.canDeleteCurrentAvatar {
            Button("Remove Current Photo", role: .destructive) {
                Task { await presenter.deleteAvatar() }
            }
        }
        Button("Cancel", role: .cancel) {}
    }

    @ViewBuilder
    var logOutAlertActions: some View {
        Button("Cancel", role: .cancel) {}
        Button("Log Out", role: .destructive) {
            Task { await presenter.confirmLogOut() }
        }
    }

    @ViewBuilder
    var deleteAccountAlertActions: some View {
        Button("Cancel", role: .cancel) {}
        Button("Delete Account", role: .destructive) {
            Task { await presenter.confirmDeleteAccount() }
        }
    }
}

// MARK: - Media Helpers

private extension ProfileView {
    func handleSelectedPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        selectedPhotoItem = nil
        Task {
            do {
                let data = try await item.loadTransferable(type: Data.self)
                await presenter.didPickPhotoData(data)
            } catch {
                await presenter.didPickPhotoData(nil)
            }
        }
    }
}
