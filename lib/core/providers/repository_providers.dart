import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stardust/core/providers/config_providers.dart';

// Interfaces
import 'package:stardust/features/authentication/domain/repositories/auth_repository.dart';
import 'package:stardust/features/cosmic_journal/domain/repositories/journal_repository.dart';
import 'package:stardust/features/space_news/domain/repositories/space_news_repository.dart';
import 'package:stardust/features/story_engine/domain/services/story_engine_service.dart';
import 'package:stardust/features/achievements/domain/repositories/achievements_repository.dart';
import 'package:stardust/features/achievements/domain/entities/achievement.dart';
import 'package:stardust/features/authentication/domain/entities/user_profile.dart';
import 'package:stardust/features/cosmic_journal/domain/entities/journal_entry.dart';

// Mock Implementations
import 'package:stardust/features/authentication/data/repositories/mock_auth_repository.dart';
import 'package:stardust/features/cosmic_journal/data/repositories/mock_journal_repository.dart';
import 'package:stardust/features/space_news/data/repositories/mock_space_news_repository.dart';
import 'package:stardust/features/story_engine/data/services/mock_story_engine_service.dart';
import 'package:stardust/features/achievements/data/repositories/mock_achievements_repository.dart';

// Firebase / API Implementations
import 'package:stardust/features/authentication/data/repositories/firebase_auth_repository.dart';
import 'package:stardust/features/cosmic_journal/data/repositories/firebase_journal_repository.dart';
import 'package:stardust/features/space_news/data/repositories/api_space_news_repository.dart';
import 'package:stardust/features/story_engine/data/services/gemini_story_engine_service.dart';
import 'package:stardust/features/story_engine/data/services/groq_story_engine_service.dart';
import 'package:stardust/features/achievements/data/repositories/firebase_achievements_repository.dart';

// 1. Auth Repository Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final firebaseEnabled = ref.watch(firebaseEnabledProvider);
  if (firebaseEnabled) {
    return FirebaseAuthRepository();
  } else {
    // Shared mock instance
    return MockAuthRepository();
  }
});

// Stream of currently authenticated user profile
final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return authRepo.userProfileChanges;
});

// 2. Cosmic Journal Repository Provider
final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  final firebaseEnabled = ref.watch(firebaseEnabledProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  if (firebaseEnabled) {
    return FirebaseJournalRepository();
  } else {
    return MockJournalRepository(prefs);
  }
});

// Stream of journal entries for the current logged-in user
final journalEntriesStreamProvider = StreamProvider<List<JournalEntry>>((ref) {
  final userProfileAsync = ref.watch(userProfileProvider);
  return userProfileAsync.when(
    data: (profile) {
      if (profile == null) return Stream.value([]);
      final repo = ref.watch(journalRepositoryProvider);
      return repo.watchEntries(profile.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// 3. Space News Repository Provider
final spaceNewsRepositoryProvider = Provider<SpaceNewsRepository>((ref) {
  final firebaseEnabled = ref.watch(firebaseEnabledProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  if (firebaseEnabled) {
    return ApiSpaceNewsRepository(prefs);
  } else {
    return MockSpaceNewsRepository(prefs);
  }
});

// 4. AI Story Engine Service Provider
final storyEngineServiceProvider = Provider<StoryEngineService>((ref) {
  final firebaseEnabled = ref.watch(firebaseEnabledProvider);
  final aiModel = ref.watch(aiModelProvider);

  if (!firebaseEnabled) {
    return MockStoryEngineService();
  }

  // Choose between Groq and Gemini
  if (aiModel == 'groq') {
    return GroqStoryEngineService();
  } else {
    return GeminiStoryEngineService();
  }
});

// 5. Achievements Repository Provider
final achievementsRepositoryProvider = Provider<AchievementsRepository>((ref) {
  final firebaseEnabled = ref.watch(firebaseEnabledProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  if (firebaseEnabled) {
    return FirebaseAchievementsRepository();
  } else {
    return MockAchievementsRepository(prefs);
  }
});

// Stream of user achievements
final achievementsStreamProvider = StreamProvider<List<Achievement>>((ref) {
  final userProfileAsync = ref.watch(userProfileProvider);
  return userProfileAsync.when(
    data: (profile) {
      if (profile == null) return Stream.value([]);
      final repo = ref.watch(achievementsRepositoryProvider);
      return repo.watchAchievements(profile.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});
