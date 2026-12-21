//
//  LiveWebAuthenticationSessionRunner.swift
//  Authentication
//
//  Created by Kirill Pukhov on 21.12.2026.
//

import AuthenticationServices
import AuthenticationInterface

final class LiveWebAuthenticationSessionRunner: WebAuthenticationSessionRunner {
    private let prefersEphemeralWebBrowserSession: Bool

    init(prefersEphemeralWebBrowserSession: Bool) {
        self.prefersEphemeralWebBrowserSession = prefersEphemeralWebBrowserSession
    }

    func authenticate(url: URL, callbackURLScheme: String) async throws -> URL {
        try await runSession(url: url, callbackURLScheme: callbackURLScheme)
    }

    @MainActor
    private func runSession(url: URL, callbackURLScheme: String) async throws -> URL {
        try Task.checkCancellation()

        guard let anchor = Self.resolvePresentationAnchor() else {
            throw OAuthError.presentationContextUnavailable
        }

        let coordinator = SessionCoordinator(
            anchor: anchor,
            prefersEphemeralWebBrowserSession: prefersEphemeralWebBrowserSession
        )

        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                coordinator.start(url: url, callbackURLScheme: callbackURLScheme, continuation: continuation)
            }
        } onCancel: {
            Task { @MainActor in
                coordinator.cancel()
            }
        }

    }

    @MainActor
    private static func resolvePresentationAnchor() -> ASPresentationAnchor? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let activeScene = scenes.first { $0.activationState == .foregroundActive}
        ?? scenes.first { $0 .activationState == .foregroundInactive }
        return activeScene?.keyWindow
        ?? activeScene?.windows.first(where: \.isKeyWindow)
        ?? activeScene?.windows.first
    }
}

@MainActor
private final class SessionCoordinator {
    private let anchor: ASPresentationAnchor
    private let prefersEphemeralWebBrowserSession: Bool

    private var session: ASWebAuthenticationSession?
    private var contextProvider: PresentationAnchorProvider?
    private var continuation: CheckedContinuation<URL, any Error>?
    private var isCancelled = false

    init(
        anchor: ASPresentationAnchor,
        prefersEphemeralWebBrowserSession: Bool
    ) {
        self.anchor = anchor
        self.prefersEphemeralWebBrowserSession = prefersEphemeralWebBrowserSession
    }

    func start(url: URL, callbackURLScheme: String, continuation: CheckedContinuation<URL, any Error>) {
        guard !isCancelled else {
            continuation.resume(throwing: CancellationError())
            return
        }

        self.continuation = continuation

        let completionHandler: ASWebAuthenticationSession.CompletionHandler = { [weak self] callbackURL, error in
            Task { @MainActor in
                self?.finish(with: Self.mapResult(callbackURL: callbackURL, error: error))
            }
        }

        let session = makeSession(
            url: url,
            callbackURLScheme: callbackURLScheme,
            completionHandler: completionHandler
        )
        let contextProvider = PresentationAnchorProvider(anchor: anchor)

        session.presentationContextProvider = contextProvider
        session.prefersEphemeralWebBrowserSession = prefersEphemeralWebBrowserSession

        self.session = session
        self.contextProvider = contextProvider

        guard session.start() else {
            finish(with: .failure(OAuthError.failedToStartSession))
            return
        }
    }

    func cancel() {
        isCancelled = true
        session?.cancel()
        finish(with: .failure(CancellationError()))
    }

    private func makeSession(
        url: URL,
        callbackURLScheme: String,
        completionHandler: @escaping ASWebAuthenticationSession.CompletionHandler
    ) -> ASWebAuthenticationSession {
        if #available(iOS 17.4, *) {
            return ASWebAuthenticationSession(
                url: url,
                callback: .customScheme(callbackURLScheme),
                completionHandler: completionHandler)
        }
        return ASWebAuthenticationSession(
            url: url,
            callbackURLScheme: callbackURLScheme,
            completionHandler: completionHandler
        )
    }

    private func finish(with result: Result<URL, any Error>) {
        guard let continuation else { return }
        self.continuation = nil
        self.session = nil
        self.contextProvider = nil
        continuation.resume(with: result)
    }

    private static func mapResult(callbackURL: URL?, error: (any Error)?) -> Result<URL, any Error> {
        if let error {
            if let authError = error as? ASWebAuthenticationSessionError,
               authError.code == .canceledLogin {
                return .failure(OAuthError.cancelled)
            }
            return .failure(error)
        }
        guard let callbackURL else {
            return .failure(OAuthError.missingAuthorizationCode)
        }
        return .success(callbackURL)
    }
}

@MainActor
private final class PresentationAnchorProvider: NSObject, ASWebAuthenticationPresentationContextProviding {
    private let anchor: ASPresentationAnchor

    init(anchor: ASPresentationAnchor) {
        self.anchor = anchor
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        anchor
    }
}
