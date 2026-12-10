//
//  AppContainer.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import Foundation

@MainActor
final class AppContainer {
    let authSessionService: any AuthSessionServicing
    let courseRepository: any CourseRepository

    let sessionExpiredStream: AsyncStream<Void>

    init(
        authSessionService: any AuthSessionServicing,
        courseRepository: any CourseRepository,
        sessionExpiredStream: AsyncStream<Void>
    ) {
        self.authSessionService = authSessionService
        self.courseRepository = courseRepository
        self.sessionExpiredStream = sessionExpiredStream
    }
}
