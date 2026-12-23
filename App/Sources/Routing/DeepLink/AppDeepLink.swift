//
//  AppDeepLink.swift
//  Learnly
//
//  Created by Kirill Pukhov on 16.12.2026.
//

import Foundation

enum AppDeepLink: Equatable, Sendable {
    case resetPassword(token: String)
}

struct DeepLinkParser: Sendable {
    func parse(_ url: URL) -> AppDeepLink? {
        guard isResetPasswordURL(url),
              let components = URLComponents(url: url, resolvingAgainstBaseURL: true),
              let rawToken = components.queryItems?.first(where: { $0.name == "token" })?.value else {
            return nil
        }

        let trimmedToken = rawToken.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedToken.isEmpty else { return nil }
        return .resetPassword(token: trimmedToken)
    }

    private func isResetPasswordURL(_ url: URL) -> Bool {
        if url.scheme?.lowercased() == "learnly", url.host?.lowercased() == "reset-password" {
            return true
        }
        return url.pathComponents.last?.lowercased() == "reset-password"
    }
}
