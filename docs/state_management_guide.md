# State Management Guide

Stardust uses Riverpod as dependency injection and state management.

## Provider Types

- `Provider`: stateless dependencies such as repositories and services.
- `NotifierProvider`: mutable app state such as settings, auth route state, and controllers.
- `StreamProvider`: live data such as current user, journal entries, achievements, sensor orientation, and notifications.

## Runtime Configuration

`lib/core/providers/config_providers.dart` stores persisted settings through `SharedPreferences`:

- Beginner/Advanced mode.
- Firebase enabled flag.
- Gemini API key placeholder.
- Latitude/longitude.
- Location display name.

## Repository Injection

`lib/core/providers/repository_providers.dart` chooses mock or Firebase/API implementations from `firebaseEnabledProvider`.

This lets the same UI run in:

- Demo mode with local mock data.
- Test mode with in-memory preferences.
- Production mode with Firebase and live APIs.

## Auth Routing

`authStateProvider` controls GoRouter redirects:

- Logged out users are redirected to `/login`.
- Logged in users enter `/dashboard`.
- Auth screens redirect away once a profile exists.

## Testing

For widget tests, override `sharedPreferencesProvider` with `SharedPreferences.setMockInitialValues({})`. For repository tests, instantiate mock repositories directly with test preferences.
