class JournalEntry {
  final String id;
  final String userId;
  final String title;
  final String notes;
  final List<String>
  targetsObserved; // e.g. ["Mars", "Andromeda Galaxy", "Orion Nebula"]
  final double latitude;
  final double longitude;
  final String? imagePath; // Local file or Firestore remote URL
  final DateTime date;
  final double visibilityScore; // 0% to 100%
  final String telescopeUsed; // e.g. "Naked Eye", "Celestron 8\" Reflector"

  JournalEntry({
    required this.id,
    required this.userId,
    required this.title,
    required this.notes,
    required this.targetsObserved,
    required this.latitude,
    required this.longitude,
    this.imagePath,
    required this.date,
    required this.visibilityScore,
    required this.telescopeUsed,
  });

  JournalEntry copyWith({
    String? id,
    String? userId,
    String? title,
    String? notes,
    List<String>? targetsObserved,
    double? latitude,
    double? longitude,
    String? imagePath,
    DateTime? date,
    double? visibilityScore,
    String? telescopeUsed,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      targetsObserved: targetsObserved ?? this.targetsObserved,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      imagePath: imagePath ?? this.imagePath,
      date: date ?? this.date,
      visibilityScore: visibilityScore ?? this.visibilityScore,
      telescopeUsed: telescopeUsed ?? this.telescopeUsed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'notes': notes,
      'targetsObserved': targetsObserved,
      'latitude': latitude,
      'longitude': longitude,
      'imagePath': imagePath,
      'date': date.toIso8601String(),
      'visibilityScore': visibilityScore,
      'telescopeUsed': telescopeUsed,
    };
  }

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String,
      userId: json['userId'] as String,
      title: json['title'] as String,
      notes: json['notes'] as String,
      targetsObserved: List<String>.from(json['targetsObserved'] as List),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      imagePath: json['imagePath'] as String?,
      date: DateTime.parse(json['date'] as String),
      visibilityScore: (json['visibilityScore'] as num).toDouble(),
      telescopeUsed: json['telescopeUsed'] as String,
    );
  }
}
