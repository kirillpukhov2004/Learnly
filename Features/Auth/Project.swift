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
        .coreInterface("Authentication")
    ],
    dependencies: [
        .coreInterface("Authentication"),
        .coreInterface("Networking")
    ],
    testsDependencies: [
        .coreInterface("Authentication"),
        .coreTesting("Authentication"),
        .coreInterface("Networking")
    ],
    exampleDependencies: [
        .coreInterface("Authentication"),
        .coreTesting("Authentication")
    ]
)
