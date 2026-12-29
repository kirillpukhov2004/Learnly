//
//  AuthRepository.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import CoreModels

public protocol AuthRepository: Sendable {
    func restoreSession() async throws -> User?
    func signUp(email: String, password: String, name: String?) async throws -> User
    func logIn(email: String, password: String) async throws -> User
    func logInWithGitHub() async throws -> User
    func logOut() async throws
    func forgotPassword(email: String) async throws
    func resetPassword(token: String, newPassword: String) async throws -> User
    func deleteAccount() async throws
    func clearSession() async throws
}
