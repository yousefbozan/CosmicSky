import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppDataMode { mock, live }

class SettingsNotifier<T> extends Notifier<T> {
  final String _key;
  final T _defaultValue;

  SettingsNotifier(this._key, this._defaultValue);

  @override
  T build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    if (T == bool) {
      return (prefs.getBool(_key) ?? _defaultValue as bool) as T;
    }
    if (T == String) {
      return (prefs.getString(_key) ?? _defaultValue as String) as T;
    }
    if (T == int) {
      return (prefs.getInt(_key) ?? _defaultValue as int) as T;
    }
    return _defaultValue;
  }

  Future<void> update(T newValue) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = newValue;
    if (newValue is bool) {
      await prefs.setBool(_key, newValue);
    } else if (newValue is String) {
      await prefs.setString(_key, newValue);
    } else if (newValue is int) {
      await prefs.setInt(_key, newValue);
    }
  }
}

class StringStateNotifier extends Notifier<String> {
  final String initialValue;

  StringStateNotifier(this.initialValue);

  @override
  String build() => initialValue;

  void update(String value) {
    state = value;
  }
}

// SharedPreferences provider (initialized in main.dart)
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences not initialized');
});

// Beginner vs Advanced Mode toggle (default: true / Beginner)
final beginnerModeProvider = NotifierProvider<SettingsNotifier<bool>, bool>(
  () => SettingsNotifier<bool>('stardust_beginner_mode', true),
);

// Firebase Enabled vs local Mock mode (default: false / Mock mode for instant running)
final firebaseEnabledProvider = NotifierProvider<SettingsNotifier<bool>, bool>(
  () => SettingsNotifier<bool>('stardust_firebase_enabled', false),
);

final dataModeProvider = NotifierProvider<SettingsNotifier<String>, String>(
  () => SettingsNotifier<String>('stardust_data_mode', AppDataMode.mock.name),
);

final useDeviceLocationProvider =
    NotifierProvider<SettingsNotifier<bool>, bool>(
      () => SettingsNotifier<bool>('stardust_use_device_location', false),
    );

final nasaApiKeyProvider = NotifierProvider<SettingsNotifier<String>, String>(
  () => SettingsNotifier<String>('stardust_nasa_api_key', ''),
);

final weatherApiKeyProvider =
    NotifierProvider<SettingsNotifier<String>, String>(
      () => SettingsNotifier<String>('stardust_weather_api_key', ''),
    );

final hasSeenOnboardingProvider =
    NotifierProvider<SettingsNotifier<bool>, bool>(
      () => SettingsNotifier<bool>('stardust_has_seen_onboarding', false),
    );
final hasCompletedSetupProvider =
    NotifierProvider<SettingsNotifier<bool>, bool>(
      () => SettingsNotifier<bool>('stardust_has_completed_setup', false),
    );
final smartNotificationsEnabledProvider =
    NotifierProvider<SettingsNotifier<bool>, bool>(
      () => SettingsNotifier<bool>('stardust_smart_notifications', true),
    );

// Gemini API Key (default: empty string)
final geminiApiKeyProvider = NotifierProvider<SettingsNotifier<String>, String>(
  () => SettingsNotifier<String>('stardust_gemini_api_key', ''),
);

// AI Model Provider (default: 'gemini' | 'groq')
final aiModelProvider = NotifierProvider<SettingsNotifier<String>, String>(
  () => SettingsNotifier<String>('stardust_ai_model', 'gemini'),
);

// User Latitude (default: 37.7749 for San Francisco/mock calculations)
final userLatitudeProvider = NotifierProvider<SettingsNotifier<String>, String>(
  () => SettingsNotifier<String>('stardust_user_latitude', '37.7749'),
);

// User Longitude (default: -122.4194)
final userLongitudeProvider =
    NotifierProvider<SettingsNotifier<String>, String>(
      () => SettingsNotifier<String>('stardust_user_longitude', '-122.4194'),
    );

// User location description (default: "San Francisco, USA")
final userLocationNameProvider = NotifierProvider<StringStateNotifier, String>(
  () => StringStateNotifier('San Francisco, USA'),
);

// App interface language (default: English)
final appLanguageCodeProvider =
    NotifierProvider<SettingsNotifier<String>, String>(
      () => SettingsNotifier<String>('stardust_language_code', 'tr'),
    );
