# Nivovax AI Örnek Kodlar ve Implementasyon

## Tam Implementasyon Örneği

Bu bölümde mevcut Nivovax uygulamasına AI sistemini nasıl implemente edeceğini adım adım gösteriyorum.

---

## Adım 1: AI Model Dosyalarını Oluştur

### lib/models/ai/ai_message.dart

```dart
class AiMessage {
  final String id;
  final String userId;
  final String role; // 'user' or 'assistant'
  final String content;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  AiMessage({
    required this.id,
    required this.userId,
    required this.role,
    required this.content,
    required this.timestamp,
    this.metadata,
  });

  factory AiMessage.fromJson(Map<String, dynamic> json) {
    return AiMessage(
      id: json['id'],
      userId: json['userId'],
      role: json['role'],
      content: json['content'],
      timestamp: DateTime.parse(json['timestamp']),
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'role': role,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      if (metadata != null) 'metadata': metadata,
    };
  }
}
```

### lib/models/ai/ai_memory.dart

```dart
class AiMemory {
  final String id;
  final String userId;
  final String type; // 'preference', 'conversation', 'behavior'
  final String content;
  final Map<String, dynamic>? metadata;
  final double importanceScore;
  final DateTime createdAt;
  final DateTime lastAccessed;
  final int accessCount;

  AiMemory({
    required this.id,
    required this.userId,
    required this.type,
    required this.content,
    this.metadata,
    required this.importanceScore,
    required this.createdAt,
    required this.lastAccessed,
    required this.accessCount,
  });

  factory AiMemory.fromJson(Map<String, dynamic> json) {
    return AiMemory(
      id: json['id'],
      userId: json['userId'],
      type: json['type'],
      content: json['content'],
      metadata: json['metadata'],
      importanceScore: (json['importanceScore'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
      lastAccessed: DateTime.parse(json['lastAccessed']),
      accessCount: json['accessCount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'content': content,
      if (metadata != null) 'metadata': metadata,
      'importanceScore': importanceScore,
      'createdAt': createdAt.toIso8601String(),
      'lastAccessed': lastAccessed.toIso8601String(),
      'accessCount': accessCount,
    };
  }
}
```

---

## Adım 2: AI Core Engine'leri Oluştur

### lib/core/ai/chat_engine.dart

```dart
import 'dart:math';

class ChatEngine {
  final Random _random = Random();

  final Map<String, List<String>> _intents = {
    'greeting': ['merhaba', 'selam', 'hey', 'hi', 'hello', 'günaydın'],
    'book_recommendation': ['kitap', 'öneri', 'tavsiye', 'recommendation'],
    'thanks': ['teşekkür', 'sağol', 'thanks', 'thank'],
  };

  final Map<String, List<String>> _responses = {
    'greeting': [
      "Merhaba! Bugün sana nasıl yardımcı olabilirim? 📚",
      "Selam! Kitap dünyasına hoş geldin!",
      "Hey! Nivovax AI seninle.",
    ],
    'book_recommendation': [
      "Hangi tür kitapları seversin? Felsefe, psikoloji, roman mı?",
      "Son zamanlarda okuduğun en iyi kitap hangisiydi?",
    ],
    'thanks': [
      "Rica ederim! Başka bir şey sorabilirsin. 😊",
      "Ne demek, her zaman buradayım!",
    ],
    'default': [
      "Bunu anlayamadım. Kitaplarla ilgili sorular sorabilirsin.",
      "Ne tür bir yardıma ihtiyacın var?",
    ],
  };

  String _detectIntent(String message) {
    final lowerMessage = message.toLowerCase();
    
    for (var intent in _intents.keys) {
      for (var keyword in _intents[intent]!) {
        if (lowerMessage.contains(keyword)) {
          return intent;
        }
      }
    }
    
    return 'default';
  }

  Future<String> generateResponse({
    required String message,
    String? conversationId,
    Map<String, dynamic>? context,
  }) async {
    final intent = _detectIntent(message);
    final response = _getResponse(intent);
    
    // Simulate AI processing delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    return response;
  }

  String _getResponse(String intent) {
    final responses = _responses[intent] ?? _responses['default']!;
    return responses[_random.nextInt(responses.length)];
  }
}
```

### lib/core/ai/memory_engine.dart

```dart
class MemoryEngine {
  final List<Map<String, dynamic>> _shortTermMemory = [];
  final List<Map<String, dynamic>> _longTermMemory = [];
  static const int _maxShortTermMemory = 50;
  static const int _maxLongTermMemory = 200;

  Future<Map<String, dynamic>> processMemory({
    required String userId,
    required String type,
    required String content,
    Map<String, dynamic>? metadata,
  }) async {
    final importanceScore = _calculateImportanceScore(type, content, metadata);

    final memory = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'userId': userId,
      'type': type,
      'content': content,
      'metadata': metadata,
      'importanceScore': importanceScore,
      'createdAt': DateTime.now().toIso8601String(),
      'lastAccessed': DateTime.now().toIso8601String(),
      'accessCount': 0,
    };

    if (importanceScore > 0.7) {
      _addToLongTermMemory(memory);
    } else {
      _addToShortTermMemory(memory);
    }

    return memory;
  }

  double _calculateImportanceScore(String type, String content, Map<String, dynamic>? metadata) {
    double score = 0.5;
    
    if (type == 'preference') score += 0.3;
    if (content.length > 20) score += 0.1;
    
    if (metadata != null) {
      if (metadata['rating'] != null && metadata['rating'] > 4) score += 0.2;
      if (metadata['is_favorite'] == true) score += 0.3;
    }
    
    return score.clamp(0.0, 1.0);
  }

  void _addToShortTermMemory(Map<String, dynamic> memory) {
    _shortTermMemory.add(memory);
    if (_shortTermMemory.length > _maxShortTermMemory) {
      _shortTermMemory.removeAt(0);
    }
  }

  void _addToLongTermMemory(Map<String, dynamic> memory) {
    _longTermMemory.add(memory);
    _longTermMemory.sort((a, b) => 
        (b['importanceScore'] as double).compareTo(a['importanceScore'] as double));
    
    if (_longTermMemory.length > _maxLongTermMemory) {
      _longTermMemory.removeLast();
    }
  }

  List<Map<String, dynamic>> retrieveMemories({
    required String userId,
    String? type,
    int limit = 10,
  }) {
    List<Map<String, dynamic>> memories = [];
    
    memories.addAll(_longTermMemory.where((m) => 
        m['userId'] == userId && (type == null || m['type'] == type)));
    
    memories.addAll(_shortTermMemory.where((m) => 
        m['userId'] == userId && (type == null || m['type'] == type)));

    memories.sort((a, b) => 
        (b['importanceScore'] as double).compareTo(a['importanceScore'] as double));

    return memories.take(limit).toList();
  }
}
```

---

## Adım 3: AI Servislerini Oluştur

### lib/services/ai/ai_chat_service.dart

```dart
import '../../models/ai/ai_message.dart';
import '../../core/ai/chat_engine.dart';

class AiChatService {
  final ChatEngine _chatEngine;
  final List<AiMessage> _localMessages = []; // Local storage (gerçekte Firestore)

  AiChatService({required ChatEngine chatEngine}) : _chatEngine = chatEngine;

  Future<String> chat(String message, String? conversationId) async {
    // Save user message locally
    final userMessage = AiMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: 'user',
      role: 'user',
      content: message,
      timestamp: DateTime.now(),
    );
    _localMessages.add(userMessage);

    // Get AI response
    final response = await _chatEngine.generateResponse(
      message: message,
      conversationId: conversationId,
    );

    // Save AI response locally
    final aiMessage = AiMessage(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      userId: 'user',
      role: 'assistant',
      content: response,
      timestamp: DateTime.now(),
    );
    _localMessages.add(aiMessage);

    return response;
  }

  List<AiMessage> getChatHistory() {
    return _localMessages.reversed.toList();
  }
}
```

### lib/services/ai/ai_memory_service.dart

```dart
import '../../core/ai/memory_engine.dart';

class AiMemoryService {
  final MemoryEngine _memoryEngine;

  AiMemoryService({required MemoryEngine memoryEngine}) 
      : _memoryEngine = memoryEngine;

  Future<void> saveMemory({
    required String userId,
    required String type,
    required String content,
    Map<String, dynamic>? metadata,
  }) async {
    await _memoryEngine.processMemory(
      userId: userId,
      type: type,
      content: content,
      metadata: metadata,
    );
  }

  List<Map<String, dynamic>> getMemories({
    required String userId,
    String? type,
    int limit = 10,
  }) {
    return _memoryEngine.retrieveMemories(
      userId: userId,
      type: type,
      limit: limit,
    );
  }
}
```

---

## Adım 4: main.dart'a AI Servislerini Ekle

### lib/main.dart (Güncellenmiş)

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/home_screen.dart';

// AI servisleri
import 'services/ai/ai_chat_service.dart';
import 'services/ai/ai_memory_service.dart';
import 'core/ai/chat_engine.dart';
import 'core/ai/memory_engine.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // AI servislerini başlat
  final chatEngine = ChatEngine();
  final memoryEngine = MemoryEngine();

  final aiChatService = AiChatService(chatEngine: chatEngine);
  final aiMemoryService = AiMemoryService(memoryEngine: memoryEngine);

  runApp(MyApp(
    aiChatService: aiChatService,
    aiMemoryService: aiMemoryService,
  ));
}

class MyApp extends StatelessWidget {
  final AiChatService aiChatService;
  final AiMemoryService aiMemoryService;

  const MyApp({
    super.key,
    required this.aiChatService,
    required this.aiMemoryService,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nivovax',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),
      home: HomeScreen(
        aiChatService: aiChatService,
        aiMemoryService: aiMemoryService,
      ),
    );
  }
}
```

---

## Adım 5: HomeScreen'e AI Servislerini Ekle

### lib/screens/home_screen.dart (Güncellenmiş)

```dart
import 'package:flutter/material.dart';
import '../services/ai/ai_chat_service.dart';
import '../services/ai/ai_memory_service.dart';

class HomeScreen extends StatefulWidget {
  final AiChatService? aiChatService;
  final AiMemoryService? aiMemoryService;

  const HomeScreen({
    super.key,
    this.aiChatService,
    this.aiMemoryService,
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
      body: Column(
        children: [
          // Mevcut içerikler...
          
          // AI Chat Button (YENİ)
          if (widget.aiChatService != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton.icon(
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
                icon: const Icon(Icons.chat),
                label: const Text('AI Asistan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          
          // Mevcut diğer içerikler...
        ],
      ),
    );
  }
}
```

---

## Adım 6: AI Chat Ekranı Oluştur

### lib/screens/ai/ai_chat_screen.dart

```dart
import 'package:flutter/material.dart';
import '../../models/ai/ai_message.dart';
import '../../services/ai/ai_chat_service.dart';

class AiChatScreen extends StatefulWidget {
  final AiChatService aiChatService;

  const AiChatScreen({super.key, required this.aiChatService});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _controller = TextEditingController();
  List<AiMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _messages = widget.aiChatService.getChatHistory();
  }

  Future<void> _sendMessage() async {
    final message = _controller.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _controller.clear();
      _isLoading = true;
    });

    try {
      final response = await widget.aiChatService.chat(message, null);
      
      setState(() {
        _messages = widget.aiChatService.getChatHistory();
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
            child: _messages.isEmpty
                ? const Center(
                    child: Text(
                      'AI Asistan ile sohbet etmeye başla!',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      return _buildMessageBubble(_messages[index]);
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

  Widget _buildMessageBubble(AiMessage message) {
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
        constraints: const BoxConstraints(maxWidth: 280),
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

---

## Adım 7: Test Et

```bash
# Uygulamayı çalıştır
flutter run

# AI Chat ekranını aç
# Mesaj gönder: "Merhaba"
# Mesaj gönder: "Kitap önerisi istiyorum"
# Cevapları kontrol et
```

---

## Adım 8: Opsiyonel - AI Memory Kullanımı

```dart
// Herhangi bir yerinde kullanıcının tercihlerini kaydet
await aiMemoryService.saveMemory(
  userId: 'user_123',
  type: 'preference',
  content: 'Kullanıcı felsefe kitaplarını sever',
  metadata: {
    'genre': 'philosophy',
    'confidence': 0.9,
  },
);

// Kullanıcının hafızasını getir
final memories = aiMemoryService.getMemories(
  userId: 'user_123',
  type: 'preference',
  limit: 10,
);
```

---

## Özet

Bu implementasyon:
✅ Mevcut UI tasarımını bozmaz
✅ Minimal değişiklik gerektirir
✅ Modüler ve bağımsız yapı
✅ Kolay test edilebilir
✅ Production-ready değil ama MVP için yeterli
✅ Gelecekte backend'e bağlanabilir

**Sonraki Adım:** Backend (FastAPI) entegrasyonu ve Firestore bağlantısı
