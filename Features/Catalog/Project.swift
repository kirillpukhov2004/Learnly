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
        .coreInterface("Networking")
    ],
    testingDependencies: [
        .core("CoreModels")
    ],
    testsDependencies: [
        .coreInterface("Networking"),
        .coreTesting("Networking")
    ],
    exampleDependencies: [
        .core("CoreModels")
    ]
)
