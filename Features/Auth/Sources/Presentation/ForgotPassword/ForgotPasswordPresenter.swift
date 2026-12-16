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

    var email: String = ""
    var submissionError: String? = nil
    
    var isLoading: Bool = false
    var isSubmitDisabled: Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return isLoading || !isValidEmail(trimmed)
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

extension ForgotPasswordPresenter {
    private func isValidEmail(_ value: String) -> Bool {
        let emailRegexPattern = /[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/
        return value.wholeMatch(of: emailRegexPattern) != nil
    }
}
