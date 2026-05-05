import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tema, dil, konum ve bildirim tercihleri (çekmece / Ayarlar ekranı).
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  static const _kTheme = 'settings_theme_mode';
  static const _kLocale = 'settings_locale';
  static const _kLocation = 'settings_location';
  static const _kNotifications = 'settings_notifications';
  static const _kOnboarding = 'settings_onboarding_shown';

  ThemeMode themeMode = ThemeMode.system;
  String localeCode = 'tr';
  String locationLabel = '';
  bool notificationsEnabled = true;
  bool hasSeenOnboarding = false;
  bool isGuest = true;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final themeName = p.getString(_kTheme);
    if (themeName != null) {
      themeMode = ThemeMode.values.firstWhere(
        (e) => e.name == themeName,
        orElse: () => ThemeMode.system,
      );
    }
    localeCode = p.getString(_kLocale) ?? 'tr';
    locationLabel = p.getString(_kLocation) ?? '';
    notificationsEnabled = p.getBool(_kNotifications) ?? true;
    hasSeenOnboarding = p.getBool(_kOnboarding) ?? false;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(_kTheme, mode.name);
  }

  Future<void> setLocaleCode(String code) async {
    localeCode = code;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(_kLocale, code);
  }

  Future<void> setLocationLabel(String value) async {
    locationLabel = value;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(_kLocation, value);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    notificationsEnabled = value;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kNotifications, value);
  }

  Future<void> setOnboardingSeen() async {
    hasSeenOnboarding = true;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kOnboarding, true);
  }

  void setGuest(bool value) {
    isGuest = value;
    notifyListeners();
  }

  Locale? get locale => localeCode.isEmpty ? null : Locale(localeCode);
}
