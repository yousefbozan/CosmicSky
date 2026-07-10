# Firebase Setup Guide

Stardust ships with mock repositories enabled by default. Firebase can be enabled from settings after credentials are configured.

## Services

Enable these Firebase products:

- Authentication: Email/password and Google provider.
- Cloud Firestore: user profiles, journal entries, achievements, news bookmarks.
- Firebase Storage: observation photos.
- Firebase Cloud Messaging: astronomy event reminders and observation alerts.
- Firebase Analytics: screen views, feature engagement, retention events.
- Cloud Functions: optional ISS flyover/event enrichment and scheduled notification jobs.

## FlutterFire Setup

```bash
dart pub global activate flutterfire_cli
flutterfire configure
flutter pub get
```

This generates `firebase_options.dart`. Import and call `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` before enabling Firebase-backed repositories.

## Runtime Switching

Repository selection is controlled by `firebaseEnabledProvider` in `lib/core/providers/config_providers.dart`.

- `false`: mock/local repositories, suitable for demos and tests.
- `true`: Firebase/API implementations.

## Suggested Firestore Shape

```text
users/{uid}
  displayName
  email
  photoUrl
  xp
  astronomerLevel
  observationStreak

users/{uid}/journalEntries/{entryId}
users/{uid}/achievements/{achievementId}
users/{uid}/bookmarks/{articleId}
events/{eventId}
notifications/{notificationId}
```

Use Firebase Security Rules so users can only read/write their own profile subcollections.
