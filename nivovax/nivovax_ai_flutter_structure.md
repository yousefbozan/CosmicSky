# Nivovax AI Flutter Klasör Yapısı

## Mevcut Uygulama Yapısı
```
lib/
├── models/
├── services/
├── screens/
├── widgets/
└── main.dart
```

## AI Sistemi Entegrasyonu (Mevcut Yapıyı Bozmadan)

```
lib/
├── models/
│   └── ai/                          # Yeni: AI modelleri
│       ├── ai_message.dart          # Chat mesajı modeli
│       ├── ai_memory.dart           # Memory modeli
│       ├── ai_recommendation.dart    # Öneri modeli
│       └── user_behavior.dart       # Kullanıcı davranışı modeli
│
├── services/
│   ├── api_service.dart             # Mevcut
│   ├── auth_service.dart            # Mevcut
│   └── ai/                          # Yeni: AI servisleri
│       ├── ai_service.dart          # Ana AI service interface
│       ├── ai_chat_service.dart     # Chat servisi
│       ├── ai_memory_service.dart   # Memory servisi
│       ├── ai_recommendation_service.dart  # Öneri servisi
│       └── ai_sentiment_service.dart      # Duygu analizi servisi
│
├── repositories/
│   └── ai/                          # Yeni: AI repository'leri
│       ├── ai_repository.dart       # Ana repository interface
│       ├── ai_chat_repository.dart  # Chat repository
│       ├── ai_memory_repository.dart # Memory repository
│       └── ai_recommendation_repository.dart # Öneri repository
│
├── core/
│   └── ai/                          # Yeni: AI core logic
│       ├── ai_engine.dart           # Ana AI motoru
│       ├── chat_engine.dart         # Chat motoru
│       ├── memory_engine.dart       # Memory motoru
│       ├── recommendation_engine.dart # Öneri motoru
│       └── sentiment_engine.dart    # Duygu analizi motoru
│
├── screens/
│   ├── home_screen.dart             # Mevcut (değişmeyecek)
│   ├── book_detail_screen.dart      # Mevcut (değişmeyecek)
│   └── ai/                          # Yeni: AI ekranları
│       ├── ai_chat_screen.dart      # AI chat ekranı
│       └── ai_recommendations_screen.dart # AI öneriler ekranı
│
├── widgets/
│   ├── (mevcut widgetlar)           # Değişmeyecek
│   └── ai/                          # Yeni: AI widget'ları
│       ├── ai_chat_bubble.dart      # Chat balonu
│       ├── ai_recommendation_card.dart # Öneri kartı
│       └── ai_memory_indicator.dart # Memory göstergesi
│
└── main.dart                        # Mevcut (minimal değişiklik)
```

## Entegrasyon Stratejisi

### 1. Minimal Değişiklik
- Mevcut ekranlara sadece AI widget'ları ekle
- Mevcut servisleri değiştirme
- Yeni servisleri bağımsız olarak ekle

### 2. Kullanım Örneği
```dart
// Mevcut home_screen.dart içine AI önerisi ekle
import '../widgets/ai/ai_recommendation_card.dart';

// HomeScreen build metoduna ekle:
Widget build(BuildContext context) {
  return Scaffold(
    body: Column(
      children: [
        // Mevcut içerikler...
        AiRecommendationCard(),  // Yeni AI widget
      ],
    ),
  );
}
```

### 3. Dependency Injection
```dart
// main.dart içine AI servislerini ekle
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Mevcut Firebase init...
  
  // AI servisleri init
  final aiService = AiService();
  final aiChatService = AiChatService(aiService);
  final aiRecommendationService = AiRecommendationService(aiService);
  
  runApp(MyApp(
    aiService: aiService,
    aiChatService: aiChatService,
    aiRecommendationService: aiRecommendationService,
  ));
}
```

## Dosya Açıklamaları

### Models (lib/models/ai/)
- **ai_message.dart**: Chat mesajı yapısı
- **ai_memory.dart**: Kullanıcı hafızası yapısı
- **ai_recommendation.dart**: Öneri yapısı
- **user_behavior.dart**: Kullanıcı davranışı analizi

### Services (lib/services/ai/)
- **ai_service.dart**: Ana AI service interface
- **ai_chat_service.dart**: Chat işlemleri
- **ai_memory_service.dart**: Memory işlemleri
- **ai_recommendation_service.dart**: Öneri işlemleri
- **ai_sentiment_service.dart**: Duygu analizi işlemleri

### Repositories (lib/repositories/ai/)
- **ai_repository.dart**: Ana repository interface
- **ai_chat_repository.dart**: Firestore chat işlemleri
- **ai_memory_repository.dart**: Firestore memory işlemleri
- **ai_recommendation_repository.dart**: Firestore öneri işlemleri

### Core (lib/core/ai/)
- **ai_engine.dart**: Ana AI motoru (rule-based + ML)
- **chat_engine.dart**: Chat mantığı
- **memory_engine.dart**: Memory mantığı
- **recommendation_engine.dart**: Öneri mantığı
- **sentiment_engine.dart**: Duygu analizi mantığı

### Screens (lib/screens/ai/)
- **ai_chat_screen.dart**: AI chat ekranı
- **ai_recommendations_screen.dart**: AI öneriler ekranı

### Widgets (lib/widgets/ai/)
- **ai_chat_bubble.dart**: Chat balonu widget
- **ai_recommendation_card.dart**: Öneri kartı widget
- **ai_memory_indicator.dart**: Memory göstergesi widget

## Mevcut Uygulamaya Etkisi

### Değişecek Dosyalar
- `main.dart` - AI servisleri init
- `home_screen.dart` - AI widget ekle (opsiyonel)
- `book_detail_screen.dart` - AI önerisi ekle (opsiyonel)

### Değişmeyecek Dosyalar
- `api_service.dart` - Mevcut API servisi
- `auth_service.dart` - Mevcut auth servisi
- `book_service.dart` - Mevcut book servisi
- Tüm mevcut ekranlar ve widget'lar
- Mevcut UI tasarımı

## Advantages
✅ Mevcut UI tasarımını korur
✅ Modüler ve bağımsız yapı
✅ Kolay test edilebilir
✅ Gelecekte genişletilebilir
✅ Mevcut kodu etkilemez
