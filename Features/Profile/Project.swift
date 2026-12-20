//
//  Project.swift
//  AppManifests
//
//  Created by Kirill Pukhov on 14.12.2026.
//

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.feature(
    name: "Profile",
    interfaceDependencies: [
        .core("CoreModels"),
        .coreInterface("Networking"),
        .coreInterface("Authentication")
    ],
    dependencies: [
        .core("CoreModels"),
        .coreInterface("Networking"),
        .coreInterface("Authentication")
    ],
    testingDependencies: [
        .core("CoreModels"),
        .coreInterface("Networking")
    ],
    testsDependencies: [
        .coreInterface("Authentication"),
        .coreTesting("Authentication"),
        .coreTesting("Networking")
    ],
    exampleDependencies: [
        .core("CoreModels"),
        .coreInterface("Authentication"),
        .coreTesting("Authentication")
    ]
)
