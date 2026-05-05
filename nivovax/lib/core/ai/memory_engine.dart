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
