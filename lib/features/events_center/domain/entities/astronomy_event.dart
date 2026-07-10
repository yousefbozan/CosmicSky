enum EventType {
  meteorShower,
  solarEclipse,
  lunarEclipse,
  planetaryAlignment,
  issFlyover,
  conjunction,
}

class AstronomyEvent {
  final String id;
  final String name;
  final String description;
  final String detailedDescription;
  final DateTime startTime;
  final DateTime endTime;
  final EventType type;
  final double visibilityScore; // 0-100
  final String peakTime;
  final bool isNotificationSet;
  final String difficulty; // Beginner / Intermediate / Advanced

  const AstronomyEvent({
    required this.id,
    required this.name,
    required this.description,
    required this.detailedDescription,
    required this.startTime,
    required this.endTime,
    required this.type,
    required this.visibilityScore,
    required this.peakTime,
    required this.isNotificationSet,
    required this.difficulty,
  });

  AstronomyEvent copyWith({bool? isNotificationSet}) {
    return AstronomyEvent(
      id: id,
      name: name,
      description: description,
      detailedDescription: detailedDescription,
      startTime: startTime,
      endTime: endTime,
      type: type,
      visibilityScore: visibilityScore,
      peakTime: peakTime,
      isNotificationSet: isNotificationSet ?? this.isNotificationSet,
      difficulty: difficulty,
    );
  }
}
