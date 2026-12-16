//
//  ForgotPasswordPresenter.swift
//  Auth
//
//  Created by Kirill Pukhov on 16.12.2026.
//

import Observation

@MainActor
@Observable
final class ForgotPasswordPresenter {
    private let interactor: ForgotPasswordInteractor
    private let router: ForgotPasswordRouter

    private let emailValidator = EmailValidator()

    var email: String = ""
    var emailError: String? = nil
    var submissionError: String? = nil
    
    var isLoading: Bool = false
    private var isEmailValid: Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return emailValidator.isValid(trimmed)
    }
    var isSubmitDisabled: Bool {
        return isLoading || !isEmailValid
    }

    @ObservationIgnored
    private var submitTask: Task<Void, any Error>? = nil

    init(interactor: ForgotPasswordInteractor, router: ForgotPasswordRouter) {
        self.interactor = interactor
        self.router = router
    }

    func submit() {
        guard !isLoading else { return }

        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        submitTask?.cancel()
        submitTask = Task {
            defer {
                submitTask = nil
                isLoading = false
            }

            isLoading = true
            do {
                try await interactor.forgotPassword(email: trimmed)
                router.close()
            } catch is CancellationError {
                return
            } catch {
                handleSubmissionError(error)
            }
        }
    }

    func cancelSubmission() {
        submitTask?.cancel()
        submitTask = nil
    }

    private func handleSubmissionError(_ error: any Error) {
        submissionError = error.localizedDescription
    }
}
