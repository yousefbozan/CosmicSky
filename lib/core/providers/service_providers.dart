import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:stardust/core/services/location_service.dart';
import 'package:stardust/core/services/sensors_service.dart';
import 'package:stardust/core/services/camera_service.dart';
import 'package:stardust/core/services/notification_service.dart';
import 'package:stardust/features/cosmic_feed/domain/services/cosmic_feed_service.dart';
import 'package:stardust/features/dashboard/domain/services/observation_window_service.dart';
import 'package:stardust/features/guided_tour/domain/services/guided_sky_tour_service.dart';
import 'package:stardust/features/sky_assistant/domain/services/sky_ai_service.dart';
import 'package:stardust/features/sky_assistant/data/services/groq_sky_ai_service.dart';
import 'package:stardust/core/config/groq_config.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/core/services/sky_data_services.dart';

// Inject singletons of our custom services
final locationServiceProvider = Provider<LocationService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ref.watch(dataModeProvider) == AppDataMode.live.name
      ? DeviceLocationService(prefs)
      : const MockLocationService();
});

final weatherVisibilityServiceProvider = Provider<WeatherVisibilityService>((
  ref,
) {
  return ref.watch(dataModeProvider) == AppDataMode.live.name
      ? LiveWeatherVisibilityService(ref.watch(sharedPreferencesProvider))
      : const MockWeatherVisibilityService();
});
final moonPhaseServiceProvider = Provider<MoonPhaseService>(
  (ref) => const CalculationMoonPhaseService(),
);
final planetVisibilityServiceProvider = Provider<PlanetVisibilityService>(
  (ref) => const CalculationPlanetVisibilityService(),
);
final issPassServiceProvider = Provider<IssPassService>(
  (ref) => const MockIssPassService(),
);
final weatherVisibilityProvider = FutureProvider<WeatherVisibility>((ref) {
  final lat = double.tryParse(ref.watch(userLatitudeProvider)) ?? 37.7749;
  final lon = double.tryParse(ref.watch(userLongitudeProvider)) ?? -122.4194;
  return ref.watch(weatherVisibilityServiceProvider).current(lat, lon);
});
final moonPhaseDataProvider = FutureProvider<MoonPhaseData>((ref) {
  final lat = double.tryParse(ref.watch(userLatitudeProvider)) ?? 37.7749;
  final lon = double.tryParse(ref.watch(userLongitudeProvider)) ?? -122.4194;
  return ref.watch(moonPhaseServiceProvider).phase(DateTime.now(), lat, lon);
});
final visiblePlanetsProvider = FutureProvider<List<CelestialObject>>((ref) {
  final lat = double.tryParse(ref.watch(userLatitudeProvider)) ?? 37.7749;
  final lon = double.tryParse(ref.watch(userLongitudeProvider)) ?? -122.4194;
  return ref
      .watch(planetVisibilityServiceProvider)
      .visiblePlanets(lat, lon, DateTime.now());
});

final sensorsServiceProvider = Provider<SensorsService>((ref) {
  final service = SensorsService();
  ref.onDispose(() {
    service.stopListening();
  });
  return service;
});

final cameraServiceProvider = Provider<CameraService>((ref) {
  return CameraService();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final observationWindowServiceProvider = Provider<ObservationWindowService>((
  ref,
) {
  return const MockObservationWindowService();
});

final skyAiServiceProvider = Provider<SkyAiService>((ref) {
  if (GroqConfig.canUseGroq) return GroqSkyAiService();
  if (kDebugMode)
    debugPrint('AI provider: Mock | Reason: GROQ_API_KEY bulunamadı');
  return const MockSkyAiService();
});

final guidedSkyTourServiceProvider = Provider<GuidedSkyTourService>((ref) {
  return const MockGuidedSkyTourService();
});

final cosmicFeedServiceProvider = Provider<CosmicFeedService>((ref) {
  final key = ref.watch(nasaApiKeyProvider).trim();
  if (ref.watch(dataModeProvider) == AppDataMode.live.name && key.isNotEmpty) {
    return LiveCosmicFeedService(key, ref.watch(sharedPreferencesProvider));
  }
  return const MockCosmicFeedService();
});

// Stream of real-time device orientation updates
final orientationStreamProvider = StreamProvider<SensorOrientation>((ref) {
  final sensorsService = ref.watch(sensorsServiceProvider);
  sensorsService.startListening();
  return sensorsService.orientationStream;
});

// Stream of notifications inbox
final notificationsListProvider = StreamProvider<List<StardustNotification>>((
  ref,
) {
  final notificationService = ref.watch(notificationServiceProvider);
  return notificationService.notificationsStream;
});
