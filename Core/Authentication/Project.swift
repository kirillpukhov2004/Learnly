//
//  Project.swift
//  Config
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.coreService(
    name: "Authentication",
    interfaceDependencies: [
        .core("CoreModels")
    ],
    dependencies: [
        .core("CoreModels"),
        .coreInterface("Networking")
    ],
    testingDependencies: [
        .coreInterface("Networking"),
        .coreTesting("Networking")
    ]
)
