import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stardust/features/achievements/domain/entities/achievement.dart';
import 'package:stardust/features/achievements/domain/repositories/achievements_repository.dart';

class MockAchievementsRepository implements AchievementsRepository {
  final SharedPreferences _prefs;
  static const String _storageKey = 'stardust_achievements_data';

  final StreamController<List<Achievement>> _streamController =
      StreamController<List<Achievement>>.broadcast();

  MockAchievementsRepository(this._prefs) {
    _loadAchievements().then((achievements) {
      _streamController.add(achievements);
    });
  }

  final List<Achievement> _defaultAchievements = [
    Achievement(
      id: 'first_obs',
      title: 'First Observation',
      description: 'Record your very first celestial observation log.',
      xpValue: 50,
      progress: 0.0,
      iconName: 'lens',
    ),
    Achievement(
      id: 'moon_watch',
      title: 'Moon Watcher',
      description: 'Observe the moon under three different lunar phases.',
      xpValue: 100,
      progress: 0.0,
      iconName: 'dark_mode',
    ),
    Achievement(
      id: 'planet_hunt',
      title: 'Planet Hunter',
      description: 'Log observations of at least 3 distinct planets.',
      xpValue: 150,
      progress: 0.0,
      iconName: 'brightness_1',
    ),
    Achievement(
      id: 'meteor_chase',
      title: 'Meteor Chaser',
      description: 'Log an observation during an active meteor shower event.',
      xpValue: 200,
      progress: 0.0,
      iconName: 'wb_sunny',
    ),
    Achievement(
      id: 'deep_space',
      title: 'Deep Space Explorer',
      description: 'Observe a Messier object or deep sky galaxy/nebula.',
      xpValue: 250,
      progress: 0.0,
      iconName: 'auto_awesome',
    ),
  ];

  Future<List<Achievement>> _loadAchievements() async {
    final rawJson = _prefs.getString(_storageKey);
    if (rawJson == null) {
      await _saveAchievements(_defaultAchievements);
      return _defaultAchievements;
    }

    try {
      final List<dynamic> decoded = jsonDecode(rawJson) as List;
      return decoded
          .map((item) => Achievement.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _defaultAchievements;
    }
  }

  Future<void> _saveAchievements(List<Achievement> list) async {
    final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
    await _prefs.setString(_storageKey, encoded);
    _streamController.add(list);
  }

  @override
  Stream<List<Achievement>> watchAchievements(String userId) {
    _loadAchievements().then((list) => _streamController.add(list));
    return _streamController.stream;
  }

  @override
  Future<List<Achievement>> getAchievements(String userId) async {
    return _loadAchievements();
  }

  @override
  Future<void> updateAchievementProgress(
    String userId,
    String achievementId,
    double progress,
  ) async {
    final list = await _loadAchievements();
    final idx = list.indexWhere((a) => a.id == achievementId);
    if (idx != -1) {
      final item = list[idx];
      if (item.isUnlocked) return; // Already completed

      final double clampedProgress = progress.clamp(0.0, 1.0);
      final bool unlock = clampedProgress >= 1.0;

      list[idx] = item.copyWith(
        progress: clampedProgress,
        isUnlocked: unlock,
        unlockedAt: unlock ? DateTime.now() : null,
      );
      await _saveAchievements(list);
    }
  }

  @override
  Future<void> unlockAchievement(String userId, String achievementId) async {
    await updateAchievementProgress(userId, achievementId, 1.0);
  }
}
