//
//  AuthPresenter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

// swiftlint:disable file_length

import Foundation
import Observation
import AuthenticationInterface
import NetworkingInterface
import AuthInterface

// MARK: - AuthMode

enum AuthMode: String, CaseIterable, Hashable {
    case login
    case signup
}

extension AuthMode {
    var segmentTitle: String {
        switch self {
        case .login:
            return "Log In"
        case .signup:
            return "Sign Up"
        }
    }

    var navigationTitle: String {
        switch self {
        case .login:
            return "Welcome Back"
        case .signup:
            return "Create Account"
        }
    }

    var subtitle: String {
        switch self {
        case .login:
            return "Sign in to continue your learning journey."
        case .signup:
            return "Create an account to start learning with Learnly."
        }
    }

    var submitButtonTitle: String {
        switch self {
        case .login:
            return "Log In"
        case .signup:
            return "Create Account"
        }
    }

    var loadingButtonTitle: String {
        switch self {
        case .login:
            return "Logging In..."
        case .signup:
            return "Creating Account..."
        }
    }
}

// MARK: - AuthField

enum AuthField: Hashable {
    case name
    case email
    case password
}

// MARK: - AuthPresenter

@MainActor
@Observable
final class AuthPresenter {
    // MARK: - Constants

    static let minimumPasswordLength = 8
    static let maximumPasswordLength = 72
    static let maximumNameLength = 50

    // MARK: - Dependencies

    private let interactor: AuthInteractor
    private let router: AuthRouter
    private let emailValidator = EmailValidator()

    // MARK: - Form State

    var selectedAuthMode: AuthMode = .login {
        didSet {
            guard oldValue != selectedAuthMode else { return }
            hasAttemptedSubmit = false
            touchedFields.removeAll()
            clearTransientFeedback()
        }
    }

    var name: String = "" {
        didSet {
            guard oldValue != name else { return }
            clearTransientFeedback()
        }
    }

    var email: String = "" {
        didSet {
            guard oldValue != email else { return }
            clearTransientFeedback()
        }
    }

    var password: String = "" {
        didSet {
            guard oldValue != password else { return }
            clearTransientFeedback()
        }
    }

    // MARK: - UI State

    private(set) var isLoading = false
    private(set) var isOAuthLoading = false
    var isAnyAuthInProgress: Bool {
        isLoading || isOAuthLoading
    }

    private(set) var submissionError: String?
    private(set) var noticeMessage: String?
    private(set) var shouldOfferSwitchToLogin = false

    private var touchedFields: Set<AuthField> = []
    private var hasAttemptedSubmit = false

    @ObservationIgnored
    private var submitTask: Task<Void, Never>?

    // MARK: - Lifecycle

    init(interactor: AuthInteractor, router: AuthRouter) {
        self.interactor = interactor
        self.router = router
    }

    // MARK: - Validation State

    var nameError: String? {
        guard selectedAuthMode == .signup, shouldShowError(for: .name) else { return nil }
        return validateName()
    }

    var emailError: String? {
        guard shouldShowError(for: .email) else { return nil }
        return validateEmail()
    }

    var passwordError: String? {
        guard shouldShowError(for: .password) else { return nil }
        return validatePassword()
    }

    var isFormValid: Bool {
        firstInvalidField == nil
    }

    var isOAuthDisabled: Bool {
        isAnyAuthInProgress
    }

    var isSubmitDisabled: Bool {
        isAnyAuthInProgress || !isFormValid
    }

    // MARK: - Actions

    func loadNotice() async {
        guard let notice = await interactor.consumeNotice() else { return }
        switch notice {
        case .resettingPassword:
            noticeMessage = "Email has been sent."
        case .accountDeleted:
            noticeMessage = "Your account has been deleted."
        }
    }

    func dismissNotice() {
        noticeMessage = nil
    }

    func switchToLoginWithCurrentEmail() {
        selectedAuthMode = .login
        password = ""
        clearTransientFeedback()
    }

    func didEndEditing(_ field: AuthField) {
        let value: String
        switch field {
        case .name:
            value = name
        case .email:
            value = email
        case .password:
            value = password
        }

        if !value.isEmpty {
            touchedFields.insert(field)
        }
    }

    func forgotPassword() {
        router.openForgotPassword(initialEmail: email)
    }

    @discardableResult
    func submit() -> AuthField? {
        guard !isAnyAuthInProgress else { return nil }

        hasAttemptedSubmit = true
        clearTransientFeedback()

        if let invalidField = firstInvalidField {
            return invalidField
        }

        let mode = selectedAuthMode
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let optionalName = trimmedName.isEmpty ? nil : trimmedName
        let currentPassword = password

        isLoading = true
        submitTask?.cancel()
        submitTask = Task { [weak self] in
            await self?.performSubmit(
                mode: mode,
                email: trimmedEmail,
                password: currentPassword,
                name: optionalName
            )
        }

        return nil
    }

    func logInWithGitHub() {
        guard !isAnyAuthInProgress else { return }

        clearTransientFeedback()
        isOAuthLoading = true
        submitTask?.cancel()
        submitTask = Task { [weak self] in
            await self?.performGitHubLogin()
        }
    }

    func cancelSubmission() {
        submitTask?.cancel()
        submitTask = nil
    }
}

// MARK: - Submission & Error Handling

private extension AuthPresenter {
    func performSubmit(
        mode: AuthMode,
        email: String,
        password: String,
        name: String?
    ) async {
        defer {
            submitTask = nil
            isLoading = false
        }

        do {
            switch mode {
            case .login:
                try await interactor.login(email: email, password: password)
            case .signup:
                try await interactor.signup(email: email, password: password, name: name)
            }
        } catch is CancellationError {
            return
        } catch {
            handleSubmissionError(error, mode: mode)
        }
    }

    func performGitHubLogin() async {
        defer {
            submitTask = nil
            isOAuthLoading = false
        }

        do {
            try await interactor.loginWithGitHub()
        } catch is CancellationError {
            return
        } catch OAuthError.cancelled {
            return
        } catch {
            handleOAuthError(error)
        }
    }

    func handleOAuthError(_ error: any Error) {
        if let apiError = error as? APIClientError {
            switch apiError {
            case .server(let statusCode, let reason):
                let trimmed = reason.trimmingCharacters(in: .whitespacesAndNewlines)
                switch statusCode {
                case 501:
                    submissionError = "GitHub sign-in is currently unavailable."
                case 400:
                    submissionError = trimmed.isEmpty
                    ? "GitHub sign-in expired or failed. Please try again."
                    : trimmed
                default:
                    submissionError = trimmed.isEmpty
                    ? "Something went wrong. Please try again."
                    : trimmed
                }
            case .decoding:
                submissionError = apiError.localizedDescription
            }
            return
        }

        if let oauthError = error as? OAuthError {
            switch oauthError {
            case .cancelled:
                return
            case .providerError(let message):
                let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
                submissionError = trimmed.isEmpty
                ? "GitHub sign-in failed. Please try again."
                : trimmed
            case .invalidAuthorizeURL,
                    .presentationContextUnavailable,
                    .failedToStartSession,
                    .missingAuthorizationCode,
                    .pkceGenerationFailed:
                submissionError = "Could not complete GitHub sign-in. Please try again."
            }
            return
        }

        submissionError = error.localizedDescription
    }

    func clearTransientFeedback() {
        submissionError = nil
        shouldOfferSwitchToLogin = false
        noticeMessage = nil
    }

    // MARK: - Validation

    var firstInvalidField: AuthField? {
        if selectedAuthMode == .signup, validateName() != nil {
            return .name
        }
        if validateEmail() != nil {
            return .email
        }
        if validatePassword() != nil {
            return .password
        }
        return nil
    }

    func shouldShowError(for field: AuthField) -> Bool {
        hasAttemptedSubmit || touchedFields.contains(field)
    }

    func validateName() -> String? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if trimmed.count > Self.maximumNameLength {
            return "Name must be \(Self.maximumNameLength) characters or fewer."
        }
        return nil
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

    func validatePassword() -> String? {
        if password.isEmpty {
            return selectedAuthMode == .signup
                ? "Please enter a password."
                : "Please enter your password."
        }
        if selectedAuthMode == .signup,
           !(Self.minimumPasswordLength...Self.maximumPasswordLength).contains(password.count) {
            return "Password must be \(Self.minimumPasswordLength)–\(Self.maximumPasswordLength) characters."
        }
        return nil
    }

    func handleSubmissionError(_ error: any Error, mode: AuthMode) {
        if let apiError = error as? APIClientError {
            switch apiError {
            case .server(let statusCode, let reason):
                let trimmed = reason.trimmingCharacters(in: .whitespacesAndNewlines)
                switch (statusCode, mode) {
                case (401, .login):
                    submissionError = "Incorrect email or password."
                case (409, .signup):
                    submissionError = "An account with this email already exists."
                    shouldOfferSwitchToLogin = true
                case (400, _):
                    submissionError = trimmed.isEmpty
                        ? "Please check the entered information and try again."
                        : trimmed
                default:
                    submissionError = trimmed.isEmpty
                        ? "Something went wrong. Please try again."
                        : trimmed
                }
            case .decoding:
                submissionError = apiError.localizedDescription
            }
            return
        }
        submissionError = error.localizedDescription
    }
}
