//
//  AppTabAssembly.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import SwiftUI

protocol AppTabAssembly: Sendable {
    @MainActor
    func build(container: any AppContainer) -> AnyView
}
