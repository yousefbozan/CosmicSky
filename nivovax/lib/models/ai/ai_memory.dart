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
