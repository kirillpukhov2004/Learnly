//
//  APIErrorDTO.swift
//  Learnly
//
//  Created by Kirill Pukhov on 01.12.2026.
//

import Foundation

public struct APIErrorDTO: Decodable, Sendable {
    public let error: Bool
    public let reason: String
}
