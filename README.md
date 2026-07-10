# Stardust

Stardust is a premium Flutter astronomy platform that combines scientific sky exploration, AI-generated cosmic storytelling, AR observation concepts, event planning, journaling, achievements, analytics, and space news.

The app is built with Clean Architecture, Riverpod, GoRouter, Firebase-ready repositories, and mock implementations so it can run immediately during development without cloud credentials.

## Highlights

- Deep Space Premium visual system with animated stars, glassmorphism, glow treatments, and Space Grotesk/Inter typography.
- Beginner and Advanced modes for casual skywatchers and experienced observers.
- Firebase-ready authentication, Firestore journal sync, storage, analytics, messaging, and cloud-function integration points.
- Procedural story engine plus Gemini service abstraction.
- CustomPaint sky map with object selection, constellations, bright stars, planets, and Messier objects.
- Sensor/camera-based AR observation mode prototype.
- Observation planner, events center, journal, achievements, analytics dashboard, news hub, profile, and settings.

## Run

```bash
flutter pub get
flutter run
```

The default mode uses local mock repositories. Sign in with any valid-looking email/password or Google mock flow to explore the dashboard.

## Verify

```bash
flutter analyze
flutter test
```

Current test coverage includes moon phase calculations, observation planner scoring, sky map coordinate projection, procedural story generation, journal repository persistence, and app boot smoke coverage.

## Documentation

- [Architecture Diagram](docs/architecture_diagram.md)
- [Firebase Setup Guide](docs/firebase_setup_guide.md)
- [Folder Structure Guide](docs/folder_structure_guide.md)
- [Deployment Guide](docs/deployment_guide.md)
- [API Integration Guide](docs/api_integration_guide.md)
- [State Management Guide](docs/state_management_guide.md)
