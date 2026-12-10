//
//  AuthResponseDTOs.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

import Foundation

public struct AuthResponseDTO: Decodable, Sendable {
    public let accessToken: String
    public let tokenType: String
    public let expiresIn: Int
    public let expiresAt: String
    public let refreshToken: String
    public let user: UserDTO
}
