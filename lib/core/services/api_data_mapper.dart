import 'package:flutter/material.dart';
import 'package:stardust/features/events_center/domain/entities/astronomy_event.dart';

/// Maps API responses to domain models
class ApiDataMapper {
  /// Convert planet data from API to display format
  static List<Map<String, dynamic>> mapPlanetData(
    Map<String, dynamic> apiResponse,
  ) {
    try {
      final planets = apiResponse['planets'] as List?;
      if (planets == null || planets.isEmpty) {
        return getDefaultPlanets();
      }

      return planets.map((planet) {
        final planetMap = planet as Map<String, dynamic>;
        return {
          'name': planetMap['name'] ?? 'Unknown',
          'mag': _formatMagnitude(planetMap['magnitude'] ?? 0),
          'time': _getVisibilityTime(planetMap['altitude'] ?? 0),
          'visible': (planetMap['altitude'] ?? -90) > -6,
          'color': _getPlanetColor(planetMap['name'] ?? ''),
        };
      }).toList();
    } catch (e) {
      return getDefaultPlanets();
    }
  }

  /// Convert celestial bodies to events
  static List<AstronomyEvent> mapCelestialBodies(
    Map<String, dynamic> apiResponse,
  ) {
    try {
      final bodies = apiResponse['bodies'] as List?;
      if (bodies == null || bodies.isEmpty) {
        return getDefaultEvents();
      }

      return bodies.asMap().entries.map((entry) {
        final idx = entry.key;
        final body = entry.value as Map<String, dynamic>;
        return AstronomyEvent(
          id: body['id'] ?? 'celestial_$idx',
          name: body['name'] ?? 'Celestial Object',
          description: body['description'] ?? 'A celestial body',
          detailedDescription: body['detailed_description'] ?? '',
          startTime: DateTime.now(),
          endTime: DateTime.now().add(const Duration(days: 1)),
          type: EventType.conjunction,
          visibilityScore: _calculateVisibilityScore(body),
          peakTime: body['peak_time'] ?? 'All night',
          isNotificationSet: false,
          difficulty: 'Beginner',
        );
      }).toList();
    } catch (e) {
      return getDefaultEvents();
    }
  }

  /// Convert API events to domain events
  static List<AstronomyEvent> mapAstronomicEvents(
    Map<String, dynamic> apiResponse,
  ) {
    try {
      final events = apiResponse['events'] as List?;
      if (events == null || events.isEmpty) {
        return getDefaultEvents();
      }

      return events.asMap().entries.map((entry) {
        final idx = entry.key;
        final event = entry.value as Map<String, dynamic>;
        return AstronomyEvent(
          id: event['id'] ?? 'event_$idx',
          name: event['name'] ?? 'Astronomical Event',
          description: event['description'] ?? '',
          detailedDescription: event['detailed_description'] ?? '',
          startTime: _parseDateTime(event['start_time']) ?? DateTime.now(),
          endTime:
              _parseDateTime(event['end_time']) ??
              DateTime.now().add(const Duration(days: 1)),
          type: _getEventType(event['type'] ?? 'unknown'),
          visibilityScore:
              ((event['visibility_score'] as num?)?.toDouble() ?? 75.0),
          peakTime: event['peak_time'] ?? 'TBD',
          isNotificationSet: false,
          difficulty: event['difficulty'] ?? 'Beginner',
        );
      }).toList();
    } catch (e) {
      return getDefaultEvents();
    }
  }

  // Helper Methods
  static String _formatMagnitude(dynamic mag) {
    if (mag is num) {
      return mag >= 0 ? '+${mag.toStringAsFixed(1)}' : mag.toStringAsFixed(1);
    }
    return '0.0';
  }

  static String _getVisibilityTime(double altitude) {
    if (altitude > 30) return 'High in Sky';
    if (altitude > 0) return 'Mid-Night';
    if (altitude > -6) return 'Twilight';
    return 'Below Horizon';
  }

  static dynamic _getPlanetColor(String name) {
    final colorMap = {
      'Venus': const Color(0xFFFFEB3B),
      'Mars': const Color(0xFFFF7043),
      'Jupiter': const Color(0xFF78909C),
      'Saturn': const Color(0xFFBFA36D),
      'Mercury': const Color(0xFFA0A0A0),
      'Uranus': const Color(0xFF4FC3F7),
      'Neptune': const Color(0xFF2196F3),
    };
    return colorMap[name] ?? const Color(0xFFBBBBBB);
  }

  static double _calculateVisibilityScore(Map<String, dynamic> body) {
    final altitude = (body['altitude'] ?? 0) as num;
    final brightness = (body['magnitude'] ?? 5) as num;

    double score = 50.0;
    score += (altitude.toDouble() / 90.0) * 30;
    score -= brightness.toDouble() * 2;
    return score.clamp(0, 100).toDouble();
  }

  static EventType _getEventType(String typeStr) {
    switch (typeStr.toLowerCase()) {
      case 'meteor':
      case 'meteor_shower':
        return EventType.meteorShower;
      case 'lunar_eclipse':
        return EventType.lunarEclipse;
      case 'solar_eclipse':
        return EventType.solarEclipse;
      case 'conjunction':
        return EventType.conjunction;
      case 'iss':
      case 'iss_flyover':
        return EventType.issFlyover;
      default:
        return EventType.conjunction;
    }
  }

  static DateTime? _parseDateTime(dynamic dateStr) {
    if (dateStr is String) {
      try {
        return DateTime.parse(dateStr);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  static List<Map<String, dynamic>> getDefaultPlanets() {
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

  static List<AstronomyEvent> getDefaultEvents() {
    return [
      AstronomyEvent(
        id: 'evt_1',
        name: 'Perseid Meteor Shower Peak',
        description:
            'Up to 100 meteors per hour at peak. Best viewed after midnight from dark skies.',
        detailedDescription:
            'The Perseids are debris from Comet 109P/Swift-Tuttle. Earth passes through the debris trail annually. ZHR (Zenithal Hourly Rate) peaks at 100.',
        startTime: DateTime.now().add(const Duration(days: 3)),
        endTime: DateTime.now().add(const Duration(days: 4)),
        type: EventType.meteorShower,
        visibilityScore: 94,
        peakTime: '02:00 AM local time',
        isNotificationSet: false,
        difficulty: 'Beginner',
      ),
      AstronomyEvent(
        id: 'evt_2',
        name: 'Total Lunar Eclipse',
        description:
            'The Moon passes completely through Earth\'s umbral shadow, turning a deep copper-red.',
        detailedDescription:
            'This total lunar eclipse is visible across North America, South America, Europe, and Africa. Duration of totality: 83 minutes.',
        startTime: DateTime.now().add(const Duration(days: 14)),
        endTime: DateTime.now().add(const Duration(days: 14, hours: 4)),
        type: EventType.lunarEclipse,
        visibilityScore: 88,
        peakTime: '11:11 PM UTC',
        isNotificationSet: true,
        difficulty: 'Beginner',
      ),
    ];
  }
}
