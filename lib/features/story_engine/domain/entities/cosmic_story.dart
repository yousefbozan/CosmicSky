class CosmicStory {
  final DateTime date;
  final String title;
  final String text;
  final List<String> targetsFeatured;
  final String locationName;
  final String moonPhaseName;

  CosmicStory({
    required this.date,
    required this.title,
    required this.text,
    required this.targetsFeatured,
    required this.locationName,
    required this.moonPhaseName,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'title': title,
      'text': text,
      'targetsFeatured': targetsFeatured,
      'locationName': locationName,
      'moonPhaseName': moonPhaseName,
    };
  }

  factory CosmicStory.fromJson(Map<String, dynamic> json) {
    return CosmicStory(
      date: DateTime.parse(json['date'] as String),
      title: json['title'] as String,
      text: json['text'] as String,
      targetsFeatured: List<String>.from(json['targetsFeatured'] as List),
      locationName: json['locationName'] as String,
      moonPhaseName: json['moonPhaseName'] as String,
    );
  }
}
