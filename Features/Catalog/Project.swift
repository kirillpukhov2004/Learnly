//
//  Project.swift
//  AppManifests
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.feature(
    name: "Catalog",
    interfaceDependencies: [
        .core("CoreModels")
    ],
    dependencies: [
        .core("CoreModels"),
        .coreInterface("Networking"),
        .coreInterface("GraphQL"),
        .core("GraphQLAPI")
    ],
    testingDependencies: [
        .core("CoreModels")
    ],
    testsDependencies: [
        .coreInterface("Networking"),
        .coreTesting("Networking"),
        .coreInterface("GraphQL"),
        .coreTesting("GraphQL"),
        .core("GraphQLAPI")
    ],
    exampleDependencies: [
        .core("CoreModels")
    ]
)
