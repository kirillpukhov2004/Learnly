//
//  AuthSessionService.swift
//  Authorization
//
//  Created by Kirill Pukhov on 11.12.2026.
//

public protocol AuthSessionService: Sendable {
    func stateStream() async -> AsyncStream<AuthSessionState>
    func restoreSession() async
    func signUp(email: String, password: String, name: String?) async throws
    func logIn(email: String, password: String) async throws
    func logInWithGitHub() async throws
    func logOut() async throws
    func forgotPassword(email: String) async throws
    func resetPassword(token: String, newPassword: String) async throws
    func deleteAccount() async throws
    func consumeNotice() async -> AuthNotice?
    func invalidateSession() async
}
