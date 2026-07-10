class SkyTour {
  final String id;
  final String title;
  final String subtitle;
  final List<SkyTourStep> steps;

  const SkyTour({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.steps,
  });
}

class SkyTourStep {
  final String title;
  final String targetName;
  final String direction;
  final String estimatedTime;
  final String beginnerExplanation;
  final String actionLabel;
  final String actionRoute;

  const SkyTourStep({
    required this.title,
    required this.targetName,
    required this.direction,
    required this.estimatedTime,
    required this.beginnerExplanation,
    required this.actionLabel,
    required this.actionRoute,
  });
}
