import 'dart:async';
import 'package:stardust/features/authentication/domain/entities/user_profile.dart';
import 'package:stardust/features/authentication/domain/repositories/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  final StreamController<UserProfile?> _controller =
      StreamController<UserProfile?>.broadcast();
  UserProfile? _currentProfile;

  MockAuthRepository() {
    // Start with logged out state
    _currentProfile = null;
    _controller.add(null);
  }

  @override
  Stream<UserProfile?> get userProfileChanges => _controller.stream;

  @override
  UserProfile? get currentProfile => _currentProfile;

  @override
  Future<UserProfile> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate server delay
    final profile = UserProfile(
      uid: 'mock_uid_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      displayName: displayName,
      xp: 0,
      astronomerLevel: 'Stargazer',
      observationStreak: 0,
      lastObservationDate: DateTime.now().subtract(const Duration(days: 1)),
    );
    _currentProfile = profile;
    _controller.add(profile);
    return profile;
  }

  @override
  Future<UserProfile> logInWithEmail({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    final profile = UserProfile(
      uid: 'mock_uid_12345',
      email: email,
      displayName: email.split('@').first.toUpperCase(),
      xp: 150,
      astronomerLevel: 'Stargazer',
      observationStreak: 3,
      lastObservationDate: DateTime.now().subtract(const Duration(days: 1)),
    );
    _currentProfile = profile;
    _controller.add(profile);
    return profile;
  }

  @override
  Future<UserProfile> logInWithGoogle() async {
    await Future.delayed(const Duration(seconds: 1));
    final profile = UserProfile(
      uid: 'mock_uid_google_678',
      email: 'cosmic.explorer@gmail.com',
      displayName: 'Cosmic Explorer',
      photoUrl:
          'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
      xp: 450,
      astronomerLevel: 'Sky Watcher',
      observationStreak: 7,
      lastObservationDate: DateTime.now(),
    );
    _currentProfile = profile;
    _controller.add(profile);
    return profile;
  }

  @override
  Future<void> sendForgotPasswordEmail(String email) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<UserProfile> updateProfile({
    String? displayName,
    String? photoUrl,
    int? xp,
    String? astronomerLevel,
    int? observationStreak,
    DateTime? lastObservationDate,
  }) async {
    if (_currentProfile == null) throw Exception('No user authenticated');

    final updated = _currentProfile!.copyWith(
      displayName: displayName,
      photoUrl: photoUrl,
      xp: xp,
      astronomerLevel: astronomerLevel,
      observationStreak: observationStreak,
      lastObservationDate: lastObservationDate,
    );
    _currentProfile = updated;
    _controller.add(updated);
    return updated;
  }

  @override
  Future<void> logOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentProfile = null;
    _controller.add(null);
  }
}
