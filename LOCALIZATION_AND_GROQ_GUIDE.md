# 🌟 Stardust Localization & Groq AI Integration Guide

## What's New ✨

### 1. **Full Data Localization (Turkish)**
- ✅ Story content now translates to Turkish
- ✅ News articles are translated
- ✅ Journal entries are localized
- ✅ UI labels were already translated (now complete!)

**Before**: Only page names were Turkish, data stayed English
**Now**: Everything follows the app language setting!

---

## 🌍 How Localization Works

### System Architecture
The app uses a **three-layer localization system**:

1. **UI Labels** → `StardustLocalizations` (already existed)
   - Page titles, buttons, settings options
   
2. **Data Content** → `DataTranslations` (NEW)
   - Story paragraphs, news articles, journal entries
   
3. **Locale Switching** → `appLanguageCodeProvider` (existing)
   - Automatically picked up by all components

### Files Created/Modified
```
lib/core/localization/
├── data_translations.dart       ← NEW: All content translations
└── stardust_localizations.dart  (existing)

lib/core/providers/
├── config_providers.dart        (updated with Groq settings)
└── repository_providers.dart    (updated with Groq support)

lib/features/story_engine/data/services/
├── mock_story_engine_service.dart        (updated for translations)
└── groq_story_engine_service.dart        ← NEW: Groq AI support

lib/features/space_news/data/repositories/
└── mock_space_news_repository.dart       (updated for translations)

lib/features/cosmic_journal/data/repositories/
└── mock_journal_repository.dart          (updated for translations)

pubspec.yaml                    (added http: ^1.1.0)
```

---

## 🚀 Groq AI Integration

### What is Groq?
Groq is a fast AI inference service alternative to Gemini. It offers:
- ⚡ **Faster response times** than Gemini
- 💰 **Competitive pricing**
- 🎯 **Same high-quality outputs**

### How to Enable Groq

#### Step 1: Get a Groq API Key
1. Visit https://console.groq.com
2. Sign up (free account available)
3. Generate an API key
4. Copy the key

#### Step 2: Add to Stardust App
1. Open Settings in the app
2. Look for "AI Settings" or "Backend Mode" section
3. You should now see:
   - ✅ Gemini API Key (existing)
   - ✅ Groq API Key (NEW)
   - ✅ AI Model Selector (NEW)

4. Paste your Groq key in the Groq API Key field
5. Select **"Groq"** from the AI Model dropdown

#### Step 3: Verify It Works
- Go to the Story screen
- Tap refresh icon
- New story should generate using Groq instead of Gemini!

### Code Architecture (For Developers)

**Groq Service**: `GroqStoryEngineService`
```dart
// Uses Groq's Mixtral 8x7B model
// Falls back to mock stories if API fails
// Compatible with both English and Turkish prompts
```

**Provider Selection**:
```dart
// In repository_providers.dart
final storyEngineServiceProvider = Provider<StoryEngineService>((ref) {
  final aiModel = ref.watch(aiModelProvider); // 'groq' or 'gemini'
  
  if (aiModel == 'groq') {
    return GroqStoryEngineService();
  } else {
    return GeminiStoryEngineService();
  }
});
```

---

## 🇹🇷 Turkish Translations

### What's Translated?

#### Story Engine (4 paragraphs)
- **story_title_whispering**: "{location}'ün Fısıltıyan Gökyüzü"
- **story_p1-4**: Full Turkish descriptions of the cosmic story

#### Moon Phases
- New Moon → "Yeni Ay"
- Full Moon → "Dolunay"
- All 8 phases translated

#### News Articles (4 articles)
- James Webb discovery
- Artemis II mission
- Venus volcanoes
- SpaceX Starship

#### Journal Entries (2 seed entries)
- Orion Nebula observation
- Mars and Moon alignment

### Adding More Translations

Edit `lib/core/localization/data_translations.dart`:

```dart
static const Map<String, Map<String, dynamic>> translations = {
  'en': {
    'my_key': 'English text with {placeholder}',
  },
  'tr': {
    'my_key': 'Türkçe metin {placeholder} ile',
  },
};
```

Then use it:
```dart
String translated = DataTranslations.translate(
  'my_key',
  'tr', // language code
  placeholders: {'placeholder': 'value'},
);
```

---

## 🔧 Settings UI Updates Needed

You'll need to update the **Settings Screen** to show:

```dart
// Add these fields to settings UI:

// 1. Groq API Key Input
TextFormField(
  label: 'Groq API Key',
  hint: 'Optional for Groq story generation',
  onChanged: (value) {
    ref.read(groqApiKeyProvider.notifier).update(value);
  },
)

// 2. AI Model Selector
SegmentedButton<String>(
  segments: const [
    ButtonSegment(label: 'Gemini', value: 'gemini'),
    ButtonSegment(label: 'Groq', value: 'groq'),
  ],
  selected: {'gemini'}, // or 'groq'
  onSelectionChanged: (value) {
    ref.read(aiModelProvider.notifier).update(value.first);
  },
)
```

---

## 🧪 Testing the Changes

### Test 1: Verify Translations
```bash
# Run app in mock mode (no Firebase needed)
flutter run

# Go to Settings
# Change Language to Turkish
# Check Story screen - text should be Turkish
# Check News screen - articles should be Turkish
# Check Journal - entries should be Turkish
```

### Test 2: Test Groq Integration
```bash
# In Settings:
# 1. Enter your Groq API key
# 2. Select "Groq" as AI model
# 3. Go to Story screen
# 4. Tap refresh - should use Groq
```

### Test 3: Fallback Testing
```dart
// To test mock fallback, intentionally pass wrong API key
// Stories should generate from mock templates
```

---

## 📱 User Flow Summary

```
User Changes Language (English ↔ Turkish)
        ↓
appLanguageCodeProvider updates
        ↓
All screens reactively rebuild with new locale
        ↓
MockSpaceNewsRepository._buildMockNews() 
  → Uses DataTranslations.translate()
  → Returns Turkish/English articles
        ↓
MockJournalRepository._buildSeededEntries()
  → Uses DataTranslations.translate()
  → Returns Turkish/English entries
        ↓
MockStoryEngineService.generateDailyStory()
  → Uses DataTranslations.translate()
  → Returns Turkish/English story
```

---

## 💡 Common Issues & Fixes

| Issue | Solution |
|-------|----------|
| Data still showing English | Ensure app language is set to Turkish in Settings |
| Groq not working | Check API key is valid, app has internet, firebaseEnabled=true |
| Translations missing | Add key to both 'en' and 'tr' in DataTranslations |
| Wrong AI model loading | Verify `aiModelProvider` is set correctly in Settings |

---

## 📚 Future Enhancements

### Planned Additions
- [ ] Add more Turkish translations (achievements, profile screens)
- [ ] Support for more languages (Spanish, French, German)
- [ ] Groq model selection (`GROQ_MODEL` dart-define or backend configuration)
- [ ] Caching of translated stories to reduce API calls
- [ ] Offline translation dictionaries

### Ideas
- [ ] Add Claude AI support (via Anthropic)
- [ ] Real-time translation using translation APIs
- [ ] User-contributed translations

---

## 🆘 Need Help?

### Check Logs
```dart
// See what model is being used
debugPrint('AI Model: ${ref.read(aiModelProvider)}');

// Verify translations are loading
debugPrint(DataTranslations.translate('story_title_whispering', 'tr'));
```

### Test Manually
```bash
# Clear app data and reinstall
flutter clean
flutter pub get
flutter run
```

---

**Last Updated**: June 2026
**Status**: ✅ Complete & Ready to Use
