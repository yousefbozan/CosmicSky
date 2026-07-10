import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/core/providers/repository_providers.dart';
import 'package:stardust/features/story_engine/domain/entities/cosmic_story.dart';
import 'package:stardust/core/utils/astronomy_utils.dart';
import 'package:stardust/core/config/groq_config.dart';

class StoryState {
  final bool isLoading;
  final String? errorMessage;
  final CosmicStory? story;

  StoryState({this.isLoading = false, this.errorMessage, this.story});

  StoryState copyWith({
    bool? isLoading,
    String? errorMessage,
    CosmicStory? story,
  }) {
    return StoryState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      story: story ?? this.story,
    );
  }
}

class StoryNotifier extends Notifier<StoryState> {
  @override
  StoryState build() {
    Future.microtask(loadDailyStory);
    return StoryState();
  }

  Future<void> loadDailyStory({bool forceRefresh = false}) async {
    // Avoid double fetches if cache is valid
    if (state.story != null && !forceRefresh) return;

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final lat = double.parse(ref.read(userLatitudeProvider));
      final lng = double.parse(ref.read(userLongitudeProvider));
      final locationName = ref.read(userLocationNameProvider);
      final aiModel = ref.read(aiModelProvider);

      // Get the appropriate API key based on the selected model
      final apiKey = aiModel == 'groq'
          ? GroqConfig.apiKey
          : ref.read(geminiApiKeyProvider);

      final now = DateTime.now();
      final moonPhase = AstronomyUtils.calculateMoonPhase(now);

      final service = ref.read(storyEngineServiceProvider);

      final generatedStory = await service.generateDailyStory(
        latitude: lat,
        longitude: lng,
        locationName: locationName,
        date: now,
        moonPhase: moonPhase,
        visiblePlanets: ['Venus', 'Mars', 'Jupiter'], // Active visible entities
        apiKeyValue: apiKey,
      );

      state = state.copyWith(isLoading: false, story: generatedStory);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final storyNotifierProvider = NotifierProvider<StoryNotifier, StoryState>(
  StoryNotifier.new,
);
