import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:stardust/features/story_engine/domain/entities/cosmic_story.dart';
import 'package:stardust/features/story_engine/domain/services/story_engine_service.dart';
import 'package:stardust/features/story_engine/data/services/mock_story_engine_service.dart';

class GeminiStoryEngineService implements StoryEngineService {
  final MockStoryEngineService _fallback = MockStoryEngineService();

  @override
  Future<CosmicStory> generateDailyStory({
    required double latitude,
    required double longitude,
    required String locationName,
    required DateTime date,
    required double moonPhase,
    required List<String> visiblePlanets,
    String? apiKeyValue,
  }) async {
    // Fall back to template generation if no API key is supplied
    if (apiKeyValue == null || apiKeyValue.trim().isEmpty) {
      return _fallback.generateDailyStory(
        latitude: latitude,
        longitude: longitude,
        locationName: locationName,
        date: date,
        moonPhase: moonPhase,
        visiblePlanets: visiblePlanets,
      );
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKeyValue,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
        ),
      );

      final prompt =
          '''
        You are a senior astronomy communicator and writer, drawing inspiration from Carl Sagan.
        Generate a daily cosmic story for a user stargazing tonight.
        
        Parameters:
        - Date: ${date.toLocal().toString()}
        - Observer Location: $locationName (Latitude: $latitude, Longitude: $longitude)
        - Moon Phase Cycle: $moonPhase (where 0.0 is New Moon, 0.5 is Full Moon)
        - Primary Visible Planets: ${visiblePlanets.join(', ')}
        
        Requirements:
        1. The story must be scientifically accurate, educational, and emotionally resonant.
        2. Keep the writing style poetic and inspiring.
        3. STRICT REQUIREMENT: Absolutely NO astrology, zodiac signs, horoscopes, or celestial mysticism. Keep it 100% scientific.
        4. Address the light travel time of objects (e.g. planetary light takes minutes, stellar light takes years).
        5. Return a JSON object with the following schema exactly:
        {
          "title": "A short, evocative title for the story",
          "storyText": "The narrative (exactly 4 paragraphs, separated by newlines)",
          "featuredTargets": ["Object1", "Object2"]
        }
      ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      if (response.text != null) {
        final Map<String, dynamic> decoded =
            jsonDecode(response.text!) as Map<String, dynamic>;

        return CosmicStory(
          date: date,
          title: decoded['title'] as String? ?? 'Stardust Whispers',
          text: decoded['storyText'] as String? ?? 'Clear skies tonight.',
          targetsFeatured: List<String>.from(
            decoded['featuredTargets'] as List? ?? visiblePlanets,
          ),
          locationName: locationName,
          moonPhaseName: _getPhaseName(moonPhase),
        );
      }
    } catch (_) {
      // Fallback on network failure or invalid API keys
    }

    return _fallback.generateDailyStory(
      latitude: latitude,
      longitude: longitude,
      locationName: locationName,
      date: date,
      moonPhase: moonPhase,
      visiblePlanets: visiblePlanets,
    );
  }

  String _getPhaseName(double phase) {
    if (phase < 0.03 || phase > 0.97) return 'New Moon';
    if (phase >= 0.03 && phase < 0.22) return 'Waxing Crescent';
    if (phase >= 0.22 && phase < 0.28) return 'First Quarter';
    if (phase >= 0.28 && phase < 0.47) return 'Waxing Gibbous';
    if (phase >= 0.47 && phase < 0.53) return 'Full Moon';
    if (phase >= 0.53 && phase < 0.72) return 'Waning Gibbous';
    if (phase >= 0.72 && phase < 0.78) return 'Third Quarter';
    return 'Waning Crescent';
  }
}
