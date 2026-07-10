import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:stardust/core/services/nasa_api_service.dart';
import 'package:stardust/core/services/astronomic_data_api_service.dart';
import 'package:stardust/core/services/api_data_mapper.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/features/events_center/domain/entities/astronomy_event.dart';

// NASA API Service Provider
final nasaApiServiceProvider = Provider<NasaApiService>((ref) {
  return NasaApiService(apiKey: ref.watch(nasaApiKeyProvider));
});

// Astronomic Data API Service Provider
final astronomicApiServiceProvider = Provider<AstronomicDataApiService>((ref) {
  return AstronomicDataApiService();
});

// Get Planet Positions (Dynamic) - Returns formatted planet data
final planetPositionsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final lat = double.parse(ref.watch(userLatitudeProvider));
  final lon = double.parse(ref.watch(userLongitudeProvider));
  final service = ref.watch(astronomicApiServiceProvider);

  try {
    final data = await service.getPlanetPositions(
      latitude: lat,
      longitude: lon,
      date: DateTime.now(),
    );
    return ApiDataMapper.mapPlanetData(data);
  } catch (e) {
    return [
      {
        'name': 'Venus',
        'mag': '-3.9',
        'time': 'Dusk',
        'visible': true,
        'color': const Color(0xFFFFEB3B),
      },
      {
        'name': 'Mars',
        'mag': '+1.2',
        'time': 'Midnight',
        'visible': true,
        'color': const Color(0xFFFF7043),
      },
      {
        'name': 'Jupiter',
        'mag': '-2.1',
        'time': 'Late Night',
        'visible': true,
        'color': const Color(0xFF78909C),
      },
      {
        'name': 'Saturn',
        'mag': '+0.8',
        'time': 'All Night',
        'visible': false,
        'color': const Color(0xFFBFA36D),
      },
    ];
  }
});

// Get Celestial Bodies as Events
final celestialBodiesEventsProvider = FutureProvider<List<AstronomyEvent>>((
  ref,
) async {
  final lat = double.parse(ref.watch(userLatitudeProvider));
  final lon = double.parse(ref.watch(userLongitudeProvider));
  final service = ref.watch(astronomicApiServiceProvider);

  try {
    final data = await service.getCelestialBodies(
      latitude: lat,
      longitude: lon,
      date: DateTime.now(),
    );
    return ApiDataMapper.mapCelestialBodies(data);
  } catch (e) {
    return [];
  }
});

// Get Astronomic Events (Eclipses, Conjunctions, etc.)
final astronomicEventsProvider = FutureProvider<List<AstronomyEvent>>((
  ref,
) async {
  final lat = double.parse(ref.watch(userLatitudeProvider));
  final lon = double.parse(ref.watch(userLongitudeProvider));
  final service = ref.watch(astronomicApiServiceProvider);

  try {
    final now = DateTime.now();
    final data = await service.getAstronomicEvents(
      latitude: lat,
      longitude: lon,
      fromDate: now,
      toDate: now.add(const Duration(days: 90)),
    );
    return ApiDataMapper.mapAstronomicEvents(data);
  } catch (e) {
    return [];
  }
});

// Combined Events Provider (Astronomical + Celestial)
final allAstronomicEventsProvider = FutureProvider<List<AstronomyEvent>>((
  ref,
) async {
  try {
    final astronomicEvents = await ref.watch(astronomicEventsProvider.future);
    final celestialEvents = await ref.watch(
      celestialBodiesEventsProvider.future,
    );

    final allEvents = [...astronomicEvents, ...celestialEvents];
    allEvents.sort((a, b) => a.startTime.compareTo(b.startTime));

    return allEvents;
  } catch (e) {
    return [];
  }
});

// Get Sky Map Data
final skyMapProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final lat = double.parse(ref.watch(userLatitudeProvider));
  final lon = double.parse(ref.watch(userLongitudeProvider));
  final service = ref.watch(astronomicApiServiceProvider);

  try {
    return await service.getSkyMap(
      latitude: lat,
      longitude: lon,
      date: DateTime.now(),
      zoomLevel: 1.0,
    );
  } catch (e) {
    return {'stars': [], 'constellations': []};
  }
});

// Get APOD (Astronomy Picture of the Day)
final apodProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final service = ref.watch(nasaApiServiceProvider);

  try {
    return await service.getApod();
  } catch (e) {
    return {
      'title': 'Space Image',
      'explanation': 'Loading from NASA...',
      'url': 'https://apod.nasa.gov/apod/image/9409/earth_apollo17.jpg',
    };
  }
});

// Get ISS Position
final issPositionProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final service = ref.watch(astronomicApiServiceProvider);

  try {
    return await service.getISSPosition();
  } catch (e) {
    return {'latitude': 37.7749, 'longitude': -122.4194, 'altitude': 408};
  }
});

// Get Near Earth Objects
final neoProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final service = ref.watch(nasaApiServiceProvider);

  try {
    return await service.getNearEarthObjects();
  } catch (e) {
    return {'near_earth_objects': {}};
  }
});
