import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.feature(
    name: "Player",
    hasTesting: false,
    interfaceDependencies: [.core("CoreModels")],
    dependencies: [.core("CoreModels")],
    testsDependencies: [.core("CoreModels")],
    exampleDependencies: [.core("CoreModels")]
)
