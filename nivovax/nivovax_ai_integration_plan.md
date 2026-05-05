# Nivovax AI Mevcut Uygulamaya Entegrasyon Planı

## Entegrasyon Stratejisi

**Amaç:** Mevcut UI tasarımını ve ekran yapısını bozmadan AI sistemini entegre etmek.

---

## Adım 1: pubspec.yaml'a Dependencies Ekle

Mevcut pubspec.yaml'a şu paketleri ekle:

```yaml
dependencies:
  # Mevcut dependencies...
  
  # AI için yeni dependencies (opsiyonel - zaten varsa ekleme)
  # http: ^1.6.0  # Mevcut olabilir
  # cloud_firestore: ^6.2.0  # Mevcut
```

---

## Adım 2: AI Klasörlerini Oluştur

Mevcut Flutter yapısına AI klasörlerini ekle:

```bash
# AI modelleri
mkdir lib/models/ai

# AI servisleri
mkdir lib/services/ai

# AI repository'leri
mkdir lib/repositories/ai

# AI core logic
mkdir lib/core/ai

# AI ekranları
mkdir lib/screens/ai

# AI widget'ları
mkdir lib/widgets/ai
```

---

## Adım 3: main.dart'a AI Servislerini Ekle

### Değiştirilecek Dosya: lib/main.dart

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/home_screen.dart';
import 'screens/book_detail_screen.dart';

// AI servisleri import
import 'services/ai/ai_chat_service.dart';
import 'services/ai/ai_memory_service.dart';
import 'services/ai/ai_recommendation_service.dart';
import 'core/ai/chat_engine.dart';
import 'core/ai/memory_engine.dart';
import 'core/ai/recommendation_engine.dart';
import 'repositories/ai/ai_chat_repository.dart';
import 'repositories/ai/ai_memory_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // AI servislerini başlat
  final chatEngine = ChatEngine();
  final memoryEngine = MemoryEngine();
  final recommendationEngine = RecommendationEngine();

  final chatRepository = AiChatRepository();
  final memoryRepository = AiMemoryRepository();

  final aiChatService = AiChatService(
    chatEngine: chatEngine,
    chatRepository: chatRepository,
  );

  final aiMemoryService = AiMemoryService(
    memoryEngine: memoryEngine,
    memoryRepository: memoryRepository,
  );

  final aiRecommendationService = AiRecommendationService(
    recommendationEngine: recommendationEngine,
  );

  runApp(MyApp(
    aiChatService: aiChatService,
    aiMemoryService: aiMemoryService,
    aiRecommendationService: aiRecommendationService,
  ));
}

class MyApp extends StatelessWidget {
  final AiChatService aiChatService;
  final AiMemoryService aiMemoryService;
  final AiRecommendationService aiRecommendationService;

  const MyApp({
    super.key,
    required this.aiChatService,
    required this.aiMemoryService,
    required this.aiRecommendationService,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nivovax',
      // Mevcut theme...
      home: HomeScreen(
        aiChatService: aiChatService,
        aiRecommendationService: aiRecommendationService,
      ),
    );
  }
}
```

---

## Adım 4: HomeScreen'e AI Widget Ekle (Opsiyonel)

### Değiştirilecek Dosya: lib/screens/home_screen.dart

```dart
import 'package:flutter/material.dart';
// Mevcut importlar...

// AI widget import
import '../widgets/ai/ai_recommendation_card.dart';

class HomeScreen extends StatefulWidget {
  final AiChatService? aiChatService;
  final AiRecommendationService? aiRecommendationService;

  const HomeScreen({
    super.key,
    this.aiChatService,
    this.aiRecommendationService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Mevcut state...

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Mevcut app bar...
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Mevcut içerikler...
            
            // AI Önerisi Widget (YENİ - opsiyonel)
            if (widget.aiRecommendationService != null)
              AiRecommendationCard(
                aiRecommendationService: widget.aiRecommendationService!,
              ),
            
            // Mevcut diğer içerikler...
          ],
        ),
      ),
      
      // Mevcut bottom navigation...
    );
  }
}
```

---

## Adım 5: BookDetailScreen'e AI Önerisi Ekle (Opsiyonel)

### Değiştirilecek Dosya: lib/screens/book_detail_screen.dart

```dart
import 'package:flutter/material.dart';
// Mevcut importlar...

// AI import (opsiyonel)
import '../widgets/ai/ai_recommendation_card.dart';

class BookDetailScreen extends StatefulWidget {
  final Book book;
  final AiRecommendationService? aiRecommendationService;

  const BookDetailScreen({
    super.key,
    required this.book,
    this.aiRecommendationService,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

// Mevcut kod...
// build metodunun sonuna AI widget ekle:

@override
Widget build(BuildContext context) {
  return Scaffold(
    // Mevcut body...
    body: Column(
      children: [
        // Mevcut içerikler...
        
        // AI Önerisi Widget (YENİ - opsiyonel)
        if (widget.aiRecommendationService != null)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: AiRecommendationCard(
              aiRecommendationService: widget.aiRecommendationService!,
              bookId: widget.book.id,
            ),
          ),
        
        // Mevcut diğer içerikler...
      ],
    ),
  );
}
```

---

## Adım 6: Yeni AI Chat Ekranı Ekle (Opsiyonel)

### Yeni Dosya: lib/screens/ai/ai_chat_screen.dart

```dart
import 'package:flutter/material.dart';
import '../../services/ai/ai_chat_service.dart';
import '../../models/ai/ai_message.dart';
import '../../widgets/ai/ai_chat_bubble.dart';

class AiChatScreen extends StatefulWidget {
  final AiChatService aiChatService;

  const AiChatScreen({super.key, required this.aiChatService});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<AiMessage> _messages = [];
  bool _isLoading = false;

  Future<void> _sendMessage() async {
    final message = _controller.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _controller.clear();
      _isLoading = true;
      _messages.add(AiMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'user',
        role: 'user',
        content: message,
        timestamp: DateTime.now(),
      ));
    });

    try {
      final response = await widget.aiChatService.chat(message, null);
      
      setState(() {
        _messages.add(AiMessage(
          id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
          userId: 'user',
          role: 'assistant',
          content: response,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Asistan'),
        backgroundColor: const Color(0xFF6366F1),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return AiChatBubble(message: _messages[index]);
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Mesaj yaz...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.send),
                  color: const Color(0xFF6366F1),
                  onPressed: _isLoading ? null : _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## Adım 7: Navigation'a AI Chat Ekranını Ekle (Opsiyonel)

### Değiştirilecek Dosya: lib/screens/home_screen.dart (veya navigation tanımlanan yer)

```dart
// Bottom navigation veya drawer'a AI Chat butonu ekle

FloatingActionButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AiChatScreen(
          aiChatService: widget.aiChatService!,
        ),
      ),
    );
  },
  backgroundColor: const Color(0xFF6366F1),
  child: const Icon(Icons.chat, color: Colors.white),
),
```

---

## Adım 8: AI Widget'ları Oluştur

### Yeni Dosya: lib/widgets/ai/ai_chat_bubble.dart

```dart
import 'package:flutter/material.dart';
import '../../models/ai/ai_message.dart';

class AiChatBubble extends StatelessWidget {
  final AiMessage message;

  const AiChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';
    
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUser 
              ? const Color(0xFF6366F1) 
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        constraints: const BoxConstraints(
          maxWidth: 280,
        ),
        child: Text(
          message.content,
          style: TextStyle(
            color: isUser ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}
```

### Yeni Dosya: lib/widgets/ai/ai_recommendation_card.dart

```dart
import 'package:flutter/material.dart';
import '../../services/ai/ai_recommendation_service.dart';

class AiRecommendationCard extends StatefulWidget {
  final AiRecommendationService aiRecommendationService;
  final String? bookId;

  const AiRecommendationCard({
    super.key,
    required this.aiRecommendationService,
    this.bookId,
  });

  @override
  State<AiRecommendationCard> createState() => _AiRecommendationCardState();
}

class _AiRecommendationCardState extends State<AiRecommendationCard> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _recommendations = [];

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    // Mock data - gerçekte backend'den al
    setState(() {
      _isLoading = false;
      _recommendations = [
        {
          'title': 'Suç ve Ceza',
          'author': 'Fyodor Dostoyevski',
          'reason': 'Felsefe kitaplarını sevdiğin için önerildi',
          'score': 0.9,
        },
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Text(
                'AI Önerisi',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._recommendations.map((rec) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rec['title'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  rec['author'],
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                Text(
                  rec['reason'],
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
```

---

## Entegrasyon Kontrol Listesi

### Zorunlu Değişiklikler
- [ ] pubspec.yaml'a dependencies ekle
- [ ] AI klasörlerini oluştur
- [ ] AI modellerini oluştur
- [ ] AI servislerini oluştur
- [ ] AI repository'lerini oluştur
- [ ] AI engine'leri oluştur
- [ ] main.dart'a AI servislerini başlat

### Opsiyonel Değişiklikler (UI'a Etki Eder)
- [ ] HomeScreen'e AI widget ekle
- [ ] BookDetailScreen'e AI widget ekle
- [ ] AI Chat ekranı oluştur
- [ ] Navigation'a AI Chat butonu ekle
- [ ] AI widget'ları oluştur

---

## Rollback Planı

Eğer AI sistemi kaldırılmak istenirse:

1. main.dart'dan AI servislerini kaldır
2. HomeScreen ve BookDetailScreen'den AI widget'larını kaldır
3. AI klasörlerini sil
4. pubspec.yaml'dan AI dependencies'leri kaldır

---

## Test Planı

### 1. Basit Test
- Uygulamayı aç
- AI önerisi widget'ının görünüp görünmediğini kontrol et
- Hata olmadığını kontrol et

### 2. AI Chat Testi
- AI Chat ekranını aç
- Mesaj gönder
- AI cevabını kontrol et

### 3. Recommendation Testi
- Öneri widget'ını kontrol et
- Önerilerin doğru görünüp görünmediğini kontrol et

---

## Önemli Notlar

✅ **Mevcut UI Değişmez:** AI widget'ları opsiyonel, mevcut ekranlar değişmez
✅ **Modüler Yapı:** AI sistemi bağımsız çalışır
✅ **Kolay Kaldırma:** İstenirse kolayca kaldırılabilir
✅ **Performance:** AI işlemleri async, UI'ı bloke etmez
