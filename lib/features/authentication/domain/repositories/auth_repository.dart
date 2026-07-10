import 'package:stardust/features/authentication/domain/entities/user_profile.dart';

abstract class AuthRepository {
  /// Stream of authentication profile state changes
  Stream<UserProfile?> get userProfileChanges;

  /// Fetch currently authenticated profile
  UserProfile? get currentProfile;

  /// Sign up with email and password
  Future<UserProfile> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  });

  /// Log in with email and password
  Future<UserProfile> logInWithEmail({
    required String email,
    required String password,
  });

  /// Log in with Google credentials
  Future<UserProfile> logInWithGoogle();

  /// Trigger password recovery email
  Future<void> sendForgotPasswordEmail(String email);

  /// Modify active user profile attributes
  Future<UserProfile> updateProfile({
    String? displayName,
    String? photoUrl,
    int? xp,
    String? astronomerLevel,
    int? observationStreak,
    DateTime? lastObservationDate,
  });

  /// Terminate session
  Future<void> logOut();
}
