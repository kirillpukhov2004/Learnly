//
//  AppContainer.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import Foundation

@MainActor
final class AppContainer {
    let authSessionService: any AuthSessionService
    let courseRepository: any CourseRepository
    let profileRepository: any ProfileRepository

    let sessionExpiredStream: AsyncStream<Void>

    init(
        authSessionService: any AuthSessionService,
        courseRepository: any CourseRepository,
        profileRepository: any ProfileRepository,
        sessionExpiredStream: AsyncStream<Void>
    ) {
        self.authSessionService = authSessionService
        self.courseRepository = courseRepository
        self.profileRepository = profileRepository
        self.sessionExpiredStream = sessionExpiredStream
    }
}
