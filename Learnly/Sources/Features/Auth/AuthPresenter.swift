//
//  AuthPresenter.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

import Foundation
import Observation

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

enum AuthField: Hashable {
    case name
    case email
    case password
}

@MainActor
@Observable
final class AuthPresenter {
    static let minimumPasswordLength = 8
    private static let emailPattern = #"^[A-Za-z0-9._%+-]+@([A-Za-z0-9-]+\.)+[A-Za-z]{2,64}$"#

    private let interactor: AuthInteractor
    private let router: AuthRouter

    var selectedAuthMode: AuthMode = .login {
        didSet {
            guard oldValue != selectedAuthMode else { return }
            hasAttemptedSubmit = false
            touchedFields.removeAll()
            submissionError = nil
        }
    }

    var name: String = "" {
        didSet {
            if oldValue != name, submissionError != nil {
                submissionError = nil
            }
        }
    }

    var email: String = "" {
        didSet {
            if oldValue != email, submissionError != nil {
                submissionError = nil
            }
        }
    }

    var password: String = "" {
        didSet {
            if oldValue != password, submissionError != nil {
                submissionError = nil
            }
        }
    }

    private(set) var isLoading = false
    private(set) var submissionError: String?

    private var touchedFields: Set<AuthField> = []
    private var hasAttemptedSubmit = false

    @ObservationIgnored
    private var submitTask: Task<Void, Never>?

    init(interactor: AuthInteractor, router: AuthRouter) {
        self.interactor = interactor
        self.router = router
    }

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

    @discardableResult
    func submit() -> AuthField? {
        guard !isLoading else { return nil }

        hasAttemptedSubmit = true
        submissionError = nil

        if let invalidField = firstInvalidField {
            return invalidField
        }

        let mode = selectedAuthMode
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let currentPassword = password

        isLoading = true
        submitTask?.cancel()
        submitTask = Task { [weak self] in
            guard let self else { return }
            defer {
                self.submitTask = nil
                self.isLoading = false
            }

            do {
                switch mode {
                case .login:
                    try await self.interactor.login(email: trimmedEmail, password: currentPassword)
                case .signup:
                    try await self.interactor.signup(
                        email: trimmedEmail,
                        password: currentPassword,
                        name: trimmedName
                    )
                }
            } catch is CancellationError {
                return
            } catch {
                self.submissionError = self.userFacingErrorMessage(for: error)
            }
        }

        return nil
    }

    func cancelSubmission() {
        submitTask?.cancel()
        submitTask = nil
    }
}

private extension AuthPresenter {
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
        return trimmed.isEmpty ? "Please enter your name." : nil
    }

    func validateEmail() -> String? {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return "Please enter your email."
        }
        if !isValidEmail(trimmed) {
            return "Please enter a valid email address."
        }
        return nil
    }

    func isValidEmail(_ value: String) -> Bool {
        guard value.range(of: Self.emailPattern, options: .regularExpression) != nil,
              let localPart = value.split(separator: "@").first else {
            return false
        }
        return !localPart.hasPrefix(".")
            && !localPart.hasSuffix(".")
            && !localPart.contains("..")
    }

    func validatePassword() -> String? {
        if password.isEmpty {
            return selectedAuthMode == .signup
                ? "Please enter a password."
                : "Please enter your password."
        }
        if selectedAuthMode == .signup, password.count < Self.minimumPasswordLength {
            return "Password must be at least \(Self.minimumPasswordLength) characters."
        }
        return nil
    }

    func userFacingErrorMessage(for error: any Error) -> String {
        if let apiError = error as? APIError {
            switch apiError {
            case .server(_, let reason):
                let trimmed = reason.trimmingCharacters(in: .whitespacesAndNewlines)
                return trimmed.isEmpty ? "Something went wrong. Please try again." : trimmed
            }
        }
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost:
                return "No internet connection. Check your network and try again."
            case .timedOut:
                return "The request timed out. Please try again."
            default:
                break
            }
        }
        return error.localizedDescription
    }
}
