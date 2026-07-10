# Folder Structure Guide

```text
lib/
  main.dart
  core/
    animations/
    constants/
    extensions/
    navigation/
    providers/
    services/
    theme/
    utils/
    widgets/
  features/
    authentication/
    dashboard/
    story_engine/
    sky_map/
    ar_observation/
    events_center/
    observation_planner/
    cosmic_journal/
    achievements/
    analytics/
    space_news/
    settings/
    profile/
```

Each feature should use this internal shape when it grows:

```text
feature_name/
  data/
    datasources/
    models/
    repositories/
    services/
  domain/
    entities/
    repositories/
    services/
    usecases/
  presentation/
    providers/
    screens/
    widgets/
```

Guidelines:

- Domain code must not import Flutter widgets or Firebase classes.
- Presentation code depends on Riverpod providers and domain entities.
- Data code implements domain contracts with Firebase, API, mock, or local storage.
- Shared UI belongs in `core/widgets`; feature-specific UI belongs in that feature.
- Shared astronomy math belongs in `core/utils/astronomy_utils.dart`.
