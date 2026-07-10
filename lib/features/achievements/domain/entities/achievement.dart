class Achievement {
  final String id;
  final String title;
  final String description;
  final int xpValue;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final double progress; // 0.0 to 1.0
  final String iconName;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.xpValue,
    this.isUnlocked = false,
    this.unlockedAt,
    required this.progress,
    required this.iconName,
  });

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    int? xpValue,
    bool? isUnlocked,
    DateTime? unlockedAt,
    double? progress,
    String? iconName,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      xpValue: xpValue ?? this.xpValue,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      progress: progress ?? this.progress,
      iconName: iconName ?? this.iconName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'xpValue': xpValue,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
      'progress': progress,
      'iconName': iconName,
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      xpValue: json['xpValue'] as int,
      isUnlocked: json['isUnlocked'] as bool,
      unlockedAt: json['unlockedAt'] != null
          ? DateTime.parse(json['unlockedAt'] as String)
          : null,
      progress: (json['progress'] as num).toDouble(),
      iconName: json['iconName'] as String,
    );
  }
}
