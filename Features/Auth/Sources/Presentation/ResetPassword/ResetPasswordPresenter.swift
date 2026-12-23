//
//  ResetPasswordPresenter.swift
//  Auth
//
//  Created by Kirill Pukhov on 16.12.2026.
//

import Foundation
import Observation
import NetworkingInterface

@MainActor
@Observable
final class ResetPasswordPresenter {
    // MARK: - Constants

    static let minimumPasswordLength = 8
    static let maximumPasswordLength = 72

    // MARK: - Dependencies

    private let interactor: ResetPasswordInteractor
    private let router: ResetPasswordRouter
    private let token: String

    // MARK: - Form State

    var newPassword: String = "" {
        didSet {
            guard oldValue != newPassword else { return }
            submissionError = nil
        }
    }

    var confirmPassword: String = "" {
        didSet {
            guard oldValue != confirmPassword else { return }
            submissionError = nil
        }
    }

    // MARK: - UI State

    private(set) var isLoading = false
    private(set) var submissionError: String?

    @ObservationIgnored
    private var submitTask: Task<Void, Never>?

    // MARK: - Lifecycle

    init(
        interactor: ResetPasswordInteractor,
        router: ResetPasswordRouter,
        token: String
    ) {
        self.interactor = interactor
        self.router = router
        self.token = token
    }

    // MARK: - Validation State

    var newPasswordError: String? {
        guard !newPassword.isEmpty,
              !(Self.minimumPasswordLength...Self.maximumPasswordLength).contains(newPassword.count) else {
            return nil
        }
        return "Password must be \(Self.minimumPasswordLength)–\(Self.maximumPasswordLength) characters."
    }

    var confirmPasswordError: String? {
        guard !confirmPassword.isEmpty, confirmPassword != newPassword else {
            return nil
        }
        return "Passwords do not match."
    }

    var isSubmitDisabled: Bool {
        isLoading
            || !(Self.minimumPasswordLength...Self.maximumPasswordLength).contains(newPassword.count)
            || confirmPassword != newPassword
    }

    // MARK: - Actions

    func submit() {
        guard !isLoading else { return }

        let trimmedToken = token.trimmingCharacters(in: .whitespacesAndNewlines)
        let currentPassword = newPassword

        submissionError = nil
        isLoading = true
        submitTask?.cancel()
        submitTask = Task { [weak self] in
            await self?.performSubmit(token: trimmedToken, newPassword: currentPassword)
        }
    }

    func cancelSubmission() {
        submitTask?.cancel()
        submitTask = nil
    }
}

// MARK: - Submission & Error Handling

private extension ResetPasswordPresenter {
    func performSubmit(token: String, newPassword: String) async {
        defer {
            submitTask = nil
            isLoading = false
        }

        do {
            try await interactor.resetPassword(token: token, newPassword: newPassword)
            router.finish()
        } catch is CancellationError {
            return
        } catch {
            handleSubmissionError(error)
        }
    }

    func handleSubmissionError(_ error: any Error) {
        if let apiError = error as? APIClientError {
            switch apiError {
            case .server(let statusCode, let reason):
                let trimmed = reason.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    submissionError = trimmed
                } else if [400, 401, 410].contains(statusCode) {
                    submissionError = "The reset code is invalid or has expired. Please request a new one."
                } else {
                    submissionError = "Something went wrong. Please try again."
                }
            case .decoding:
                submissionError = apiError.localizedDescription
            }
            return
        }
        submissionError = error.localizedDescription
    }
}
