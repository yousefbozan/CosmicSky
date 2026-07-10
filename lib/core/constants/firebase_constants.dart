class FirebaseConstants {
  // Collection Names
  static const String usersCollection = 'users';
  static const String observationsCollection = 'observations';
  static const String journalsCollection = 'journals';
  static const String achievementsCollection = 'achievements';
  static const String storiesCollection = 'stories';
  static const String newsCollection = 'news';
  static const String eventsCollection = 'events';

  // User Document Fields
  static const String fieldUid = 'uid';
  static const String fieldEmail = 'email';
  static const String fieldDisplayName = 'displayName';
  static const String fieldPhotoUrl = 'photoUrl';
  static const String fieldXp = 'xp';
  static const String fieldAstronomerLevel = 'astronomerLevel';
  static const String fieldObservationStreak = 'observationStreak';
  static const String fieldLastObservationDate = 'lastObservationDate';
  static const String fieldCreatedAt = 'createdAt';
  static const String fieldUpdatedAt = 'updatedAt';

  // Observation Document Fields
  static const String fieldUserId = 'userId';
  static const String fieldObjectId = 'objectId';
  static const String fieldObjectName = 'objectName';
  static const String fieldObjectType = 'objectType';
  static const String fieldObservationDate = 'observationDate';
  static const String fieldNotes = 'notes';
  static const String fieldPhotoUrls = 'photoUrls';
  static const String fieldLocationName = 'locationName';
  static const String fieldLatitude = 'latitude';
  static const String fieldLongitude = 'longitude';
  static const String fieldConditions = 'conditions';
  static const String fieldEquipment = 'equipment';

  // Journal Document Fields
  static const String fieldJournalTitle = 'journalTitle';
  static const String fieldJournalContent = 'journalContent';
  static const String fieldTags = 'tags';
  static const String fieldIsPublic = 'isPublic';

  // Achievement Document Fields
  static const String fieldAchievementId = 'achievementId';
  static const String fieldAchievementName = 'achievementName';
  static const String fieldAchievementDescription = 'achievementDescription';
  static const String fieldUnlockedAt = 'unlockedAt';
  static const String fieldIcon = 'icon';

  // Story Document Fields
  static const String fieldStoryId = 'storyId';
  static const String fieldStoryTitle = 'storyTitle';
  static const String fieldStoryContent = 'storyContent';
  static const String fieldGeneratedAt = 'generatedAt';
  static const String fieldStoryLocation = 'storyLocation';
  static const String fieldMoonPhase = 'moonPhase';
  static const String fieldVisiblePlanets = 'visiblePlanets';

  // News Document Fields
  static const String fieldNewsId = 'newsId';
  static const String fieldNewsTitle = 'newsTitle';
  static const String fieldSummary = 'summary';
  static const String fieldNewsContent = 'newsContent';
  static const String fieldImageUrl = 'imageUrl';
  static const String fieldSource = 'source';
  static const String fieldPublishedAt = 'publishedAt';
  static const String fieldUrl = 'url';

  // Event Document Fields
  static const String fieldEventId = 'eventId';
  static const String fieldEventName = 'eventName';
  static const String fieldEventType = 'eventType';
  static const String fieldEventDate = 'eventDate';
  static const String fieldDescription = 'description';
  static const String fieldVisibility = 'visibility';
}
