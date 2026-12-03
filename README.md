# Catlas

A SwiftUI app that lists cat breeds from [TheCatAPI](https://thecatapi.com/).

| Light mode | Dark mode |
| --- | --- |
| ![Catlas in light mode](LightMode.gif) | ![Catlas in dark mode](DarkMode.gif) |

The screen recordings were added after the 3-hour time limit; they show the app as submitted, with no code changes.

## App Features

- Browsing cat breeds with infinite scrolling pagination
- One image per breed, with a placeholder while it loads or when it is missing
- Breed group, origin with country flag, life span, weight, description, and temperament tags
- Loading, empty, error, and pagination error states with retry
- Light and dark appearance, Dynamic Type, and VoiceOver support

## Design Considerations

The API key is committed in `AppDependencies` on purpose, so reviewers can run the app without any setup. In a production app it would not be shipped in source.

Networking, decoding, and mapping run off the main actor through the `@concurrent` repository. ViewModels and interactors stay on the main actor and only do light work.

The application uses neither the coordinator pattern nor local (feature-scoped) dependencies, because it is a one-screen app. A bigger app would need both.

Image loading is a known limitation. Images are loaded with `AsyncImage`, while TheCatAPI serves full-size images (around 2 MB each). `AsyncImage` neither downsamples nor keeps a decoded cache, so scrolling is less smooth. Fixing this would be the first next step, but it did not fit in the 3-hour limit. A fix is available on the separate `feature/image_loading` branch.

Some API records contain malformed data (for example, the Caracat weight). The app shows what the API returns.

## Running the app

1. Open `Catlas.xcodeproj` from the repository root.
2. Select the `Catlas` scheme and an iOS 27.2 or newer simulator, then run.

No further setup is needed.

## Running the tests

Open `Catlas.xcodeproj` and select the `Catlas` scheme. Use Product → Test (⌘U) to run the tests, or select individual tests in the Test navigator.

- **CatlasTests**: Swift Testing unit tests.
- **CatlasUITests**: XCUITest for the breed list and an accessibility audit.

UI tests launch the app with the `uiTesting` argument. This selects `MockCatBreedsRepository`, so no network is required. The production interactor and ViewModel are still used.

To explore the same offline data manually, add `uiTesting` to the scheme's Run → Arguments Passed On Launch.

## Folder structure

```text
├── Catlas/                  App target
│   ├── App/                 AppDependencies and AppEnvironment
│   ├── Core/                Networking, token handling, pagination, and flag emoji support
│   ├── DesignSystem/        Colours, spacing, sizes, fonts, and reusable UI (Atoms)
│   ├── Features/
│   │   └── CatBreeds/       Models, DTOs, mapper, repository, interactor, and screens
│   ├── CatlasApp.swift      Entry point
│   └── Localizable.xcstrings
├── CatlasTests/             Swift Testing unit tests
├── CatlasUITests/           XCUITest
├── AGENTS.md                Architecture and coding rules for the project
└── .swiftlint.yml
```

Screen contracts are separated into `View`, `ViewModel`, `ViewState`, and `ViewEvent` files. Each cell renders a `CatBreedViewData` that the ViewModel has already formatted.

## Architecture

Layered **MVVM**:

**View → ViewModel → Interactor → Repository → Networking (REST)**

The interactor manages pagination. The repository builds requests and maps API responses, including the pagination headers, into domain models. DTOs do not leak into presentation.

**View / ViewModel contract**

- The view renders `state` and sends `handle(event:)` for appearing, retrying, and requesting the next page.
- The ViewModel uses Observation (`@Observable`) and is owned by its screen using `@State`.
- `CatBreedsViewState` is a struct holding the content state, with a separate pagination state for the list footer.
- All formatting (ranges, units, flags) happens in the ViewModel. Views contain no logic.

## Composition

Constructor injection, no singletons. `AppDependencies` constructs the API client and the repository, and provides the ViewModel factory method. Views and ViewModels never construct networking dependencies or repositories.

`AppEnvironment.isUITesting` is passed into `AppDependencies`, which then uses the mocked repository.

## Testing

Unit tests cover ViewModel state transitions, interactor pagination, the repository request, response mapping, the page and token handlers, and flag emoji generation. Dependencies are replaced with small private mocks, and no test uses the network.

The UI tests cover:

- The breed list appearing on launch.
- An accessibility audit of the list. The contrast check is excluded: flag emoji with white stripes on the light background always fail it, and the audit does not name the failing element, so the exception cannot be limited to the flag. The design system colours themselves meet the 4.5:1 contrast ratio.

Accessibility testing is limited to this single automated audit of the list screen.

## AI usage

Claude Code (Claude Opus 5.5) was used to assist with implementation, refactoring, tests, and documentation. The `AGENTS.md` file contains the architecture and coding rules used for this project.
