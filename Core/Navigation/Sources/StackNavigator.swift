//
//  StackNavigator.swift
//  Auth
//
//  Created by Kirill Pukhov on 15.12.2026.
//

@MainActor
public protocol StackNavigator: Sendable {
    func push(_ item: any Hashable)
    func pop()
    func popToRoot()
}
