class ObservationLog {
  final DateTime dateTime;
  final List<String> observedObjects;
  final double skyScore;
  final String locationName;
  final String mood;
  final String note;
  final String? imagePath;
  final String aiSummary;

  const ObservationLog({
    required this.dateTime,
    required this.observedObjects,
    required this.skyScore,
    required this.locationName,
    required this.mood,
    required this.note,
    this.imagePath,
    required this.aiSummary,
  });
}
