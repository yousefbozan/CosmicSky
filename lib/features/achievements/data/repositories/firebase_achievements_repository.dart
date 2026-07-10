import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stardust/features/achievements/domain/entities/achievement.dart';
import 'package:stardust/features/achievements/domain/repositories/achievements_repository.dart';

class FirebaseAchievementsRepository implements AchievementsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _getCollection(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('achievements');
  }

  @override
  Stream<List<Achievement>> watchAchievements(String userId) {
    return _getCollection(userId).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Achievement.fromJson(data);
      }).toList();
    });
  }

  @override
  Future<List<Achievement>> getAchievements(String userId) async {
    final snapshot = await _getCollection(userId).get();
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Achievement.fromJson(data);
    }).toList();
  }

  @override
  Future<void> updateAchievementProgress(
    String userId,
    String achievementId,
    double progress,
  ) async {
    final docRef = _getCollection(userId).doc(achievementId);
    final snapshot = await docRef.get();

    final clampedProgress = progress.clamp(0.0, 1.0);
    final isUnlocked = clampedProgress >= 1.0;

    if (snapshot.exists) {
      final data = snapshot.data() as Map<String, dynamic>;
      if (data['isUnlocked'] == true) return; // Ignore if already unlocked

      await docRef.update({
        'progress': clampedProgress,
        'isUnlocked': isUnlocked,
        'unlockedAt': isUnlocked ? DateTime.now().toIso8601String() : null,
      });
    } else {
      // Create new record
      final achievementData = {
        'id': achievementId,
        'title': _getTitleForId(achievementId),
        'description': _getDescriptionForId(achievementId),
        'xpValue': _getXpForId(achievementId),
        'isUnlocked': isUnlocked,
        'unlockedAt': isUnlocked ? DateTime.now().toIso8601String() : null,
        'progress': clampedProgress,
        'iconName': _getIconForId(achievementId),
      };
      await docRef.set(achievementData);
    }
  }

  @override
  Future<void> unlockAchievement(String userId, String achievementId) async {
    await updateAchievementProgress(userId, achievementId, 1.0);
  }

  // Fallback mappings to populate details if missing
  String _getTitleForId(String id) {
    if (id == 'first_obs') return 'First Observation';
    if (id == 'moon_watch') return 'Moon Watcher';
    if (id == 'planet_hunt') return 'Planet Hunter';
    if (id == 'meteor_chase') return 'Meteor Chaser';
    return 'Deep Space Explorer';
  }

  String _getDescriptionForId(String id) {
    if (id == 'first_obs')
      return 'Record your very first celestial observation log.';
    if (id == 'moon_watch')
      return 'Observe the moon under three different lunar phases.';
    if (id == 'planet_hunt')
      return 'Log observations of at least 3 distinct planets.';
    if (id == 'meteor_chase')
      return 'Log an observation during an active meteor shower event.';
    return 'Observe a Messier object or deep sky galaxy/nebula.';
  }

  int _getXpForId(String id) {
    if (id == 'first_obs') return 50;
    if (id == 'moon_watch') return 100;
    if (id == 'planet_hunt') return 150;
    if (id == 'meteor_chase') return 200;
    return 250;
  }

  String _getIconForId(String id) {
    if (id == 'first_obs') return 'lens';
    if (id == 'moon_watch') return 'dark_mode';
    if (id == 'planet_hunt') return 'brightness_1';
    if (id == 'meteor_chase') return 'wb_sunny';
    return 'auto_awesome';
  }
}
