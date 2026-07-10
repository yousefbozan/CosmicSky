class ObservationWindow {
  final String bestStartTime;
  final String bestEndTime;
  final int skyScore;
  final String shortReason;
  final String recommendedTarget;
  final String observationTip;

  const ObservationWindow({
    required this.bestStartTime,
    required this.bestEndTime,
    required this.skyScore,
    required this.shortReason,
    required this.recommendedTarget,
    required this.observationTip,
  });
}
