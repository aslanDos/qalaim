# Qalaim

A Personal Shopping Hub for iOS and Android. Project rules are documented in
[AGENTS.md](AGENTS.md); visual tokens and conventions are in
[DESIGN_SYSTEM.md](DESIGN_SYSTEM.md).

## Development

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

App builds, commits, pushes, and new dependencies require owner approval.
After adding a native plugin, stop the running app and launch it again;
hot reload and hot restart cannot install native plugins.

## Backend connection

API contracts come from `../qalaim-backend/api/openapi.yaml`. Start that
backend using its README and verify `GET /health/ready` returns 200.
No backend source changes are required by this integration.

Debug defaults:

| Device | API origin |
| --- | --- |
| iOS Simulator | http://localhost:8080 |
| Android Emulator | http://10.0.2.2:8080 |
| Physical device | Set API_BASE_URL to a reachable server address |

For an approved app run, supply a custom origin when needed:

```sh
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

`API_BASE_URL` must be an HTTP(S) origin without credentials, a path, query,
or fragment. Release mode requires an explicit HTTPS origin. Physical devices
cannot reach the development computer through localhost; use a reachable
HTTPS endpoint. Android cleartext access is enabled only for debug. iOS allows
local networking, and Keychain entitlements are configured for Runner.

## Authentication

Implemented flows:

- Login and registration with email/password. Registration automatically signs in.
- Startup session restoration using `/api/v1/users/me`.
- Access token renewal through refresh token rotation, with one refresh operation
  shared by concurrent requests and a single retry after an unauthorized response.
- Account screen showing the authenticated email, password change, and logout.
- Password change followed by a return to login, matching backend refresh-token revocation.
- Loading state, duplicate-submit prevention, inline errors, expired-session handling,
  and a retry screen when session restoration fails temporarily.

The registration contract does not accept a name, so the form contains only
email, password, and password confirmation. Password validation follows the
backend's UTF-8 byte limits: 8–72 bytes for registration and new passwords.
Passwords are never trimmed or persisted.

Tokens and the cached session are stored together in flutter_secure_storage,
isolated by backend origin. They are not stored in shared_preferences or
logged. Invalid stored data is discarded. Network/server failures during
restoration keep the saved session for retry. Invalid refresh tokens clear it.
Logout clears local storage before attempting remote revocation; remote
revocation is best effort when offline. Android app backup is disabled to
avoid restoring encrypted data without its original device keys.

The account page completes the authentication flow; catalog and wishlist
features are not implemented by this change. UI strings currently remain
Russian; full localization is still pending.

## Structure

```text
lib/
  main.dart
  app/
    app.dart                     # Providers, themes, and application composition
    bootstrap.dart               # Initialize DI before mounting the app
    di/dependency_injection.dart  # get_it registrations and Cubit factories
    config/app_config.dart       # Backend origin configuration
    router/                      # go_router routes and authentication redirects
    theme/                       # ThemeData and ThemeCubit
  core/
    constants/                   # App metadata and dimension tokens
    network/                     # HTTP client configuration
    storage/                     # Theme preference storage
    theme/                       # Color primitives and AppColors ThemeExtension
  features/
    auth/
      cubit/                     # Auth state and actions
      data/                      # API repository, session DTO, secure storage
      domain/                    # Repository contract, user, failures
      pages/                     # Login, registration, account, password change
      utils/                     # Form validation
      widgets/                   # Auth form UI
    counter/                     # Temporary feature structure example
  shared/                        # UI reused across features
```

Features do not import `app` or other features' internals. Connect feature
flows and dependencies in `app`. Keep business/data actions in Cubits and
repositories; controllers, focus, and visibility are local UI state.
Tests mirror the relevant `lib` structure under `test/`.

## Tests

`flutter test` runs unit, storage, theme, and widget tests without a live backend.
The optional local backend test is skipped by default. To run it separately:

```sh
flutter test test/features/auth/data/local_backend_auth_test.dart --dart-define=RUN_LOCAL_AUTH_SMOKE=true
```

This test expects the local backend at `http://localhost:8080` and creates a
unique technical account under `example.test`. It exercises registration,
login, restoration, refresh rotation, password change, and logout. The test
leaves the technical user row in the local database because the API has no
account deletion endpoint. Tokens and generated passwords are not logged.
Native Keychain/Android secure storage behavior still needs a device run;
storage unit tests use the plugin's mock implementation.

## Dependency injection

`app/di/dependency_injection.dart` exposes `getIt`, `configureDependencies`,
and `registerPresentationDependencies`. Bootstrap awaits persistent preferences and registers
AppConfig, SharedPreferences, FlutterSecureStorage, Dio, ThemeModeStorage,
AuthSessionStorage, and AuthRepository. The HTTP client is closed when its
container registration is disposed.

ThemeCubit and AuthCubit use factory registrations. QalaimApp resolves them
inside BlocProvider, which owns their lifetimes. Do not register these Cubits
as shared singletons or close them from the container. Registration itself
does not start authentication requests; the app starts restoration when its
auth provider is created.

Keep get_it access in the app composition layer. Inject dependencies into
features through constructors. For tests, pass an isolated container through
`QalaimApp(dependencies: services)`; `test/helpers/test_dependencies.dart`
provides the test registrations.

## Routing

The application uses MaterialApp.router and go_router. AppRouter is a
parameterized GetIt factory that receives the mounted AuthCubit. The app
view creates one instance and disposes the router and its auth subscription
on unmount; theme changes do not recreate it.

| Location | Purpose |
| --- | --- |
| `/` | Session restoration |
| `/session-unavailable` | Restore failure and retry |
| `/login` | Login |
| `/login/register` | Registration nested under login |
| `/account` | Authenticated account |
| `/account/change-password` | Password change nested under account |

Auth status changes refresh redirects. Unauthenticated users cannot open
account routes. Authenticated users are redirected from auth pages to the
account. Restoring or unavailable sessions route to their dedicated screens.
Nested routes support back navigation and keep the parent form mounted.
Feature pages receive navigation callbacks from route builders.
