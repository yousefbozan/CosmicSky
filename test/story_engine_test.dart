import 'package:flutter_test/flutter_test.dart';
import 'package:stardust/features/story_engine/data/services/mock_story_engine_service.dart';

void main() {
  test(
    'procedural story includes location, phase, and visible target context',
    () async {
      final service = MockStoryEngineService();

      final story = await service.generateDailyStory(
        latitude: 41.0082,
        longitude: 28.9784,
        locationName: 'Istanbul, Turkiye',
        date: DateTime.utc(2026, 6, 9),
        moonPhase: 0.25,
        visiblePlanets: ['Venus', 'Jupiter'],
      );

      expect(story.title, contains('Istanbul'));
      expect(story.locationName, 'Istanbul, Turkiye');
      expect(story.moonPhaseName, 'First Quarter');
      expect(story.targetsFeatured, contains('Venus'));
      expect(story.text.split('\n\n'), hasLength(4));
    },
  );
}
