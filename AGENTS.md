# Learnly coding standards

## Feature boundaries

- Keep public contracts and domain models in the feature's Interface target. Keep views, presenters, interactors and local routes internal to Sources.
- Compose live dependencies in AppContainer. App opens feature entry points through assemblies. A feature must not import another feature's implementation.
- Keep navigation within the owning feature. Catalog handles the course destination. Cross-feature transitions such as opening the shared lesson player use an external router.
- Keep screen state inside the feature. Pass results back through a narrow callback when a child screen updates its parent.

## VIPER and SwiftUI

- Give a screen with its own loading, retry and navigation flow its own VIPER components. Assemble them in the feature.
- Only interactors call repositories in a screen flow. Assemblies inject dependencies. Presenters receive results from interactors.
- Use a main-actor observable presenter for display state, ordering, selection, progress and user actions. For example, CatalogPresenter chooses the featured course and excludes it from the other cards.
- Views render state and forward actions. Keep layout and formatting in SwiftUI. Use @ViewBuilder for conditional view composition and move substantial subviews into Presentation/Components.
- Use Swift concurrency, four-space indentation, PascalCase for types and camelCase for members. Follow the existing SwiftLint configuration.

## Verification and review

- Regenerate the workspace with Tuist after adding or moving files. Build Learnly and the affected feature example. Run the feature's Swift Testing suite with mocks from its Testing target.
- Cover loading, empty and error states, successful navigation and progress changes when relevant. Check the diff against the intended PR base.
- Start independent work from the current origin/main. Stack dependent changes on their parent feature branch. Never push directly to main.
- Push each commit to its feature branch. Address review feedback in the same PR and wait for approval before squash merging. Check the next PR's base and diff after each merge.
