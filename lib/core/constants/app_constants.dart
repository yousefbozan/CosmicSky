class AppConstants {
  // App Info
  static const String appName = 'Stardust';
  static const String appVersion = '1.0.0';

  // Astronomy Constants
  static const double earthTilt = 23.44; // degrees
  static const double moonDistance = 384400; // km
  static const double auDistance = 149597870.7; // km (1 AU)

  // Astronomer Level Thresholds
  static const int xpStargazer = 0;
  static const int xpSkyWatcher = 200;
  static const int xpPlanetHunterLevel = 500;
  static const int xpDeepSpaceExplorerLevel = 1000;
  static const int xpCosmicNavigator = 2000;

  // Achievement XP Rewards
  static const int xpFirstObservation = 50;
  static const int xpMoonWatcher = 100;
  static const int xpPlanetHunterAchievement = 150;
  static const int xpMeteorChaser = 200;
  static const int xpDeepSpaceExplorerAchievement = 300;

  // Observation Difficulty Levels
  static const List<String> difficultyLevels = [
    'Very Easy',
    'Easy',
    'Moderate',
    'Challenging',
    'Difficult',
  ];

  // Telescope Types
  static const List<String> telescopeTypes = [
    'Naked Eye',
    'Binoculars',
    'Small Telescope (60-90mm)',
    'Medium Telescope (100-150mm)',
    'Large Telescope (200mm+)',
  ];

  // Experience Levels
  static const List<String> experienceLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'Expert',
  ];

  // Cache Duration
  static const int storyCacheDurationHours = 24;
  static const int newsCacheDurationHours = 6;
  static const int eventsCacheDurationDays = 7;

  // Animation Durations
  static const int defaultAnimationDuration = 300;
  static const int longAnimationDuration = 600;
  static const int shortAnimationDuration = 150;
}

class AstronomerLevels {
  static const String stargazer = 'Stargazer';
  static const String skyWatcher = 'Sky Watcher';
  static const String planetHunter = 'Planet Hunter';
  static const String deepSpaceExplorer = 'Deep Space Explorer';
  static const String cosmicNavigator = 'Cosmic Navigator';

  static String getLevelForXp(int xp) {
    if (xp >= AppConstants.xpCosmicNavigator) return cosmicNavigator;
    if (xp >= AppConstants.xpDeepSpaceExplorerLevel) return deepSpaceExplorer;
    if (xp >= AppConstants.xpPlanetHunterLevel) return planetHunter;
    if (xp >= AppConstants.xpSkyWatcher) return skyWatcher;
    return stargazer;
  }

  static int getXpForNextLevel(String currentLevel) {
    switch (currentLevel) {
      case stargazer:
        return AppConstants.xpSkyWatcher;
      case skyWatcher:
        return AppConstants.xpPlanetHunterLevel;
      case planetHunter:
        return AppConstants.xpDeepSpaceExplorerLevel;
      case deepSpaceExplorer:
        return AppConstants.xpCosmicNavigator;
      case cosmicNavigator:
        return AppConstants.xpCosmicNavigator + 500;
      default:
        return AppConstants.xpSkyWatcher;
    }
  }
}
