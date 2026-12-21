//
//  ProfilePresenter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 07.12.2026.
//

import Foundation
import Observation
import CoreModels
import NetworkingInterface
import ProfileInterface

// MARK: - State Types

enum ContinueWatchingSectionState: Equatable {
    case loaded([ContinueWatching])
    case error(String)
}

struct ProfileContent: Equatable {
    var user: User
    var continueWatching: ContinueWatchingSectionState
}

enum ProfileViewState: Equatable {
    case loading
    case loaded(ProfileContent)
    case error(String)
}

// MARK: - ProfilePresenter

@MainActor
@Observable
final class ProfilePresenter {
    // MARK: - Constants

    static let minimumNameLength = 1
    static let maximumNameLength = 50

    // MARK: - Dependencies

    private let interactor: ProfileInteractor
    private let router: ProfileRouter

    // MARK: - State

    private(set) var state: ProfileViewState = .loading

    var isEditNameSheetPresented = false
    var editedName = "" {
        didSet {
            if oldValue != editedName, editNameError != nil {
                editNameError = nil
            }
        }
    }
    private(set) var isSavingName = false
    private(set) var editNameError: String?

    var isAvatarActionSheetPresented = false
    var isPhotoPickerPresented = false
    private(set) var isUploadingAvatar = false
    private(set) var avatarUploadProgress: Double = 0
    private(set) var isDeletingAvatar = false

    var isLogOutConfirmationPresented = false
    var isDeleteAccountConfirmationPresented = false
    private(set) var isLoggingOut = false
    private(set) var isDeletingAccount = false

    var alertMessage: String?

    // MARK: - Lifecycle

    init(interactor: ProfileInteractor, router: ProfileRouter) {
        self.interactor = interactor
        self.router = router
    }

    // MARK: - Computed Properties

    var currentUser: User? {
        guard case .loaded(let content) = state else { return nil }
        return content.user
    }

    var trimmedEditedName: String {
        editedName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canSaveName: Bool {
        guard let currentUser, !isSavingName else { return false }
        let trimmed = trimmedEditedName
        return (Self.minimumNameLength...Self.maximumNameLength).contains(trimmed.count)
            && trimmed != currentUser.name
    }

    var isAvatarBusy: Bool {
        isUploadingAvatar || isDeletingAvatar
    }

    var isAccountActionInProgress: Bool {
        isLoggingOut || isDeletingAccount
    }

    var canDeleteCurrentAvatar: Bool {
        currentUser?.avatarURL != nil
    }

    func dismissAlert() {
        alertMessage = nil
    }
}

// MARK: - Loading & Refresh

extension ProfilePresenter {
    func loadIfNeeded() async {
        guard case .loading = state else { return }
        await fetchInitialData()
    }

    func reload() async {
        state = .loading
        await fetchInitialData()
    }

    func refresh() async {
        do {
            let result = try await interactor.loadProfileData()
            state = .loaded(makeProfileContent(from: result))
            if case .failure(let error) = result.continueWatchingResult {
                await handleAuthErrorIfNeeded(error)
            }
        } catch {
            if shouldIgnoreError(error) { return }
            await handleAuthErrorIfNeeded(error)
            if case .loaded = state {
                alertMessage = userFacingMessage(for: error)
            } else {
                state = .error(userFacingMessage(for: error))
            }
        }
    }

    func retryContinueWatching() async {
        guard case .loaded = state else { return }
        let result = await interactor.fetchContinueWatchingResult()
        switch result {
        case .success(let items):
            updateContinueWatching(.loaded(items))
        case .failure(let error):
            if shouldIgnoreError(error) { return }
            await handleAuthErrorIfNeeded(error)
            updateContinueWatching(.error(userFacingMessage(for: error)))
        }
    }
}

// MARK: - Edit Name

extension ProfilePresenter {
    func presentEditName() {
        guard let user = currentUser, !isAccountActionInProgress else { return }
        editedName = user.name
        editNameError = nil
        isEditNameSheetPresented = true
    }

    func saveName() async {
        guard canSaveName else { return }
        let newName = trimmedEditedName
        isSavingName = true
        editNameError = nil
        defer { isSavingName = false }

        do {
            let updatedUser = try await interactor.updateName(newName)
            updateUser(updatedUser)
            isEditNameSheetPresented = false
        } catch {
            if shouldIgnoreError(error) { return }
            await handleAuthErrorIfNeeded(error)
            editNameError = userFacingMessage(for: error)
        }
    }
}

// MARK: - Avatar

extension ProfilePresenter {
    func didTapAvatar() {
        guard currentUser != nil, !isAvatarBusy, !isAccountActionInProgress else { return }
        isAvatarActionSheetPresented = true
    }

    func choosePhotoFromLibrary() {
        guard !isAvatarBusy, !isAccountActionInProgress else { return }
        isPhotoPickerPresented = true
    }

    func didPickPhotoData(_ data: Data?) async {
        guard let data, !isAvatarBusy, !isAccountActionInProgress else { return }
        isUploadingAvatar = true
        avatarUploadProgress = 0
        defer {
            isUploadingAvatar = false
            avatarUploadProgress = 0
        }

        do {
            let uploadTask = try await interactor.prepareAndUploadAvatar(rawData: data)
            let progressMonitor = Task { [weak self] in
                for await progress in uploadTask.progressStream {
                    self?.avatarUploadProgress = progress.fractionCompleted
                }
            }
            defer { progressMonitor.cancel() }
            let updatedUser = try await uploadTask.value
            updateUser(updatedUser)
        } catch {
            if shouldIgnoreError(error) { return }
            await handleAuthErrorIfNeeded(error)
            alertMessage = avatarErrorMessage(for: error)
        }
    }

    func deleteAvatar() async {
        guard !isAvatarBusy, !isAccountActionInProgress else { return }
        isDeletingAvatar = true
        defer { isDeletingAvatar = false }

        do {
            let updatedUser = try await interactor.deleteAvatar()
            updateUser(updatedUser)
        } catch {
            if shouldIgnoreError(error) { return }
            await handleAuthErrorIfNeeded(error)
            alertMessage = userFacingMessage(for: error)
        }
    }
}

// MARK: - Navigation

extension ProfilePresenter {
    func didSelectLesson(_ item: ContinueWatching) {
        router.openLessonPlayer(for: item)
    }

    func didTapExploreCourses() {
        router.openCatalog()
    }
}

// MARK: - Account Management

extension ProfilePresenter {
    func didTapLogOut() {
        guard !isAccountActionInProgress else { return }
        isLogOutConfirmationPresented = true
    }

    func confirmLogOut() async {
        guard !isAccountActionInProgress else { return }
        isLoggingOut = true
        defer { isLoggingOut = false }
        try? await interactor.logOut()
    }

    func didTapDeleteAccount() {
        guard !isAccountActionInProgress else { return }
        isDeleteAccountConfirmationPresented = true
    }

    func confirmDeleteAccount() async {
        guard !isAccountActionInProgress else { return }
        isDeletingAccount = true
        defer { isDeletingAccount = false }

        do {
            try await interactor.deleteAccount()
        } catch {
            if shouldIgnoreError(error) { return }
            await handleAuthErrorIfNeeded(error)
            alertMessage = "Could not delete your account. \(userFacingMessage(for: error))"
        }
    }
}

// MARK: - Private Helpers

private extension ProfilePresenter {
    func fetchInitialData() async {
        do {
            let result = try await interactor.loadProfileData()
            state = .loaded(makeProfileContent(from: result))
            if case .failure(let error) = result.continueWatchingResult {
                await handleAuthErrorIfNeeded(error)
            }
        } catch {
            if shouldIgnoreError(error) { return }
            await handleAuthErrorIfNeeded(error)
            state = .error(userFacingMessage(for: error))
        }
    }

    func makeProfileContent(from result: ProfileLoadResult) -> ProfileContent {
        let sectionState: ContinueWatchingSectionState = switch result.continueWatchingResult {
        case .success(let items):
            .loaded(items)
        case .failure(let error):
            .error(userFacingMessage(for: error))
        }
        return ProfileContent(user: result.user, continueWatching: sectionState)
    }

    func updateUser(_ updatedUser: User) {
        guard case .loaded(var content) = state else { return }
        content.user = updatedUser
        state = .loaded(content)
    }

    func updateContinueWatching(_ sectionState: ContinueWatchingSectionState) {
        guard case .loaded(var content) = state else { return }
        content.continueWatching = sectionState
        state = .loaded(content)
    }

    func shouldIgnoreError(_ error: any Error) -> Bool {
        error is CancellationError
    }

    func handleAuthErrorIfNeeded(_ error: any Error) async {
        if case HTTPClientError.authenticationRequired = error {
            await interactor.invalidateSession()
        }
    }

    func avatarErrorMessage(for error: any Error) -> String {
        if error is AvatarImageProcessingError {
            return "Only JPEG and PNG images up to 2 MB are supported."
        }
        if case APIClientError.server(let statusCode, _) = error,
           statusCode == 413 || statusCode == 415 {
            return "Only JPEG and PNG images up to 2 MB are supported."
        }
        return userFacingMessage(for: error)
    }

    func userFacingMessage(for error: any Error) -> String {
        if let apiError = error as? APIClientError {
            switch apiError {
            case .server(_, let reason):
                let trimmed = reason.trimmingCharacters(in: .whitespacesAndNewlines)
                return trimmed.isEmpty ? "Something went wrong. Please try again." : trimmed
            case .decoding:
                return apiError.localizedDescription
            }
        }
        return error.localizedDescription
    }
}
