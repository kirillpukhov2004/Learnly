//
//  AuthTokenRepository.swift
//  Core
//
//  Created by Kirill Pukhov on 30.11.2026.
//

import Foundation
import Security

public actor KeychainAuthTokenStorage: AuthTokenStorage {
    private let service: String
    private let account: String

    public init(
        service: String = Bundle.main.bundleIdentifier ?? "com.pukhau.learnly",
        account: String = "auth.tokens"
    ) {
        self.service = service
        self.account = account
    }

    func load() async throws -> AuthTokens? {
        try loadTokens()
    }

    func save(_ tokens: AuthTokens) async throws {
        try saveTokens(tokens)
    }

    func save(_ tokens: AuthTokens, ifCurrentEquals expected: AuthTokens) async throws -> Bool {
        guard try loadTokens() == expected else { return false }
        try saveTokens(tokens)
        return true
    }

    func clear() async throws {
        try clearTokens()
    }

    func clear(ifCurrentEquals expected: AuthTokens) async throws -> Bool {
        guard try loadTokens() == expected else { return false }
        try clearTokens()
        return true
    }

    private func loadTokens() throws -> AuthTokens? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        switch status {
        case errSecSuccess:
            guard let data = result as? Data else {
                throw KeychainError.unexpectedData
            }
            return try JSONDecoder().decode(AuthTokens.self, from: data)
        case errSecItemNotFound:
            return nil
        default:
            throw KeychainError.unhandledStatus(status)
        }
    }

    private func saveTokens(_ tokens: AuthTokens) throws {
        let data = try JSONEncoder().encode(tokens)
        let attributesToUpdate: [String: Any] = [
            kSecValueData as String: data
        ]

        let updateStatus = SecItemUpdate(
            baseQuery as CFDictionary,
            attributesToUpdate as CFDictionary
        )

        if updateStatus == errSecItemNotFound {
            var addQuery = baseQuery
            addQuery[kSecValueData as String] = data
            addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly

            let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
            guard addStatus == errSecSuccess else {
                throw KeychainError.unhandledStatus(addStatus)
            }
        } else if updateStatus != errSecSuccess {
            throw KeychainError.unhandledStatus(updateStatus)
        }
    }

    private func clearTokens() throws {
        let status = SecItemDelete(baseQuery as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.unhandledStatus(status)
        }
    }

    private var baseQuery: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }
}
