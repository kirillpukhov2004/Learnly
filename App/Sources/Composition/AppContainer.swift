//
//  AppContainer.swift
//  Learnly
//
//  Created by Kirill Pukhov on 02.12.2026.
//

import CoreModels
import Networking
import GraphQLInterface
import Authentication
import AuthenticationInterface
import Auth
import AuthInterface
import Catalog
import CatalogInterface
import Profile
import ProfileInterface

@MainActor
protocol AppContainer: AnyObject {
    var appTabAssembly: any AppTabAssembly { get }
    var authAssembly: any AuthAssembly { get }
    var catalogAssembly: any CatalogAssembly { get }
    var profileAssembly: any ProfileAssembly { get }

    var authSessionService: any AuthSessionService { get }
    var graphQLClient: any GraphQLClient { get }
    var courseRepository: any CourseRepository { get }
    var profileRepository: any ProfileRepository { get }

    var sessionExpiredStream: AsyncStream<Void> { get }
}
