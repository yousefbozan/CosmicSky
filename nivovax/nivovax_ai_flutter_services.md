# Nivovax AI Flutter Service/Repository Yapısı

## Clean Architecture Uygulaması

```
lib/
├── models/ai/              # Data Models
├── services/ai/            # Business Logic (Use Cases)
├── repositories/ai/        # Data Access
└── core/ai/                # Core AI Engines
```

---

## 1. Models (lib/models/ai/)

### ai_message.dart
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

### ai_memory.dart
```dart
class AiMemory {
  final String id;
  final String userId;
  final String type; // 'preference', 'conversation', 'behavior'
  final String content;
  final Map<String, dynamic>? metadata;
  final double importanceScore; // 0.0 - 1.0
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

### ai_recommendation.dart
```dart
class AiRecommendation {
  final String id;
  final String userId;
  final String bookId;
  final String bookTitle;
  final String bookAuthor;
  final String? bookCoverUrl;
  final double score; // 0.0 - 1.0
  final String reason;
  final String strategy; // 'content_based', 'collaborative', 'hybrid'
  final DateTime createdAt;

  AiRecommendation({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.bookTitle,
    required this.bookAuthor,
    this.bookCoverUrl,
    required this.score,
    required this.reason,
    required this.strategy,
    required this.createdAt,
  });

  factory AiRecommendation.fromJson(Map<String, dynamic> json) {
    return AiRecommendation(
      id: json['id'],
      userId: json['userId'],
      bookId: json['bookId'],
      bookTitle: json['bookTitle'],
      bookAuthor: json['bookAuthor'],
      bookCoverUrl: json['bookCoverUrl'],
      score: (json['score'] as num).toDouble(),
      reason: json['reason'],
      strategy: json['strategy'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'bookId': bookId,
      'bookTitle': bookTitle,
      'bookAuthor': bookAuthor,
      if (bookCoverUrl != null) 'bookCoverUrl': bookCoverUrl,
      'score': score,
      'reason': reason,
      'strategy': strategy,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
```

### user_behavior.dart
```dart
class UserBehavior {
  final String id;
  final String userId;
  final String actionType; // 'view', 'read', 'save', 'review'
  final String? bookId;
  final Map<String, dynamic>? metadata;
  final DateTime timestamp;

  UserBehavior({
    required this.id,
    required this.userId,
    required this.actionType,
    this.bookId,
    this.metadata,
    required this.timestamp,
  });

  factory UserBehavior.fromJson(Map<String, dynamic> json) {
    return UserBehavior(
      id: json['id'],
      userId: json['userId'],
      actionType: json['actionType'],
      bookId: json['bookId'],
      metadata: json['metadata'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'actionType': actionType,
      if (bookId != null) 'bookId': bookId,
      if (metadata != null) 'metadata': metadata,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
```

---

## 2. Services (lib/services/ai/)

### ai_service.dart (Main Interface)
```dart
import '../models/ai/ai_message.dart';
import '../models/ai/ai_memory.dart';
import '../models/ai/ai_recommendation.dart';
import '../models/ai/user_behavior.dart';

abstract class AiService {
  // Chat
  Future<String> chat(String message, String? conversationId);
  Future<List<AiMessage>> getChatHistory(String conversationId);
  
  // Memory
  Future<void> saveMemory(AiMemory memory);
  Future<List<AiMemory>> getMemories(String userId, {String? type});
  Future<void> updateMemoryImportance(String memoryId, double score);
  
  // Recommendation
  Future<List<AiRecommendation>> getRecommendations(String userId);
  
  // Behavior
  Future<void> trackBehavior(UserBehavior behavior);
  Future<Map<String, dynamic>> analyzeBehavior(String userId);
  
  // Sentiment
  Future<String> analyzeSentiment(String text);
}
```

### ai_chat_service.dart
```dart
import 'ai_service.dart';
import '../../models/ai/ai_message.dart';
import '../../repositories/ai/ai_chat_repository.dart';
import '../../core/ai/chat_engine.dart';

class AiChatService implements AiService {
  final AiChatRepository _chatRepository;
  final ChatEngine _chatEngine;

  AiChatService({
    required AiChatRepository chatRepository,
    required ChatEngine chatEngine,
  })  : _chatRepository = chatRepository,
        _chatEngine = chatEngine;

  @override
  Future<String> chat(String message, String? conversationId) async {
    // 1. Save user message
    final userMessage = AiMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: 'current_user', // From AuthService
      role: 'user',
      content: message,
      timestamp: DateTime.now(),
    );
    
    await _chatRepository.saveMessage(userMessage);
    
    // 2. Get AI response
    final response = await _chatEngine.generateResponse(message, conversationId);
    
    // 3. Save AI response
    final aiMessage = AiMessage(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      userId: 'current_user',
      role: 'assistant',
      content: response,
      timestamp: DateTime.now(),
    );
    
    await _chatRepository.saveMessage(aiMessage);
    
    return response;
  }

  @override
  Future<List<AiMessage>> getChatHistory(String conversationId) async {
    return await _chatRepository.getMessages(conversationId);
  }

  // Other methods...
}
```

### ai_memory_service.dart
```dart
import 'ai_service.dart';
import '../../models/ai/ai_memory.dart';
import '../../repositories/ai/ai_memory_repository.dart';
import '../../core/ai/memory_engine.dart';

class AiMemoryService implements AiService {
  final AiMemoryRepository _memoryRepository;
  final MemoryEngine _memoryEngine;

  AiMemoryService({
    required AiMemoryRepository memoryRepository,
    required MemoryEngine memoryEngine,
  })  : _memoryRepository = memoryRepository,
        _memoryEngine = memoryEngine;

  @override
  Future<void> saveMemory(AiMemory memory) async {
    // Process memory through engine
    final processedMemory = await _memoryEngine.processMemory(memory);
    await _memoryRepository.saveMemory(processedMemory);
  }

  @override
  Future<List<AiMemory>> getMemories(String userId, {String? type}) async {
    return await _memoryRepository.getMemories(userId, type: type);
  }

  @override
  Future<void> updateMemoryImportance(String memoryId, double score) async {
    await _memoryRepository.updateImportance(memoryId, score);
  }

  // Other methods...
}
```

### ai_recommendation_service.dart
```dart
import 'ai_service.dart';
import '../../models/ai/ai_recommendation.dart';
import '../../repositories/ai/ai_recommendation_repository.dart';
import '../../core/ai/recommendation_engine.dart';

class AiRecommendationService implements AiService {
  final AiRecommendationRepository _recommendationRepository;
  final RecommendationEngine _recommendationEngine;

  AiRecommendationService({
    required AiRecommendationRepository recommendationRepository,
    required RecommendationEngine recommendationEngine,
  })  : _recommendationRepository = recommendationRepository,
        _recommendationEngine = recommendationEngine;

  @override
  Future<List<AiRecommendation>> getRecommendations(String userId) async {
    // Get recommendations from engine
    final recommendations = await _recommendationEngine.generate(userId);
    
    // Save to repository
    for (var rec in recommendations) {
      await _recommendationRepository.saveRecommendation(rec);
    }
    
    return recommendations;
  }

  // Other methods...
}
```

---

## 3. Repositories (lib/repositories/ai/)

### ai_repository.dart (Interface)
```dart
import '../../models/ai/ai_message.dart';
import '../../models/ai/ai_memory.dart';
import '../../models/ai/ai_recommendation.dart';

abstract class AiRepository {
  // Chat
  Future<void> saveMessage(AiMessage message);
  Future<List<AiMessage>> getMessages(String conversationId);
  
  // Memory
  Future<void> saveMemory(AiMemory memory);
  Future<List<AiMemory>> getMemories(String userId, {String? type});
  Future<void> updateImportance(String memoryId, double score);
  
  // Recommendation
  Future<void> saveRecommendation(AiRecommendation recommendation);
  Future<List<AiRecommendation>> getRecommendations(String userId);
}
```

### ai_chat_repository.dart (Firestore Implementation)
```dart
import 'ai_repository.dart';
import '../../models/ai/ai_message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AiChatRepository implements AiRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<void> saveMessage(AiMessage message) async {
    await _firestore
        .collection('ai_conversations')
        .doc('user_${message.userId}')
        .collection('messages')
        .doc(message.id)
        .set(message.toJson());
  }

  @override
  Future<List<AiMessage>> getMessages(String conversationId) async {
    final snapshot = await _firestore
        .collection('ai_conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .get();

    return snapshot.docs
        .map((doc) => AiMessage.fromJson(doc.data()))
        .toList();
  }

  // Other methods...
}
```

### ai_memory_repository.dart (Firestore Implementation)
```dart
import 'ai_repository.dart';
import '../../models/ai/ai_memory.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AiMemoryRepository implements AiRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<void> saveMemory(AiMemory memory) async {
    await _firestore
        .collection('ai_memories')
        .doc(memory.id)
        .set(memory.toJson());
  }

  @override
  Future<List<AiMemory>> getMemories(String userId, {String? type}) async {
    Query query = _firestore
        .collection('ai_memories')
        .where('userId', isEqualTo: userId);

    if (type != null) {
      query = query.where('type', isEqualTo: type);
    }

    final snapshot = await query
        .orderBy('importanceScore', descending: true)
        .limit(50)
        .get();

    return snapshot.docs
        .map((doc) => AiMemory.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<void> updateImportance(String memoryId, double score) async {
    await _firestore
        .collection('ai_memories')
        .doc(memoryId)
        .update({
      'importanceScore': score,
      'lastAccessed': DateTime.now().toIso8601String(),
      'accessCount': FieldValue.increment(1),
    });
  }
}
```

---

## 4. Kullanım Örneği

### main.dart içinde AI servislerini başlatma
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // AI servisleri
  final chatRepository = AiChatRepository();
  final memoryRepository = AiMemoryRepository();
  final recommendationRepository = AiRecommendationRepository();

  final chatEngine = ChatEngine();
  final memoryEngine = MemoryEngine();
  final recommendationEngine = RecommendationEngine();

  final aiChatService = AiChatService(
    chatRepository: chatRepository,
    chatEngine: chatEngine,
  );

  final aiMemoryService = AiMemoryService(
    memoryRepository: memoryRepository,
    memoryEngine: memoryEngine,
  );

  final aiRecommendationService = AiRecommendationService(
    recommendationRepository: recommendationRepository,
    recommendationEngine: recommendationEngine,
  );

  runApp(MyApp(
    aiChatService: aiChatService,
    aiMemoryService: aiMemoryService,
    aiRecommendationService: aiRecommendationService,
  ));
}
```

### Ekran içinde kullanma
```dart
class AiChatScreen extends StatefulWidget {
  final AiChatService aiChatService;

  const AiChatScreen({super.key, required this.aiChatService});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _controller = TextEditingController();
  List<AiMessage> _messages = [];

  Future<void> _sendMessage() async {
    final message = _controller.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _controller.clear();
    });

    final response = await widget.aiChatService.chat(message, null);
    
    setState(() {
      _messages.add(AiMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'user',
        role: 'user',
        content: message,
        timestamp: DateTime.now(),
      ));
      _messages.add(AiMessage(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        userId: 'user',
        role: 'assistant',
        content: response,
        timestamp: DateTime.now(),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Chat')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return ListTile(
                  title: Text(message.content),
                  subtitle: Text(message.role),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Mesaj yaz...',
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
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
