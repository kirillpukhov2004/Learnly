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
    var emailError: String? {
        guard email != "" else { return nil }
        return validateEmail()
    }
    var code: String = "" {
        didSet {
            guard oldValue != code else { return }
            submissionError = nil
        }
    }
    var submissionError: String?

    private(set) var isCodeSent: Bool = false
    var isLoading: Bool = false
    private var isEmailValid: Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return emailValidator.isValid(trimmed)
    }
    var isSubmitDisabled: Bool {
        return isLoading || !isEmailValid
    }
    var isContinueDisabled: Bool {
        return isLoading || code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    @ObservationIgnored
    private var submitTask: Task<Void, any Error>?

    init(
        interactor: ForgotPasswordInteractor,
        router: ForgotPasswordRouter,
        initialEmail: String = ""
    ) {
        self.interactor = interactor
        self.router = router
        self.email = initialEmail
    }

    func submit() {
        guard !isLoading else { return }

        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        submissionError = nil
        submitTask?.cancel()
        submitTask = Task {
            defer {
                submitTask = nil
                isLoading = false
            }

            isLoading = true
            do {
                try await interactor.forgotPassword(email: trimmed)
                isCodeSent = true
            } catch is CancellationError {
                return
            } catch {
                handleSubmissionError(error)
            }
        }
    }

    func submitCode() {
        let trimmedCode = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedCode.isEmpty else { return }
        router.openResetPassword(token: trimmedCode)
    }

    func cancelSubmission() {
        submitTask?.cancel()
        submitTask = nil
    }

    func validateEmail() -> String? {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return "Please enter your email."
        }
        if !emailValidator.isValid(trimmed) {
            return "Please enter a valid email address."
        }
        return nil
    }

    private func handleSubmissionError(_ error: any Error) {
        submissionError = error.localizedDescription
    }
}
