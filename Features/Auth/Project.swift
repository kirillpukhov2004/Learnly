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
    dependencies: [
        .coreInterface("Authentication"),
        .coreTesting("Authentication")
    ],
)
