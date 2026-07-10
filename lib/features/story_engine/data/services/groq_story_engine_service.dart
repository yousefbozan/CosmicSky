import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:stardust/features/story_engine/domain/entities/cosmic_story.dart';
import 'package:stardust/features/story_engine/domain/services/story_engine_service.dart';
import 'package:stardust/features/story_engine/data/services/mock_story_engine_service.dart';
import 'package:stardust/core/config/groq_config.dart';

class GroqStoryEngineService implements StoryEngineService {
  final MockStoryEngineService _fallback = MockStoryEngineService();
  static const String _groqApiEndpoint =
      'https://api.groq.com/openai/v1/chat/completions';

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
    final resolvedKey = apiKeyValue?.trim().isNotEmpty == true
        ? apiKeyValue!.trim()
        : GroqConfig.apiKey;
    if (resolvedKey.isEmpty || GroqConfig.usesBackend) {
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
      final phaseName = _getPhaseName(moonPhase);
      // primaryPlanet not needed; use visiblePlanets list directly

      final prompt =
          '''
You are a senior astronomy communicator and writer, drawing inspiration from Carl Sagan.
Generate a daily cosmic story for a user stargazing tonight.

Parameters:
- Date: ${date.toLocal().toString()}
- Observer Location: $locationName (Latitude: $latitude, Longitude: $longitude)
- Moon Phase: $phaseName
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

      final response = await http
          .post(
            Uri.parse(_groqApiEndpoint),
            headers: {
              'Authorization': 'Bearer $resolvedKey',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': GroqConfig.model,
              'messages': [
                {'role': 'user', 'content': prompt},
              ],
              'temperature': 0.8,
              'max_tokens': 1024,
              'response_format': {'type': 'json_object'},
            }),
          )
          .timeout(GroqConfig.timeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded =
            jsonDecode(response.body) as Map<String, dynamic>;

        final choices = decoded['choices'] as List?;
        if (choices != null && choices.isNotEmpty) {
          final firstChoice = choices.first as Map<String, dynamic>;
          final message = firstChoice['message'] as Map<String, dynamic>?;
          if (message != null) {
            final content = message['content'] as String?;
            if (content != null) {
              final storyJson = jsonDecode(content) as Map<String, dynamic>;

              return CosmicStory(
                date: date,
                title: storyJson['title'] as String? ?? 'Stardust Whispers',
                text:
                    storyJson['storyText'] as String? ?? 'Clear skies tonight.',
                targetsFeatured: List<String>.from(
                  storyJson['featuredTargets'] as List? ?? visiblePlanets,
                ),
                locationName: locationName,
                moonPhaseName: phaseName,
              );
            }
          }
        }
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
