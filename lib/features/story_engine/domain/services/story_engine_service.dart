import 'package:stardust/features/story_engine/domain/entities/cosmic_story.dart';

abstract class StoryEngineService {
  /// Generate a narrative based on current observation details
  Future<CosmicStory> generateDailyStory({
    required double latitude,
    required double longitude,
    required String locationName,
    required DateTime date,
    required double moonPhase,
    required List<String> visiblePlanets,
    String? apiKeyValue, // Optional Gemini API key
  });
}
