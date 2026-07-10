# API Integration Guide

## AI Story Engine

`StoryEngineService` defines the app contract:

```text
generateDailyStory(location, date, moon phase, visible planets, weather/events)
```

Implementations:

- `MockStoryEngineService`: deterministic procedural story generation.
- `GeminiStoryEngineService`: Gemini-backed generation path.

Production recommendations:

- Keep Gemini keys out of mobile binaries.
- Proxy requests through Cloud Functions when possible.
- Cache daily stories per user/date/location to reduce cost and latency.
- Keep prompts science-only and explicitly reject horoscope/astrology framing.

## Space News

`SpaceNewsRepository` supports mock and API-backed sources. Production feeds can aggregate:

- NASA news/RSS/API sources.
- ESA news feeds.
- SpaceX public launch data.
- Curated astronomy news RSS feeds.

Normalize incoming articles into `SpaceNewsArticle`, then cache for offline reading and bookmarks.

## Notifications

Use `NotificationService` for:

- FCM token setup.
- Event reminders.
- ISS flyover notifications.
- Rare celestial event alerts.
- Observation opportunity nudges.

Cloud Functions are the right place for scheduled event matching and push fan-out.

## AR And Sensor Data

`CameraService` and `SensorsService` isolate platform APIs. Keep rendering math separate from device streams so it can be unit tested without a camera or physical device.
