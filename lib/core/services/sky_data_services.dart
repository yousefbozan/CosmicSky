import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stardust/core/utils/astronomy_utils.dart';

class WeatherVisibility {
  final double cloudCoverPercent, humidity, temperature, windSpeed;
  final double? visibilityKm;
  final String weatherDescription, shortReason;
  final int observationQualityScore;
  final DateTime updatedAt;
  final bool isFallback;
  const WeatherVisibility({
    required this.cloudCoverPercent,
    required this.humidity,
    required this.temperature,
    required this.windSpeed,
    this.visibilityKm,
    required this.weatherDescription,
    required this.shortReason,
    required this.observationQualityScore,
    required this.updatedAt,
    this.isFallback = false,
  });
  Map<String, dynamic> toJson() => {
    'cloud': cloudCoverPercent,
    'humidity': humidity,
    'temperature': temperature,
    'wind': windSpeed,
    'visibility': visibilityKm,
    'description': weatherDescription,
    'reason': shortReason,
    'score': observationQualityScore,
    'updatedAt': updatedAt.toIso8601String(),
  };
  factory WeatherVisibility.fromJson(
    Map<String, dynamic> j, {
    bool fallback = false,
  }) => WeatherVisibility(
    cloudCoverPercent: (j['cloud'] as num).toDouble(),
    humidity: (j['humidity'] as num).toDouble(),
    temperature: (j['temperature'] as num).toDouble(),
    windSpeed: (j['wind'] as num).toDouble(),
    visibilityKm: (j['visibility'] as num?)?.toDouble(),
    weatherDescription: j['description'] as String,
    shortReason: j['reason'] as String,
    observationQualityScore: j['score'] as int,
    updatedAt: DateTime.parse(j['updatedAt'] as String),
    isFallback: fallback,
  );
}

abstract class WeatherVisibilityService {
  Future<WeatherVisibility> current(double latitude, double longitude);
}

class MockWeatherVisibilityService implements WeatherVisibilityService {
  const MockWeatherVisibilityService();
  @override
  Future<WeatherVisibility> current(double latitude, double longitude) async =>
      WeatherVisibility(
        cloudCoverPercent: 14,
        humidity: 42,
        temperature: 16,
        windSpeed: 8,
        visibilityKm: 20,
        weatherDescription: 'Çoğunlukla açık',
        shortReason: 'Düşük bulut oranı ve uygun nem.',
        observationQualityScore: 84,
        updatedAt: DateTime.now(),
        isFallback: true,
      );
}

class LiveWeatherVisibilityService implements WeatherVisibilityService {
  final SharedPreferences prefs;
  final http.Client client;
  final WeatherVisibilityService fallback;
  LiveWeatherVisibilityService(
    this.prefs, {
    http.Client? client,
    this.fallback = const MockWeatherVisibilityService(),
  }) : client = client ?? http.Client();
  @override
  Future<WeatherVisibility> current(double latitude, double longitude) async {
    try {
      final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': '$latitude',
        'longitude': '$longitude',
        'current':
            'temperature_2m,relative_humidity_2m,cloud_cover,wind_speed_10m,weather_code',
        'hourly': 'visibility',
        'timezone': 'auto',
      });
      final response = await client
          .get(uri)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) throw Exception('Weather unavailable');
      final root = jsonDecode(response.body) as Map<String, dynamic>;
      final c = root['current'] as Map<String, dynamic>;
      final cloud = (c['cloud_cover'] as num).toDouble(),
          humidity = (c['relative_humidity_2m'] as num).toDouble(),
          wind = (c['wind_speed_10m'] as num).toDouble();
      final score =
          (100 -
                  cloud * .65 -
                  math.max(0, humidity - 55) * .3 -
                  math.max(0, wind - 25) * .5)
              .round()
              .clamp(0, 100);
      final value = WeatherVisibility(
        cloudCoverPercent: cloud,
        humidity: humidity,
        temperature: (c['temperature_2m'] as num).toDouble(),
        windSpeed: wind,
        weatherDescription: _description((c['weather_code'] as num).toInt()),
        shortReason: cloud < 25
            ? 'Düşük bulut oranı açık gökyüzü gözlemini destekliyor.'
            : cloud < 60
            ? 'Bazı bulutlar gözlemi kesintiye uğratabilir.'
            : 'Yoğun bulut örtüsü gözlemi sınırlıyor.',
        observationQualityScore: score,
        updatedAt: DateTime.now(),
      );
      await prefs.setString('cache_weather', jsonEncode(value.toJson()));
      return value;
    } catch (_) {
      final cached = prefs.getString('cache_weather');
      if (cached != null) {
        try {
          return WeatherVisibility.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
            fallback: true,
          );
        } catch (_) {}
      }
      return fallback.current(latitude, longitude);
    }
  }

  String _description(int code) => code == 0
      ? 'Açık gökyüzü'
      : code <= 3
      ? 'Parçalı bulutlu'
      : code <= 67
      ? 'Bulutlu veya yağmurlu'
      : 'Değişken hava';
}

class MoonPhaseData {
  final String phaseName, observationImpact, beginnerExplanation;
  final double illuminationPercent, moonAge;
  final DateTime? moonriseTime, moonsetTime;
  final DateTime updatedAt;
  const MoonPhaseData({
    required this.phaseName,
    required this.illuminationPercent,
    required this.moonAge,
    this.moonriseTime,
    this.moonsetTime,
    required this.observationImpact,
    required this.beginnerExplanation,
    required this.updatedAt,
  });
}

abstract class MoonPhaseService {
  Future<MoonPhaseData> phase(DateTime date, double latitude, double longitude);
}

class CalculationMoonPhaseService implements MoonPhaseService {
  const CalculationMoonPhaseService();
  @override
  Future<MoonPhaseData> phase(
    DateTime date,
    double latitude,
    double longitude,
  ) async {
    final p = AstronomyUtils.calculateMoonPhase(date);
    final illum = (1 - math.cos(2 * math.pi * p)) * 50;
    final names = p < .03 || p > .97
        ? 'Yeni Ay'
        : p < .22
        ? 'Büyüyen Hilal'
        : p < .28
        ? 'İlk Dördün'
        : p < .47
        ? 'Büyüyen Şişkin Ay'
        : p < .53
        ? 'Dolunay'
        : p < .72
        ? 'Küçülen Şişkin Ay'
        : p < .78
        ? 'Son Dördün'
        : 'Küçülen Hilal';
    final bright = illum > 65;
    return MoonPhaseData(
      phaseName: names,
      illuminationPercent: illum,
      moonAge: p * 29.53059,
      observationImpact: bright
          ? 'Parlak Ay ışığı soluk cisimlerin kontrastını azaltır.'
          : 'Karanlık gökyüzü soluk derin gökyüzü cisimlerini destekler.',
      beginnerExplanation: bright
          ? 'Ay bu gece parlak. Gezegenler ve Ay en kolay hedeflerdir.'
          : 'Daha karanlık gökyüzü galaksileri ve bulutsuları görmeyi kolaylaştırır.',
      updatedAt: DateTime.now(),
    );
  }
}

enum CelestialObjectType { planet, star, moon, satellite, galaxy, nebula }

class CelestialObject {
  final String id, name, beginnerDescription;
  final CelestialObjectType type;
  final double magnitude, altitude, azimuth;
  final DateTime? riseTime, setTime, bestViewingTime;
  final bool isVisible;
  final Map<String, dynamic> proData;
  const CelestialObject({
    required this.id,
    required this.name,
    required this.type,
    required this.magnitude,
    required this.altitude,
    required this.azimuth,
    this.riseTime,
    this.setTime,
    this.bestViewingTime,
    required this.isVisible,
    required this.beginnerDescription,
    this.proData = const {},
  });
}

abstract class PlanetVisibilityService {
  Future<List<CelestialObject>> visiblePlanets(
    double latitude,
    double longitude,
    DateTime date,
  );
}

class CalculationPlanetVisibilityService implements PlanetVisibilityService {
  const CalculationPlanetVisibilityService();
  @override
  Future<List<CelestialObject>> visiblePlanets(
    double latitude,
    double longitude,
    DateTime date,
  ) async {
    final hour = date.hour + date.minute / 60;
    const data = [
      ('venus', 'Venüs', -3.9, 22.0, 250.0),
      ('mars', 'Mars', 1.2, 35.0, 145.0),
      ('jupiter', 'Jüpiter', -2.1, 48.0, 190.0),
      ('saturn', 'Satürn', .8, 18.0, 110.0),
    ];
    return [
      for (final p in data)
        CelestialObject(
          id: p.$1,
          name: p.$2,
          type: CelestialObjectType.planet,
          magnitude: p.$3,
          altitude: p.$4,
          azimuth: (p.$5 + longitude + hour * 2) % 360,
          bestViewingTime: DateTime(
            date.year,
            date.month,
            date.day,
            p.$1 == 'venus' ? 20 : 23,
          ),
          isVisible: p.$4 > 10,
          beginnerDescription: '${p.$2} is a bright naked-eye target.',
          proData: {'calculation': 'low-precision offline estimate'},
        ),
    ];
  }
}

class IssPass {
  final DateTime startTime;
  final double maxAltitude;
  final String direction, visibilityQuality, beginnerExplanation;
  final Duration duration;
  const IssPass({
    required this.startTime,
    required this.maxAltitude,
    required this.direction,
    required this.duration,
    required this.visibilityQuality,
    required this.beginnerExplanation,
  });
}

abstract class IssPassService {
  Future<List<IssPass>> passes(
    double latitude,
    double longitude,
    DateTime date,
  );
}

class MockIssPassService implements IssPassService {
  const MockIssPassService();
  @override
  Future<List<IssPass>> passes(
    double latitude,
    double longitude,
    DateTime date,
  ) async => [
    IssPass(
      startTime: DateTime(date.year, date.month, date.day, 21, 48),
      maxAltitude: 54,
      direction: 'southwest to northeast',
      duration: const Duration(minutes: 5),
      visibilityQuality: 'Good',
      beginnerExplanation:
          'Look for a bright, steady point moving quickly without blinking.',
    ),
  ];
}

class NotificationCandidate {
  final String title, body, eventType, priority;
  final DateTime scheduledTime;
  const NotificationCandidate({
    required this.title,
    required this.body,
    required this.eventType,
    required this.scheduledTime,
    required this.priority,
  });
}

class SmartOpportunityDetector {
  List<NotificationCandidate> detect({
    required WeatherVisibility weather,
    required List<CelestialObject> planets,
    required List<IssPass> issPasses,
  }) {
    final out = <NotificationCandidate>[];
    if (weather.observationQualityScore >= 75)
      out.add(
        NotificationCandidate(
          title: 'Great sky window tonight',
          body:
              'Visibility is ${weather.observationQualityScore}%. ${planets.take(2).map((e) => e.name).join(' and ')} are good targets.',
          eventType: 'visibility',
          scheduledTime: DateTime.now().add(const Duration(hours: 1)),
          priority: 'high',
        ),
      );
    if (issPasses.isNotEmpty)
      out.add(
        NotificationCandidate(
          title: 'ISS pass tonight',
          body: 'Look ${issPasses.first.direction} at the scheduled time.',
          eventType: 'iss',
          scheduledTime: issPasses.first.startTime.subtract(
            const Duration(minutes: 10),
          ),
          priority: 'high',
        ),
      );
    return out;
  }
}
