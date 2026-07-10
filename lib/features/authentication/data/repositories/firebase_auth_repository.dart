import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stardust/features/authentication/domain/entities/user_profile.dart';
import 'package:stardust/features/authentication/domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final fb.FirebaseAuth _firebaseAuth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserProfile? _cachedProfile;

  @override
  Stream<UserProfile?> get userProfileChanges {
    return _firebaseAuth.authStateChanges().asyncMap((fb.User? fbUser) async {
      if (fbUser == null) {
        _cachedProfile = null;
        return null;
      }
      try {
        final profile = await _fetchProfile(fbUser.uid, fbUser.email ?? '');
        _cachedProfile = profile;
        return profile;
      } catch (e) {
        // Fallback profile if Firestore is not accessible or setup
        final fallback = UserProfile(
          uid: fbUser.uid,
          email: fbUser.email ?? '',
          displayName: fbUser.displayName ?? 'Stardust Explorer',
          photoUrl: fbUser.photoURL,
          xp: 0,
          astronomerLevel: 'Stargazer',
          observationStreak: 0,
          lastObservationDate: DateTime.now(),
        );
        _cachedProfile = fallback;
        return fallback;
      }
    });
  }

  @override
  UserProfile? get currentProfile => _cachedProfile;

  Future<UserProfile> _fetchProfile(String uid, String email) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) {
      // Create initial profile in Firestore
      final initialData = {
        'uid': uid,
        'email': email,
        'displayName': email.split('@').first,
        'photoUrl': null,
        'xp': 0,
        'astronomerLevel': 'Stargazer',
        'observationStreak': 0,
        'lastObservationDate': DateTime.now().toIso8601String(),
      };
      await _firestore.collection('users').doc(uid).set(initialData);
      return UserProfile(
        uid: uid,
        email: email,
        displayName: email.split('@').first,
        xp: 0,
        astronomerLevel: 'Stargazer',
        observationStreak: 0,
        lastObservationDate: DateTime.now(),
      );
    }

    final data = doc.data()!;
    return UserProfile(
      uid: uid,
      email: email,
      displayName: data['displayName'] as String,
      photoUrl: data['photoUrl'] as String?,
      xp: data['xp'] as int,
      astronomerLevel: data['astronomerLevel'] as String,
      observationStreak: data['observationStreak'] as int,
      lastObservationDate: DateTime.parse(
        data['lastObservationDate'] as String,
      ),
    );
  }

  @override
  Future<UserProfile> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final fbUser = credential.user!;

    final initialData = {
      'uid': fbUser.uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': null,
      'xp': 0,
      'astronomerLevel': 'Stargazer',
      'observationStreak': 0,
      'lastObservationDate': DateTime.now().toIso8601String(),
    };

    await _firestore.collection('users').doc(fbUser.uid).set(initialData);
    final profile = UserProfile(
      uid: fbUser.uid,
      email: email,
      displayName: displayName,
      xp: 0,
      astronomerLevel: 'Stargazer',
      observationStreak: 0,
      lastObservationDate: DateTime.now(),
    );
    _cachedProfile = profile;
    return profile;
  }

  @override
  Future<UserProfile> logInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final fbUser = credential.user!;
    final profile = await _fetchProfile(fbUser.uid, email);
    _cachedProfile = profile;
    return profile;
  }

  @override
  Future<UserProfile> logInWithGoogle() async {
    // Note: Google Sign In requires native configuration.
    // In our firebase implementation, this matches standard Firebase practices.
    throw UnimplementedError(
      'Google Sign-in requires platform-specific configuration assets.',
    );
  }

  @override
  Future<void> sendForgotPasswordEmail(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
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
    final user = _firebaseAuth.currentUser;
    if (user == null) throw Exception('No user authenticated');

    final Map<String, dynamic> updates = {};
    if (displayName != null) updates['displayName'] = displayName;
    if (photoUrl != null) updates['photoUrl'] = photoUrl;
    if (xp != null) updates['xp'] = xp;
    if (astronomerLevel != null) updates['astronomerLevel'] = astronomerLevel;
    if (observationStreak != null)
      updates['observationStreak'] = observationStreak;
    if (lastObservationDate != null) {
      updates['lastObservationDate'] = lastObservationDate.toIso8601String();
    }

    await _firestore.collection('users').doc(user.uid).update(updates);

    final updatedProfile = await _fetchProfile(user.uid, user.email ?? '');
    _cachedProfile = updatedProfile;
    return updatedProfile;
  }

  @override
  Future<void> logOut() async {
    await _firebaseAuth.signOut();
    _cachedProfile = null;
  }
}
