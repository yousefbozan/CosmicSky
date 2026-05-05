# Nivovax AI Engine Tasarımı

## AI Engine Mimarisi

```
AI Engine
├── Chat Engine          # Sohbet mantığı
├── Memory Engine        # Hafıza yönetimi
├── Recommendation Engine # Öneri sistemi
└── Sentiment Engine     # Duygu analizi
```

---

## 1. Chat Engine (Rule-Based + ML)

### chat_engine.dart (Flutter)

```dart
import 'dart:math';

class ChatEngine {
  final Random _random = Random();

  // Intent detection keywords
  final Map<String, List<String>> _intents = {
    'greeting': ['merhaba', 'selam', 'hey', 'hi', 'hello', 'günaydın'],
    'book_recommendation': ['kitap', 'öneri', 'tavsiye', 'recommendation', 'okunacak', 'kitap öner'],
    'thanks': ['teşekkür', 'sağol', 'thanks', 'thank', 'teşekkürler'],
    'genre_preference': ['felsefe', 'psikoloji', 'roman', 'bilim kurgu', 'tarih', 'şiir'],
    'author_preference': ['yazar', 'author', 'yazan', 'eser'],
    'reading_status': ['okudum', 'okuyorum', 'okumak istiyorum', 'bitirdim'],
    'goodbye': ['görüşürüz', 'bye', 'hoşça kal', 'kendine iyi bak'],
  };

  // Response templates
  final Map<String, List<String>> _responses = {
    'greeting': [
      "Merhaba! Bugün sana nasıl yardımcı olabilirim? 📚",
      "Selam! Kitap dünyasına hoş geldin! Ne tür bir öneri istersin?",
      "Hey! Nivovax AI seninle. Hangi tür kitapları seversin?",
    ],
    'book_recommendation': [
      "Hangi tür kitapları seversin? Felsefe, psikoloji, roman mı?",
      "Son zamanlarda okuduğun en iyi kitap hangisiydi? Buna göre öneri yapabilirim.",
      "Favori yazarların kimler? Onların benzer eserlerini önerebilirim.",
    ],
    'thanks': [
      "Rica ederim! Başka bir şey sorabilirsin. 😊",
      "Ne demek, her zaman buradayım!",
      "Görüşmek üzere, iyi okumalar!",
    ],
    'genre_preference': [
      "Ah, {genre} harika bir seçim! Bu türden bazı önerilerim var.",
      "{genre} kitaplarını da seviyorsun demek. Sana özel bir liste hazırlayabilirim.",
      "{genre} kategorisinde favori kitaplarım var. İstersen paylaşabilirim.",
    ],
    'author_preference': [
      "{author} mu? Harika bir yazar! Onun eserlerini seviyorsan şunları da sevebilirsin.",
      "{author} tarzı gerçekten özel. Benzer yazarları önerebilirim.",
    ],
    'reading_status': [
      "Harika! Devam et, bitince öneri yapabilirim.",
      "O kitap gerçekten iyi. Bitince ne hissettiğini merak ediyorum.",
      "Okuma listene ekledim. Bitince yeni öneriler yapabilirim.",
    ],
    'goodbye': [
      "Görüşürüz! İyi okumalar! 📖",
      "Kendine iyi bak, tekrar gel!",
      "Bye! Kitaplarla kal!",
    ],
    'default': [
      "Bunu anlayamadım. Kitaplarla ilgili sorular sorabilirsin.",
      "Ne tür bir yardıma ihtiyacın var? Kitap önerisi mi, reading tips mi?",
      "Kitap dünyasında sana nasıl yardımcı olabilirim?",
    ],
  };

  // Detect user intent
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

  // Extract entities (genre, author, etc.)
  Map<String, String> _extractEntities(String message) {
    final entities = <String, String>{};
    final lowerMessage = message.toLowerCase();

    // Extract genre
    final genres = ['felsefe', 'psikoloji', 'roman', 'bilim kurgu', 'tarih', 'şiir'];
    for (var genre in genres) {
      if (lowerMessage.contains(genre)) {
        entities['genre'] = genre;
        break;
      }
    }

    return entities;
  }

  // Generate response
  Future<String> generateResponse({
    required String message,
    String? conversationId,
    Map<String, dynamic>? context,
  }) async {
    // Detect intent
    final intent = _detectIntent(message);
    
    // Extract entities
    final entities = _extractEntities(message);
    
    // Get response template
    var response = _getResponse(intent);
    
    // Replace placeholders with entities
    response = response.replaceAll('{genre}', entities['genre'] ?? 'bu tür');
    response = response.replaceAll('{author}', entities['author'] ?? 'bu yazar');

    return response;
  }

  // Get random response for intent
  String _getResponse(String intent) {
    final responses = _responses[intent] ?? _responses['default']!;
    return responses[_random.nextInt(responses.length)];
  }

  // Learn from user interaction (simple feedback loop)
  void learnFromInteraction({
    required String userMessage,
    required String aiResponse,
    required String? userFeedback, // 'like', 'dislike', null
  }) {
    // Store interaction for future improvement
    // In production, send to backend for ML training
    print("Learning from: $userMessage -> $aiResponse ($userFeedback)");
  }
}
```

---

## 2. Memory Engine (Short-term + Long-term)

### memory_engine.dart (Flutter)

```dart
class MemoryEngine {
  // Memory types
  static const String TYPE_PREFERENCE = 'preference';
  static const String TYPE_CONVERSATION = 'conversation';
  static const String TYPE_BEHAVIOR = 'behavior';

  // Short-term memory (session-based)
  final List<Map<String, dynamic>> _shortTermMemory = [];
  static const int _maxShortTermMemory = 50;

  // Long-term memory (persistent)
  final List<Map<String, dynamic>> _longTermMemory = [];
  static const int _maxLongTermMemory = 200;

  // Process and store memory
  Future<Map<String, dynamic>> processMemory({
    required String userId,
    required String type,
    required String content,
    Map<String, dynamic>? metadata,
  }) async {
    // Calculate importance score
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

    // Store in appropriate memory
    if (importanceScore > 0.7) {
      _addToLongTermMemory(memory);
    } else {
      _addToShortTermMemory(memory);
    }

    return memory;
  }

  // Calculate importance score (0.0 - 1.0)
  double _calculateImportanceScore(
    String type,
    String content,
    Map<String, dynamic>? metadata,
  ) {
    double score = 0.5; // Base score

    // Type-based scoring
    if (type == TYPE_PREFERENCE) {
      score += 0.3; // Preferences are important
    } else if (type == TYPE_BEHAVIOR) {
      score += 0.2; // Behaviors are moderately important
    }

    // Content-based scoring
    if (content.length > 20) {
      score += 0.1; // Longer content is more important
    }

    // Metadata-based scoring
    if (metadata != null) {
      if (metadata.containsKey('rating') && metadata['rating'] > 4) {
        score += 0.2; // High ratings are important
      }
      if (metadata.containsKey('is_favorite') && metadata['is_favorite'] == true) {
        score += 0.3; // Favorites are very important
      }
    }

    return score.clamp(0.0, 1.0);
  }

  // Add to short-term memory
  void _addToShortTermMemory(Map<String, dynamic> memory) {
    _shortTermMemory.add(memory);

    // Limit size
    if (_shortTermMemory.length > _maxShortTermMemory) {
      _shortTermMemory.removeAt(0);
    }
  }

  // Add to long-term memory
  void _addToLongTermMemory(Map<String, dynamic> memory) {
    // Check if similar memory exists
    final similarIndex = _findSimilarMemory(memory);
    if (similarIndex != -1) {
      // Update existing memory
      _longTermMemory[similarIndex]['importanceScore'] = 
          (_longTermMemory[similarIndex]['importanceScore'] + memory['importanceScore']) / 2;
      _longTermMemory[similarIndex]['accessCount']++;
      _longTermMemory[similarIndex]['lastAccessed'] = DateTime.now().toIso8601String();
    } else {
      _longTermMemory.add(memory);
    }

    // Sort by importance and limit size
    _longTermMemory.sort((a, b) => 
        (b['importanceScore'] as double).compareTo(a['importanceScore'] as double));
    
    if (_longTermMemory.length > _maxLongTermMemory) {
      _longTermMemory.removeLast();
    }
  }

  // Find similar memory
  int _findSimilarMemory(Map<String, dynamic> memory) {
    for (int i = 0; i < _longTermMemory.length; i++) {
      final existing = _longTermMemory[i];
      if (existing['type'] == memory['type'] && 
          existing['content'] == memory['content']) {
        return i;
      }
    }
    return -1;
  }

  // Retrieve relevant memories
  List<Map<String, dynamic>> retrieveMemories({
    required String userId,
    String? type,
    int limit = 10,
  }) {
    List<Map<String, dynamic>> memories = [];

    // Get from long-term memory
    memories.addAll(_longTermMemory.where((m) => 
        m['userId'] == userId && (type == null || m['type'] == type)));

    // Get from short-term memory
    memories.addAll(_shortTermMemory.where((m) => 
        m['userId'] == userId && (type == null || m['type'] == type)));

    // Sort by importance and limit
    memories.sort((a, b) => 
        (b['importanceScore'] as double).compareTo(a['importanceScore'] as double));

    return memories.take(limit).toList();
  }

  // Consolidate memories (merge similar ones)
  void consolidateMemories() {
    // Move important short-term memories to long-term
    for (var memory in List.from(_shortTermMemory)) {
      if (memory['importanceScore'] > 0.6) {
        _addToLongTermMemory(memory);
        _shortTermMemory.remove(memory);
      }
    }

    // Clear old short-term memories
    if (_shortTermMemory.length > _maxShortTermMemory) {
      _shortTermMemory.removeRange(0, _shortTermMemory.length - _maxShortTermMemory);
    }
  }

  // Get user preferences summary
  Map<String, dynamic> getUserPreferences(String userId) {
    final preferences = retrieveMemories(
      userId: userId,
      type: TYPE_PREFERENCE,
      limit: 20,
    );

    // Extract favorite genres
    final genreCount = <String, int>{};
    for (var pref in preferences) {
      final genre = pref['metadata']?['genre'];
      if (genre != null) {
        genreCount[genre] = (genreCount[genre] ?? 0) + 1;
      }
    }

    // Extract favorite authors
    final authorCount = <String, int>{};
    for (var pref in preferences) {
      final author = pref['metadata']?['author'];
      if (author != null) {
        authorCount[author] = (authorCount[author] ?? 0) + 1;
      }
    }

    return {
      'favoriteGenres': genreCount.keys.toList(),
      'favoriteAuthors': authorCount.keys.toList(),
      'totalPreferences': preferences.length,
    };
  }
}
```

---

## 3. Recommendation Engine (Content-based + Collaborative)

### recommendation_engine.dart (Flutter)

```dart
class RecommendationEngine {
  // Recommendation strategies
  static const String STRATEGY_CONTENT_BASED = 'content_based';
  static const String STRATEGY_COLLABORATIVE = 'collaborative';
  static const String STRATEGY_HYBRID = 'hybrid';

  // Generate recommendations
  Future<List<Map<String, dynamic>>> generateRecommendations({
    required String userId,
    String strategy = STRATEGY_HYBRID,
    int limit = 10,
    required Map<String, dynamic> userPreferences,
    required List<Map<String, dynamic>> userBooks,
    required List<Map<String, dynamic>> allBooks,
  }) async {
    switch (strategy) {
      case STRATEGY_CONTENT_BASED:
        return await _contentBasedRecommendations(
          userPreferences,
          userBooks,
          allBooks,
          limit,
        );
      case STRATEGY_COLLABORATIVE:
        return await _collaborativeRecommendations(
          userId,
          userBooks,
          allBooks,
          limit,
        );
      case STRATEGY_HYBRID:
      default:
        return await _hybridRecommendations(
          userId,
          userPreferences,
          userBooks,
          allBooks,
          limit,
        );
    }
  }

  // Content-based recommendations
  Future<List<Map<String, dynamic>>> _contentBasedRecommendations(
    Map<String, dynamic> userPreferences,
    List<Map<String, dynamic>> userBooks,
    List<Map<String, dynamic>> allBooks,
    int limit,
  ) async {
    final recommendations = <Map<String, dynamic>>[];
    final userBookIds = userBooks.map((b) => b['id']).toSet();

    // Get user's favorite genres
    final favoriteGenres = userPreferences['favoriteGenres'] as List<String>? ?? [];

    // Score books based on genre match
    final scoredBooks = <Map<String, dynamic>>[];
    for (var book in allBooks) {
      if (userBookIds.contains(book['id'])) continue; // Skip already read

      double score = 0.0;
      final bookGenres = (book['genre'] as List<dynamic>?)?.cast<String>() ?? [];

      // Genre matching
      for (var genre in favoriteGenres) {
        if (bookGenres.contains(genre)) {
          score += 0.5;
        }
      }

      // Author matching
      final favoriteAuthors = userPreferences['favoriteAuthors'] as List<String>? ?? [];
      if (favoriteAuthors.contains(book['author'])) {
        score += 0.3;
      }

      // Rating boost
      if (book['rating'] != null && book['rating'] > 4.0) {
        score += 0.2;
      }

      scoredBooks.add({
        ...book,
        'score': score,
        'reason': _generateReason(score, book, userPreferences),
      });
    }

    // Sort by score and return top
    scoredBooks.sort((a, b) => (b['score'] as double).compareTo(a['score'] as double));
    return scoredBooks.take(limit).toList();
  }

  // Collaborative recommendations
  Future<List<Map<String, dynamic>>> _collaborativeRecommendations(
    String userId,
    List<Map<String, dynamic>> userBooks,
    List<Map<String, dynamic>> allBooks,
    int limit,
  ) async {
    // Simplified: recommend popular books
    final userBookIds = userBooks.map((b) => b['id']).toSet();

    final scoredBooks = <Map<String, dynamic>>[];
    for (var book in allBooks) {
      if (userBookIds.contains(book['id'])) continue;

      // Score based on popularity (rating + rating count)
      final rating = book['rating'] as double? ?? 0.0;
      final ratingCount = book['ratingCount'] as int? ?? 0;
      final score = (rating * 0.7) + (ratingCount > 100 ? 0.3 : 0.0);

      scoredBooks.add({
        ...book,
        'score': score,
        'reason': 'Popüler kitaplar arasında',
      });
    }

    scoredBooks.sort((a, b) => (b['score'] as double).compareTo(a['score'] as double));
    return scoredBooks.take(limit).toList();
  }

  // Hybrid recommendations
  Future<List<Map<String, dynamic>>> _hybridRecommendations(
    String userId,
    Map<String, dynamic> userPreferences,
    List<Map<String, dynamic>> userBooks,
    List<Map<String, dynamic>> allBooks,
    int limit,
  ) async {
    // Get both strategies
    final contentRecs = await _contentBasedRecommendations(
      userPreferences,
      userBooks,
      allBooks,
      limit ~/ 2,
    );

    final collabRecs = await _collaborativeRecommendations(
      userId,
      userBooks,
      allBooks,
      limit ~/ 2,
    );

    // Merge and deduplicate
    final merged = <String, Map<String, dynamic>>{};
    for (var rec in [...contentRecs, ...collabRecs]) {
      final id = rec['id'] as String;
      if (merged.containsKey(id)) {
        // Average scores
        merged[id]!['score'] = (merged[id]!['score'] + rec['score']) / 2;
      } else {
        merged[id] = rec;
      }
    }

    final recommendations = merged.values.toList();
    recommendations.sort((a, b) => (b['score'] as double).compareTo(a['score'] as double));
    return recommendations.take(limit).toList();
  }

  // Generate recommendation reason
  String _generateReason(
    double score,
    Map<String, dynamic> book,
    Map<String, dynamic> userPreferences,
  ) {
    if (score > 0.8) {
      return '${book['genre']} türünü sevdiğin için önerildi';
    } else if (score > 0.5) {
      return '${book['author']} tarzını sevebilirsin';
    } else {
      return 'İlginç bulabileceğin bir kitap';
    }
  }
}
```

---

## 4. Sentiment Engine (Simple Rule-based)

### sentiment_engine.dart (Flutter)

```dart
class SentimentEngine {
  // Positive and negative word lists
  final List<String> _positiveWords = [
    'harika', 'mükemmel', 'güzel', 'süper', 'fantastik',
    'beğendim', 'sevdim', 'muhteşem', 'olağanüstü',
    'güzel', 'iyi', 'great', 'awesome', 'excellent',
    'love', 'like', 'enjoy', 'wonderful'
  ];

  final List<String> _negativeWords = [
    'kötü', 'berbat', 'felaket', 'saçma', 'gereksiz',
    'beğenmedim', 'sevmedim', 'kötü', 'zor',
    'bad', 'terrible', 'awful', 'hate', 'dislike'
  ];

  // Analyze sentiment
  Future<Map<String, dynamic>> analyzeSentiment(String text) async {
    final lowerText = text.toLowerCase();
    
    // Count positive and negative words
    int positiveCount = 0;
    int negativeCount = 0;

    for (var word in _positiveWords) {
      if (lowerText.contains(word)) {
        positiveCount++;
      }
    }

    for (var word in _negativeWords) {
      if (lowerText.contains(word)) {
        negativeCount++;
      }
    }

    // Calculate sentiment score (-1.0 to 1.0)
    double sentimentScore = 0.0;
    if (positiveCount > 0 || negativeCount > 0) {
      sentimentScore = (positiveCount - negativeCount) / 
          (positiveCount + negativeCount);
    }

    // Determine sentiment
    String sentiment;
    if (sentimentScore > 0.3) {
      sentiment = 'positive';
    } else if (sentimentScore < -0.3) {
      sentiment = 'negative';
    } else {
      sentiment = 'neutral';
    }

    return {
      'sentiment': sentiment,
      'score': sentimentScore,
      'confidence': (positiveCount + negativeCount) / (text.split(' ').length),
      'positiveCount': positiveCount,
      'negativeCount': negativeCount,
    };
  }

  // Analyze user mood from multiple texts
  Future<Map<String, dynamic>> analyzeUserMood(List<String> texts) async {
    double totalScore = 0.0;
    int positiveCount = 0;
    int negativeCount = 0;

    for (var text in texts) {
      final result = await analyzeSentiment(text);
      totalScore += result['score'] as double;
      if (result['sentiment'] == 'positive') positiveCount++;
      if (result['sentiment'] == 'negative') negativeCount++;
    }

    final avgScore = texts.isEmpty ? 0.0 : totalScore / texts.length;

    String mood;
    if (avgScore > 0.4) {
      mood = 'happy';
    } else if (avgScore > 0.1) {
      mood = 'content';
    } else if (avgScore > -0.1) {
      mood = 'neutral';
    } else if (avgScore > -0.4) {
      mood = 'sad';
    } else {
      mood = 'frustrated';
    }

    return {
      'mood': mood,
      'averageScore': avgScore,
      'positiveRatio': texts.isEmpty ? 0.0 : positiveCount / texts.length,
      'negativeRatio': texts.isEmpty ? 0.0 : negativeCount / texts.length,
    };
  }
}
```

---

## 5. AI Engine Kullanımı

### Flutter içinde kullanım

```dart
import '../core/ai/chat_engine.dart';
import '../core/ai/memory_engine.dart';
import '../core/ai/recommendation_engine.dart';
import '../core/ai/sentiment_engine.dart';

class AIController {
  final ChatEngine _chatEngine = ChatEngine();
  final MemoryEngine _memoryEngine = MemoryEngine();
  final RecommendationEngine _recommendationEngine = RecommendationEngine();
  final SentimentEngine _sentimentEngine = SentimentEngine();

  // Chat with AI
  Future<String> chat(String message) async {
    return await _chatEngine.generateResponse(
      message: message,
      conversationId: 'user_123',
    );
  }

  // Save memory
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

  // Get recommendations
  Future<List<Map<String, dynamic>>> getRecommendations({
    required String userId,
    required Map<String, dynamic> userPreferences,
    required List<Map<String, dynamic>> userBooks,
    required List<Map<String, dynamic>> allBooks,
  }) async {
    return await _recommendationEngine.generateRecommendations(
      userId: userId,
      userPreferences: userPreferences,
      userBooks: userBooks,
      allBooks: allBooks,
    );
  }

  // Analyze sentiment
  Future<Map<String, dynamic>> analyzeSentiment(String text) async {
    return await _sentimentEngine.analyzeSentiment(text);
  }
}
```
