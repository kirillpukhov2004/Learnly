//
//  PKCEGenerator.swift
//  Authentication
//
//  Created by Kirill Pukhov on 21.12.2026.
//

import Foundation

protocol PKCEGenerator: Sendable {
    func generate() throws -> PKCEPair
}
