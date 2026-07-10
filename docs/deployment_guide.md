# Deployment Guide

## Preflight

```bash
flutter analyze
flutter test
flutter pub outdated
```

Review Firebase configuration, app icons, bundle identifiers, permissions, and privacy disclosures before store submission.

## Android

1. Configure `android/app/build.gradle.kts` with the production `applicationId`, version code, and version name.
2. Add release signing credentials through `key.properties` or CI secrets.
3. Build:

```bash
flutter build appbundle --release
```

4. Upload the generated `.aab` to Google Play Console.

## iOS

1. Configure bundle identifier, signing team, capabilities, and Firebase plist in Xcode.
2. Confirm camera, motion, location, and notification usage descriptions in `ios/Runner/Info.plist`.
3. Build:

```bash
flutter build ipa --release
```

4. Upload through Transporter or Xcode Organizer.

## Release Notes Checklist

- Scientific content has no astrology or pseudoscience.
- Mock mode is disabled for production builds.
- Gemini API keys are stored server-side or injected securely.
- Push notification opt-in flow is clear.
- Offline cache behavior is tested with network disabled.
