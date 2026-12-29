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
        .core("Navigation"),
        .core("CoreModels")
    ],
    dependencies: [
        .core("Navigation"),
        .core("CoreModels"),
        .coreInterface("Networking")
    ],
    testingDependencies: [
        .core("CoreModels")
    ],
    testsDependencies: [
        .core("Navigation"),
        .coreInterface("Networking"),
        .coreTesting("Networking")
    ],
    exampleDependencies: [
        .core("Navigation"),
        .core("CoreModels")
    ]
)
