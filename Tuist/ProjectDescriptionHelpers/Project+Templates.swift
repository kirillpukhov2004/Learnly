//
//  Project+Templates.swift
//  Manifests
//
//  Created by Kirill Pukhov on 11.12.2026.
//

import ProjectDescription

private enum Config {
    static let bundlePrefix = "com.pukhau.learnly"
    static let destinations: Destinations = [.iPhone, .iPad]
    static let deploymentTargets: DeploymentTargets = .iOS("17.0")

    static let settings: Settings = .settings(
        base: [
            "SWIFT_VERSION": "6",
            "SWIFT_STRICT_CONCURRENCY": "complete",
            "SWIFT_UPCOMING_FEATURE_EXISTENTIAL_ANY": "YES"
        ]
    )
}

public extension Project {
    // MARK: - 1. Feature Module (5 targets)
    static func feature(
        name: String,
        hasResources: Bool = false,
        hasTesting: Bool = true,
        hasTests: Bool = true,
        interfaceDependencies: [TargetDependency] = [],
        dependencies: [TargetDependency] = [],
        testingDependencies: [TargetDependency] = [],
        testsDependencies: [TargetDependency] = [],
        exampleDependencies: [TargetDependency] = []
    ) -> Project {
        let slug = name.lowercased()
        let testingDependency: [TargetDependency] = hasTesting ? [.target(name: "\(name)Testing")] : []

        let interface: Target = .target(
            name: "\(name)Interface",
            destinations: Config.destinations,
            product: .staticFramework,
            bundleId: "\(Config.bundlePrefix).feature.\(slug).interface",
            deploymentTargets: Config.deploymentTargets,
            sources: ["Interface/**"],
            dependencies: interfaceDependencies
        )

        let source: Target = .target(
            name: name,
            destinations: Config.destinations,
            product: .staticFramework,
            bundleId: "\(Config.bundlePrefix).feature.\(slug)",
            deploymentTargets: Config.deploymentTargets,
            sources: ["Sources/**"],
            resources: hasResources ? ["Resources/**"] : nil,
            dependencies: [.target(name: "\(name)Interface")] + dependencies
        )

        let example: Target = .target(
            name: "\(name)Example",
            destinations: Config.destinations,
            product: .app,
            bundleId: "\(Config.bundlePrefix).feature.\(slug).example",
            deploymentTargets: Config.deploymentTargets,
            infoPlist: .extendingDefault(with: ["UILaunchScreen": [:]]),
            sources: ["Example/**"],
            dependencies: [.target(name: name)] + testingDependency + exampleDependencies
        )

        var targets = [interface, source]

        if hasTesting {
            targets.append(
                .target(
                    name: "\(name)Testing",
                    destinations: Config.destinations,
                    product: .staticFramework,
                    bundleId: "\(Config.bundlePrefix).feature.\(slug).testing",
                    deploymentTargets: Config.deploymentTargets,
                    sources: ["Testing/**"],
                    dependencies: [.target(name: "\(name)Interface")] + testingDependencies
                )
            )
        }

        if hasTests {
            targets.append(
                .target(
                    name: "\(name)Tests",
                    destinations: Config.destinations,
                    product: .unitTests,
                    bundleId: "\(Config.bundlePrefix).feature.\(slug).tests",
                    deploymentTargets: Config.deploymentTargets,
                    sources: ["Tests/**"],
                    dependencies: [.target(name: name)]
                        + testingDependency
                        + testingDependencies
                        + testsDependencies
                )
            )
        }

        targets.append(example)

        return Project(
            name: name,
            options: .options(
                automaticSchemesOptions: .enabled(
                    targetSchemesGrouping: .byNameSuffix(
                        build: ["Interface", "Testing"],
                        test: ["Tests"],
                        run: []
                    )
                )
            ),
            settings: Config.settings,
            targets: targets
        )
    }

    // MARK: - 2. Core Service (4 targets: Interface + Source + Testing + Tests)
    static func coreService(
        name: String,
        hasTesting: Bool = true,
        hasTests: Bool = true,
        interfaceDependencies: [TargetDependency] = [],
        dependencies: [TargetDependency] = [],
        testingDependencies: [TargetDependency] = [],
        testsDependencies: [TargetDependency] = []
    ) -> Project {
        let slug = name.lowercased()
        let testingDependency: [TargetDependency] = hasTesting ? [.target(name: "\(name)Testing")] : []

        let interface: Target = .target(
            name: "\(name)Interface",
            destinations: Config.destinations,
            product: .staticFramework,
            bundleId: "\(Config.bundlePrefix).core.\(slug).interface",
            deploymentTargets: Config.deploymentTargets,
            sources: ["Interface/**"],
            dependencies: interfaceDependencies
        )

        let source: Target = .target(
            name: name,
            destinations: Config.destinations,
            product: .staticFramework,
            bundleId: "\(Config.bundlePrefix).core.\(slug)",
            deploymentTargets: Config.deploymentTargets,
            sources: ["Sources/**"],
            dependencies: [.target(name: "\(name)Interface")] + dependencies
        )

        var targets = [interface, source]

        if hasTesting {
            targets.append(
                .target(
                    name: "\(name)Testing",
                    destinations: Config.destinations,
                    product: .staticFramework,
                    bundleId: "\(Config.bundlePrefix).core.\(slug).testing",
                    deploymentTargets: Config.deploymentTargets,
                    sources: ["Testing/**"],
                    dependencies: [.target(name: "\(name)Interface")] + testingDependencies
                )
            )
        }

        if hasTests {
            targets.append(
                .target(
                    name: "\(name)Tests",
                    destinations: Config.destinations,
                    product: .unitTests,
                    bundleId: "\(Config.bundlePrefix).core.\(slug).tests",
                    deploymentTargets: Config.deploymentTargets,
                    sources: ["Tests/**"],
                    dependencies: [.target(name: name), .target(name: "\(name)Interface")]
                        + testingDependency
                        + testingDependencies
                        + testsDependencies
                )
            )
        }

        return Project(
            name: name,
            settings: Config.settings,
            targets: targets
        )
    }

    // MARK: - 3. Core Library (Stateless: Source + optional Tests + optional Example catalog)
    static func coreLibrary(
        name: String,
        hasResources: Bool = false,
        hasTests: Bool = true,
        hasExample: Bool = false,
        dependencies: [TargetDependency] = []
    ) -> Project {
        let slug = name.lowercased()

        let source: Target = .target(
            name: name,
            destinations: Config.destinations,
            product: .staticFramework,
            bundleId: "\(Config.bundlePrefix).core.\(slug)",
            deploymentTargets: Config.deploymentTargets,
            sources: ["Sources/**"],
            resources: hasResources ? ["Resources/**"] : nil,
            dependencies: dependencies
        )

        var targets = [source]

        if hasTests {
            targets.append(
                .target(
                    name: "\(name)Tests",
                    destinations: Config.destinations,
                    product: .unitTests,
                    bundleId: "\(Config.bundlePrefix).core.\(slug).tests",
                    deploymentTargets: Config.deploymentTargets,
                    sources: ["Tests/**"],
                    dependencies: [.target(name: name)]
                )
            )
        }

        if hasExample {
            targets.append(
                .target(
                    name: "\(name)Example",
                    destinations: Config.destinations,
                    product: .app,
                    bundleId: "\(Config.bundlePrefix).core.\(slug).example",
                    deploymentTargets: Config.deploymentTargets,
                    infoPlist: .extendingDefault(with: ["UILaunchScreen": [:]]),
                    sources: ["Example/**"],
                    dependencies: [.target(name: name)]
                )
            )
        }

        return Project(
            name: name,
            settings: Config.settings,
            targets: targets
        )
    }
}
