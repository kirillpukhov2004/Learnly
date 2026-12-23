//
//  Project.swift
//  AppManifests
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.feature(
    name: "Auth",
    hasTesting: false,
    interfaceDependencies: [
        .core("Navigation"),
        .coreInterface("Authentication")
    ],
    dependencies: [
        .core("Navigation"),
        .coreInterface("Authentication"),
        .coreInterface("Networking")
    ],
    testsDependencies: [
        .core("Navigation"),
        .coreInterface("Authentication"),
        .coreTesting("Authentication"),
        .coreInterface("Networking")
    ],
    exampleDependencies: [
        .core("Navigation"),
        .coreInterface("Authentication"),
        .coreTesting("Authentication")
    ]
)
