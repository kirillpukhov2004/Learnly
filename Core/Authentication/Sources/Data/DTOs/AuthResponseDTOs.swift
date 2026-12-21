//
//  AuthResponseDTOs.swift
//  Learnly
//
//  Created by Kirill Pukhov on 03.12.2026.
//

import CoreModels

struct AuthResponseDTO: Decodable, Sendable {
    let accessToken: String
    let tokenType: String
    let expiresIn: Int
    let expiresAt: String
    let refreshToken: String
    let user: UserDTO
}
