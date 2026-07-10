class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final int xp;
  final String astronomerLevel; // e.g. Stargazer, Planet Hunter...
  final int observationStreak;
  final DateTime lastObservationDate;

  UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.xp,
    required this.astronomerLevel,
    required this.observationStreak,
    required this.lastObservationDate,
  });

  UserProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    int? xp,
    String? astronomerLevel,
    int? observationStreak,
    DateTime? lastObservationDate,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      xp: xp ?? this.xp,
      astronomerLevel: astronomerLevel ?? this.astronomerLevel,
      observationStreak: observationStreak ?? this.observationStreak,
      lastObservationDate: lastObservationDate ?? this.lastObservationDate,
    );
  }
}
