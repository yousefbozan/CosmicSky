# Architecture Diagram

Stardust follows Clean Architecture by feature. Each feature owns its domain contracts, data implementations, and presentation state/UI.

```text
Flutter UI
  |
  | ConsumerWidget / ConsumerStatefulWidget
  v
Presentation Layer
  screens, widgets, Riverpod notifiers/providers
  |
  v
Domain Layer
  entities, repository interfaces, service interfaces, use-case-ready APIs
  |
  v
Data Layer
  Firebase repositories, API repositories, mock/local repositories
  |
  v
External Services
  Firebase Auth, Firestore, Storage, FCM, Analytics, Gemini, device camera/sensors
```

Cross-cutting modules live in `lib/core`:

- `navigation`: GoRouter route graph and bottom shell.
- `providers`: dependency injection and runtime mock/Firebase selection.
- `theme`: Deep Space Premium color, typography, and glow system.
- `services`: camera, sensor, location, and notification abstractions.
- `utils`: astronomy calculations and coordinate projection.
- `widgets`: reusable glass, button, and animated star UI.

The app boots through `ProviderScope`, loads `SharedPreferences`, applies `AppTheme.darkTheme`, and routes through `routerProvider`.
