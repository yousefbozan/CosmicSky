import 'package:stardust/features/achievements/domain/entities/achievement.dart';

abstract class AchievementsRepository {
  /// Stream of user achievements
  Stream<List<Achievement>> watchAchievements(String userId);

  /// Fetch user achievements once
  Future<List<Achievement>> getAchievements(String userId);

  /// Update the status of progress for an achievement
  Future<void> updateAchievementProgress(
    String userId,
    String achievementId,
    double progress,
  );

  /// Unlock an achievement immediately, award XP, update level title
  Future<void> unlockAchievement(String userId, String achievementId);
}
