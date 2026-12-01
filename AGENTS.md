# Qalaim — Agent Guidelines

## Document status

This document records decisions made with the project owner. Open questions
are not approved requirements.

## Language

Use English for project documentation and code comments. Communicate with
the owner in Russian. Product UI languages are defined separately below.

## Product

Qalaim is a Personal Shopping Hub for iOS and Android. It lets users save
products from different online stores, organize personal and shared
collections, compare products, track prices, and plan purchases.

Currently support only Russian, English, and Kazakh. Use Russian on first
launch. Allow manual language selection in settings and persist the choice
between launches.

## Architecture

Preserve the established project structure based on Growy:

- `lib/app/` — application composition, startup, theme, and feature integration.
- `lib/core/` — shared technical infrastructure without dependencies on
  `app`, `features`, or `shared`.
- `lib/features/<name>/` — a functional module with its own `pages/`,
  `widgets/`, and, when needed, `cubit/`, `data/`, and `domain/`.
- `lib/shared/` — UI reused across features, without dependencies on
  specific features or `app`. Receive data and callbacks through constructors.

Features must not import other features' internals or `app`. Compose
dependencies and connect feature flows in `app`.

Use `get_it` for application dependency injection. Register services in
`lib/app/di/dependency_injection.dart` and await `configureDependencies()`
before mounting the application. Keep service locator access in `app`;
features and core services receive dependencies through constructors.
Register repositories, clients, and storage as singletons. Register Cubits
as factories and let BlocProvider own and close each instance. Tests use
isolated GetIt containers instead of modifying the global instance.

Use `go_router` for application navigation. Define routes and authentication
redirects in `lib/app/router/`. Create AppRouter through the parameterized
GetIt factory with the mounted AuthCubit, and dispose it with the app view.
Keep one router across theme changes. Route builders provide navigation
callbacks to feature pages; Cubits do not depend on the router.

Keep flow state and data access in Cubits, without `BuildContext`, navigation,
or dialogs. Controllers, focus, and password visibility may remain local
widget state. Inject repositories through constructors. Do not make HTTP
requests from widgets.

Add layers and shared components when there is a concrete need. The domain
layer must not depend on Flutter or the data layer. Place tests in `test/`,
mirroring the feature structure in `lib/`.

## UI

Read `DESIGN_SYSTEM.md` before creating or changing screens. Follow an
iOS-like interface with a monochrome foundation. Support light and dark
themes, system mode, and manual selection. Default to system mode on first
launch and persist the user's choice.

Use Inter and HeroIcons: Outline by default, Solid for selected elements.
Keep product photos and store logos in full color. Font weights, the light
and dark palettes, dimensions, and text styles are specified in
`DESIGN_SYSTEM.md`. The owner has approved the proposed dark palette and
confirmed numeric spacing values.

Complete screen references have not been provided yet. Do not substitute
guesses for unspecified values; consult the document's open questions.

## API

The source of API contracts is the adjacent project `../qalaim-backend`.
Before integration, inspect its current routes, request and response schemas,
authentication rules, and error handling. Do not invent endpoints or fields.
Ask the owner if a required contract is missing or ambiguous. The existence
of the backend does not mean Flutter integration is already implemented.

## Actions requiring approval

Adding new dependencies, building the iOS or Android app, creating commits,
and pushing changes require explicit approval from the owner. A general
request to implement a feature does not authorize these actions.

Before requesting approval, prepare the changes and available verification
results so the proposed action is concrete and reviewable. For a new
dependency, name the package, explain its purpose, and explain why the
project's existing capabilities are insufficient.

Edit code and documentation, format files, run static analysis, and run
tests within the task scope without separate approval.

## Current implementation

- Authentication is integrated with qalaim-backend: login, registration,
  current-user restoration, refresh token rotation, password change, and logout.
- AuthCubit owns auth actions. ApiAuthRepository uses Dio; session tokens are
  persisted through flutter_secure_storage, isolated by backend origin.
- API_BASE_URL configures the backend. Debug defaults target iOS Simulator
  localhost or Android Emulator 10.0.2.2; release requires explicit HTTPS.
- The account page completes the auth flow; catalog and wishlist UI are pending.
- Light and dark themes, semantic colors, dimension constants, and local Inter
  font assets are implemented. ThemeCubit restores and persists the theme mode
  using shared_preferences before the first frame.
- Localization into the three supported languages is not implemented yet.
- `counter` is a temporary feature structure example.

## Available checks

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

The optional local backend auth test is documented in README.md. It creates
a technical account in the local database and is skipped by default.

## Open decisions

- Test coverage requirements.
