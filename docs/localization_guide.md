# Localization (Dil Desteği) Rehberi

## Genel Bakış

Stardust uygulaması, **multi-language support** (çok dilli destek) ile kullanıcıların tercih ettikleri dilde uygulamayı kullanabilmesini sağlar.

### Desteklenen Diller
- 🇬🇧 **İngilizce (English)** - `en`
- 🇹🇷 **Türkçe (Turkish)** - `tr`

---

## Nasıl Çalışır?

### 1. **Otomatik Dil Algılaması & Değişimi**

Kullanıcı Settings ekranında dil seçtiğinde:
- Dil seçimi otomatik olarak `SharedPreferences`'te kaydedilir
- Tüm uygulama UI **anında güncellenir**
- Seçim uygulamayı yeniden açtığında hatırlanır

### 2. **Metin Çevirisi Sistemi**

Tüm metinler `l10n.text('key')` ile kullanılır:

```dart
// English ve Turkish çeviriler
Text(context.l10n.text('appTitle'))       // "Stardust" / "Stardust"
Text(context.l10n.text('dashboard'))      // "Dashboard" / "Panel"
Text(context.l10n.text('settings'))       // "Settings" / "Ayarlar"
```

---

## Yeni Metin Ekleme

### Adım 1: Localization Dosyasını Açın
[lib/core/localization/stardust_localizations.dart](../lib/core/localization/stardust_localizations.dart)

### Adım 2: Çeviriler Ekleyin
Hem İngilizce hem Türkçe çeviriyi ekleyin:

```dart
static const _translations = {
  'en': {
    'myNewKey': 'My new text in English',
    // ... diğer metinler
  },
  'tr': {
    'myNewKey': 'Türkçedeki metni burada yazın',
    // ... diğer metinler
  },
};
```

### Adım 3: Kodda Kullanın
```dart
import 'package:stardust/core/localization/stardust_localizations.dart';

class MyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(context.l10n.text('myNewKey'));
  }
}
```

---

## Önemli Kurallar

### ✅ Doğru Kullanım
```dart
// ✓ Localization kullanın
Text(context.l10n.text('dashboard'))

// ✓ BuildContext'te erişin
final l10n = context.l10n;
Text(l10n.text('settings'))
```

### ❌ Yanlış Kullanım
```dart
// ✗ Hard-coded metinler (çevirişe hazır değil)
Text('Dashboard')

// ✗ Sabit dizeler
const text = 'Settings';
```

---

## Mevcut Çeviriler

### Navigasyon & Menu
| Anahtar | İngilizce | Türkçe |
|---------|-----------|--------|
| `dashboard` | Dashboard | Panel |
| `skyMap` | Sky Map | Gökyüzü |
| `arView` | AR View | AR Görünüm |
| `journal` | Journal | Günlük |
| `settings` | Settings | Ayarlar |

### Ayarlar (Settings)
| Anahtar | İngilizce | Türkçe |
|---------|-----------|--------|
| `language` | Language | Dil |
| `english` | English | İngilizce |
| `turkish` | Turkish | Türkçe |
| `beginnerMode` | Beginner Mode | Başlangıç Modu |
| `advancedMode` | Advanced Mode | Gelişmiş Mod |
| `experienceMode` | Experience Mode | Deneyim Modu |

### İletişim & Bildirimleri
| Anahtar | İngilizce | Türkçe |
|---------|-----------|--------|
| `save` | Save | Kaydet |
| `saved` | Saved | Kaydedildi |
| `error` | Error | Hata |
| `retryConnection` | Retry Connection | Bağlantıyı Yeniden Dene |

---

## Teknik Detaylar

### Provider (Redux-like State Management)
```dart
// lib/core/providers/config_providers.dart

final appLanguageCodeProvider = NotifierProvider<SettingsNotifier<String>, String>(
  () => SettingsNotifier<String>('stardust_language_code', 'en'),
);
```

Dil seçimi değiştiğinde:
```dart
ref.read(appLanguageCodeProvider.notifier).update('tr');
```

### MaterialApp Configuration
[lib/main.dart](../lib/main.dart) konfigurasyonu:

```dart
MaterialApp.router(
  locale: Locale(languageCode),  // Dinamik dil
  supportedLocales: StardustLocalizations.supportedLocales,
  localizationsDelegates: const [
    StardustLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    // ... diğer delegateler
  ],
)
```

---

## Dil Değişimi Testi

1. **Settings Ekranını Açın**
   - Ana menüden "Settings"e tıklayın

2. **Dil Seçin**
   - Language açılır menüsünden "Turkish" seçin
   - UI **anında Türkçeye** çevrilir

3. **Diğer Sayfaları Kontrol Edin**
   - Dashboard, Sky Map, Journal vb. tüm sayfalar Türkçe olacak

4. **Tekrar İngilizceye Dönün**
   - Aynı menüden "English" seçin

---

## Ekran Örnekleri

### Settings Ekranında Dil Seçimi
```
┌─────────────────────────────────────┐
│  ⚙️  AYARLAR                         │
├─────────────────────────────────────┤
│  🌐 DIL                              │
│  [Açılır Menü: Türkçe ▼]            │
│  "Uygulama arayüz dilini seç"      │
│                                     │
│  [Kaydet]                           │
└─────────────────────────────────────┘
```

---

## Sorun Giderme

### Metin Görünmüyorsa
- Çevirinin `stardust_localizations.dart` dosyasında olduğundan emin olun
- Anahtar adının doğru yazıldığını kontrol edin (case-sensitive)

### Dil Değişmiyorsa
- App'ı yeniden başlatmak gerekebilir
- `flutter pub get` ve `flutter clean` çalıştırın

### Yeni Metinler Eklendikten Sonra Hata
- Tüm çeviriler (en + tr) eklediğinizi kontrol edin
- BuildContext kullanarak `context.l10n.text('key')` çağırın

---

## API Referansı

### Extension Method
```dart
// BuildContext'te kullanılabilir
extension StardustLocalizationsX on BuildContext {
  StardustLocalizations get l10n => StardustLocalizations.of(this);
}
```

### Static Method
```dart
// Doğrudan çeviriye erişin
StardustLocalizations.of(context).text('appTitle')
```

---

## Gelecek Geliştirmeler

- [ ] Yeni diller eklemek (FR, DE, ES, vb.)
- [ ] RTL (Sağdan Sola) diller desteği (AR, HE)
- [ ] JSON dosyalarından çeviriler yüklemek
- [ ] Cümlelerde dinamik değerler {{name}} desteği
- [ ] Pluralization (çoğul) desteği

---

## İletişim

Localization ile ilgili sorularınız varsa, geliştirici ekibine başvurun.
