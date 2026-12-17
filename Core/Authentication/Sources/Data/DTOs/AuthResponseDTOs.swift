//
//  AuthResponseDTOs.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

import CoreModels
import AuthenticationInterface

public struct AuthResponseDTO: Decodable, Sendable {
    public let accessToken: String
    public let tokenType: String
    public let expiresIn: Int
    public let expiresAt: String
    public let refreshToken: String
    public let user: UserDTO
}

extension AuthResponseDTO {
    public func toAuthTokens() throws -> AuthTokens {
        guard let expiresAtDate = ISO8601DateParser.parse(expiresAt) else {
            throw DTOMappingError.invalidData(key: "expiresAt", value: expiresAt)
        }
        return AuthTokens(
            accessToken: accessToken,
            refreshToken: refreshToken,
            expiresAt: expiresAtDate
        )
    }
}
