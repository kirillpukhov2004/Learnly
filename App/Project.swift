import ProjectDescription
import ProjectDescriptionHelpers

let swiftLintScript: TargetScript = .pre(
    script: """
    export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
    if which swiftlint > /dev/null; then
        swiftlint lint --strict --config "${SRCROOT}/../.swiftlint.yml"
    else
        echo "error: SwiftLint is not installed. Run: brew install swiftlint"
        exit 1
    fi
    """,
    name: "SwiftLint",
    basedOnDependencyAnalysis: false
)

let targetSettings: Settings = .settings(
    base: [
        "SWIFT_VERSION": "6",
        "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
        "SWIFT_STRICT_CONCURRENCY": "complete",
        "SWIFT_UPCOMING_FEATURE_EXISTENTIAL_ANY": "YES",
        "ENABLE_USER_SCRIPT_SANDBOXING": "NO"
    ]
)

let project = Project(
    name: "App",
    targets: [
        .target(
            name: "Learnly",
            destinations: .iOS,
            product: .app,
            bundleId: "com.pukhau.learnly",
            deploymentTargets: .iOS("17.0"),
            infoPlist: .extendingDefault(with: [
                "UILaunchScreen": [:],
                "CFBundleURLTypes": [
                    [
                        "CFBundleURLName": "com.pukhau.learnly",
                        "CFBundleURLSchemes": ["learnly"]
                    ]
                ]
            ]),
            sources: ["Sources/**"],
            resources: ["Resources/Assets.xcassets"],
            scripts: [swiftLintScript],
            dependencies: [
                .core("CoreModels"),
                .core("Navigation"),
                .core("Networking"),
                .core("Authentication"),
                .coreInterface("Authentication"),
                .feature("Auth"),
                .featureInterface("Auth"),
                .feature("Player"),
                .featureInterface("Player"),
                .feature("Catalog"),
                .featureInterface("Catalog"),
                .feature("Profile"),
                .featureInterface("Profile")
            ],
            settings: targetSettings
        ),
        .target(
            name: "LearnlyTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "com.pukhau.learnly.tests",
            deploymentTargets: .iOS("17.0"),
            sources: ["Tests/**"],
            dependencies: [
                .target(name: "Learnly")
            ],
            settings: targetSettings
        )
    ]
)
