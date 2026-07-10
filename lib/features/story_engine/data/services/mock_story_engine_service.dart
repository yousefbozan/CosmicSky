import 'package:flutter/material.dart';
import 'package:stardust/features/story_engine/domain/entities/cosmic_story.dart';
import 'package:stardust/features/story_engine/domain/services/story_engine_service.dart';
import 'package:stardust/core/localization/data_translations.dart';

class MockStoryEngineService implements StoryEngineService {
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
    await Future.delayed(const Duration(seconds: 1)); // Simulate AI calculation

    final String phaseName = _getPhaseName(moonPhase);
    final String primaryPlanet = visiblePlanets.isNotEmpty
        ? visiblePlanets.first
        : 'Venus';

    // Get the current device locale or default to English
    final String locale = WidgetsBinding.instance.window.locale.languageCode;
    final String langCode = locale == 'tr' ? 'tr' : 'en';

    final placeholders = {
      'location': locationName,
      'latitude': latitude.toStringAsFixed(2),
      'longitude': longitude.toStringAsFixed(2),
      'moonPhase': phaseName,
      'primaryPlanet': primaryPlanet,
    };

    final title = DataTranslations.translate(
      'story_title_whispering',
      langCode,
      placeholders: {'location': locationName},
    );

    final paragraph1 = DataTranslations.translate(
      'story_p1',
      langCode,
      placeholders: placeholders,
    );

    final paragraph2 = DataTranslations.translate(
      'story_p2',
      langCode,
      placeholders: placeholders,
    );

    final paragraph3 = DataTranslations.translate(
      'story_p3',
      langCode,
      placeholders: placeholders,
    );

    final paragraph4 = DataTranslations.translate(
      'story_p4',
      langCode,
      placeholders: {'location': locationName},
    );

    return CosmicStory(
      date: date,
      title: title,
      text: '$paragraph1\n\n$paragraph2\n\n$paragraph3\n\n$paragraph4',
      targetsFeatured: [primaryPlanet, 'Moon', 'Constellations'],
      locationName: locationName,
      moonPhaseName: phaseName,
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
