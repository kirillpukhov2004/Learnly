//
//  Dependencies.swift
//  Manifests
//
//  Created by Kirill Pukhov on 11.12.2026.
//



import ProjectDescription

public extension TargetDependency {
    // MARK: - Features
    static func featureInterface(_ name: String) -> TargetDependency {
        .project(target: "\(name)Interface", path: .relativeToRoot("Features/\(name)"))
    }

    static func featureTesting(_ name: String) -> TargetDependency {
        .project(target: "\(name)Testing", path: .relativeToRoot("Features/\(name)"))
    }

    /// Concrete feature implementation — use ONLY in App/Project.swift
    static func feature(_ name: String) -> TargetDependency {
        .project(target: name, path: .relativeToRoot("Features/\(name)"))
    }

    // MARK: - Core
    static func coreInterface(_ name: String) -> TargetDependency {
        .project(target: "\(name)Interface", path: .relativeToRoot("Core/\(name)"))
    }

    static func coreTesting(_ name: String) -> TargetDependency {
        .project(target: "\(name)Testing", path: .relativeToRoot("Core/\(name)"))
    }

    /// Use for stateless Core libraries (DesignSystem, CoreFoundation),
    /// or concrete Core services ONLY inside App/Project.swift
    static func core(_ name: String) -> TargetDependency {
        .project(target: name, path: .relativeToRoot("Core/\(name)"))
    }
}
