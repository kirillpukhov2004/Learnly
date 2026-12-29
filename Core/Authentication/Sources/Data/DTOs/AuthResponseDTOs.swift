//
//  AuthResponseDTOs.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

import Foundation
import CoreModels

struct AuthResponseDTO: Decodable, Sendable {
    let accessToken: String
    let tokenType: String
    let expiresIn: Int
    let expiresAt: String
    let refreshToken: String
    let user: UserDTO
}

extension AuthResponseDTO {
    func toAuthTokens(now: Date) -> AuthTokens {
        let expiresAtDate = now.addingTimeInterval(TimeInterval(expiresIn))
        return AuthTokens(
            accessToken: accessToken,
            refreshToken: refreshToken,
            expiresAt: expiresAtDate
        )
    }
}
