import 'package:flutter/widgets.dart';

class StardustLocalizations {
  final Locale locale;
  const StardustLocalizations(this.locale);
  static const supportedLocales = [Locale('tr'), Locale('en')];
  static const LocalizationsDelegate<StardustLocalizations> delegate =
      _StardustLocalizationsDelegate();
  static StardustLocalizations of(BuildContext context) =>
      Localizations.of<StardustLocalizations>(context, StardustLocalizations)!;

  static const _tr = <String, String>{
    'appTitle': 'CosmicSyk',
    'authSubtitle': 'Yapay Zekâ Destekli Astronomi Portalı',
    'dashboard': 'Panel',
    'skyMap': 'Gökyüzü',
    'arView': 'AR Görünümü',
    'journal': 'Günlük',
    'settings': 'Ayarlar',
    'settingsTitle': 'Ayarlar',
    'settingsSubtitle': 'Kişisel gözlemevi deneyimini özelleştir',
    'experienceMode': 'Deneyim Modu',
    'beginnerMode': 'Başlangıç Modu',
    'advancedMode': 'Gelişmiş Mod',
    'beginnerDescription': 'Rehberli açıklamalar ve sadeleştirilmiş astronomi.',
    'advancedDescription':
        'Bilimsel değerler, koordinatlar ve daha ayrıntılı araçlar.',
    'language': 'Dil',
    'languageDescription': 'Uygulama arayüz dilini seç.',
    'english': 'İngilizce',
    'turkish': 'Türkçe',
    'aiSettings': 'Yapay Zekâ Hikâye Ayarları',
    'geminiApiKey': 'Gemini API Anahtarı',
    'geminiApiKeyHint': 'Gemini hikâye üretimi için isteğe bağlıdır',
    'backendMode': 'Backend Modu',
    'mockMode': 'Demo Modu',
    'firebaseMode': 'Firebase Modu',
    'mockModeDescription':
        'Bulut kimlik bilgileri olmadan yerel demo verisini kullan.',
    'firebaseModeDescription':
        'Firebase depolarını ve canlı servisleri kullan.',
    'notifications': 'Bildirimler',
    'smartNotifications': 'Akıllı Bildirimler',
    'smartNotificationsDescription':
        'ISS geçişleri, meteor yağmurları, tutulmalar ve gözlem fırsatları.',
    'themeSelection': 'Tema Seçimi',
    'deepSpacePremium': 'Derin Uzay Premium',
    'comingSoon': 'Yakında',
    'location': 'Konum',
    'latitude': 'Enlem',
    'longitude': 'Boylam',
    'save': 'Kaydet',
    'saved': 'Kaydedildi',
    'newsScreen': 'Haberler',
    'profileScreen': 'Profil',
    'aligningCosmicTelemetry': 'Kozmik telemetri ayarlanıyor…',
    'retryConnection': 'Bağlantıyı Yeniden Dene',
    'coordinatesCopied': 'Kozmik hikâye koordinatları panoya kopyalandı!',
    'error': 'Hata',
  };
  static const _en = <String, String>{
    'appTitle': 'CosmicSyk',
    'authSubtitle': 'AI Powered Astronomy Portal',
    'dashboard': 'Dashboard',
    'skyMap': 'Sky Map',
    'arView': 'AR View',
    'journal': 'Journal',
    'settings': 'Settings',
    'settingsTitle': 'Settings',
    'settingsSubtitle': 'Personalize your observatory experience',
    'experienceMode': 'Experience Mode',
    'beginnerMode': 'Beginner Mode',
    'advancedMode': 'Advanced Mode',
    'beginnerDescription': 'Guided explanations and simplified astronomy.',
    'advancedDescription': 'Scientific values, coordinates, and deeper tools.',
    'language': 'Language',
    'languageDescription': 'Choose the app interface language.',
    'english': 'English',
    'turkish': 'Turkish',
    'notifications': 'Notifications',
    'smartNotifications': 'Smart Notifications',
    'smartNotificationsDescription':
        'ISS flyovers, meteor showers, eclipses, and sky opportunities.',
    'themeSelection': 'Theme Selection',
    'deepSpacePremium': 'Deep Space Premium',
    'comingSoon': 'Coming soon',
    'location': 'Location',
    'latitude': 'Latitude',
    'longitude': 'Longitude',
    'save': 'Save',
    'saved': 'Saved',
    'aligningCosmicTelemetry': 'Aligning cosmic telemetry…',
    'retryConnection': 'Retry Connection',
    'coordinatesCopied': 'Cosmic story coordinates copied!',
    'error': 'Error',
  };
  String text(String key) =>
      (locale.languageCode == 'en' ? _en[key] : _tr[key]) ?? _tr[key] ?? key;
}

class _StardustLocalizationsDelegate
    extends LocalizationsDelegate<StardustLocalizations> {
  const _StardustLocalizationsDelegate();
  @override
  bool isSupported(Locale locale) =>
      const ['tr', 'en'].contains(locale.languageCode);
  @override
  Future<StardustLocalizations> load(Locale locale) async =>
      StardustLocalizations(locale);
  @override
  bool shouldReload(_StardustLocalizationsDelegate old) => false;
}

extension StardustLocalizationsX on BuildContext {
  StardustLocalizations get l10n => StardustLocalizations.of(this);
}
