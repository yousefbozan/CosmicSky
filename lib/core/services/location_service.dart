import 'dart:convert';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum LocationSource { device, manual, mock }

class UserLocation {
  final double latitude, longitude;
  final String cityName, countryName;
  final LocationSource source;
  final DateTime updatedAt;
  const UserLocation({
    required this.latitude,
    required this.longitude,
    required this.cityName,
    required this.countryName,
    required this.source,
    required this.updatedAt,
  });
  String get displayName =>
      [cityName, countryName].where((e) => e.isNotEmpty).join(', ');
  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'cityName': cityName,
    'countryName': countryName,
    'source': source.name,
    'updatedAt': updatedAt.toIso8601String(),
  };
  factory UserLocation.fromJson(Map<String, dynamic> j) => UserLocation(
    latitude: (j['latitude'] as num).toDouble(),
    longitude: (j['longitude'] as num).toDouble(),
    cityName: j['cityName'] as String? ?? '',
    countryName: j['countryName'] as String? ?? '',
    source: LocationSource.values.byName(j['source'] as String),
    updatedAt: DateTime.parse(j['updatedAt'] as String),
  );
}

abstract class LocationService {
  Future<UserLocation> current();
  Future<UserLocation> manual(double latitude, double longitude);
}

class MockLocationService implements LocationService {
  const MockLocationService();
  @override
  Future<UserLocation> current() async => UserLocation(
    latitude: 37.7749,
    longitude: -122.4194,
    cityName: 'San Francisco',
    countryName: 'USA',
    source: LocationSource.mock,
    updatedAt: DateTime.now(),
  );
  @override
  Future<UserLocation> manual(double latitude, double longitude) async =>
      UserLocation(
        latitude: latitude,
        longitude: longitude,
        cityName: 'Manual location',
        countryName: '',
        source: LocationSource.manual,
        updatedAt: DateTime.now(),
      );
}

class DeviceLocationService implements LocationService {
  final SharedPreferences prefs;
  const DeviceLocationService(this.prefs);
  static const _cacheKey = 'cache_location';
  @override
  Future<UserLocation> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled())
        throw Exception('Location services disabled');
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied)
        permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever)
        throw Exception('Location permission denied');
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
      var city = 'Current location', country = '';
      try {
        final places = await placemarkFromCoordinates(p.latitude, p.longitude);
        if (places.isNotEmpty) {
          city =
              places.first.locality ?? places.first.administrativeArea ?? city;
          country = places.first.country ?? '';
        }
      } catch (_) {}
      final value = UserLocation(
        latitude: p.latitude,
        longitude: p.longitude,
        cityName: city,
        countryName: country,
        source: LocationSource.device,
        updatedAt: DateTime.now(),
      );
      await _save(value);
      return value;
    } catch (_) {
      final cached = prefs.getString(_cacheKey);
      if (cached != null) {
        try {
          return UserLocation.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
        } catch (_) {}
      }
      rethrow;
    }
  }

  @override
  Future<UserLocation> manual(double latitude, double longitude) async {
    if (latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180)
      throw const FormatException('Coordinates are outside the valid range.');
    final value = UserLocation(
      latitude: latitude,
      longitude: longitude,
      cityName: 'Manual location',
      countryName: '',
      source: LocationSource.manual,
      updatedAt: DateTime.now(),
    );
    await _save(value);
    return value;
  }

  Future<void> _save(UserLocation value) =>
      prefs.setString(_cacheKey, jsonEncode(value.toJson()));
}

// Compatibility helpers for existing city-selection UI.
class LocationData {
  final double latitude, longitude;
  final String name;
  const LocationData({
    required this.latitude,
    required this.longitude,
    required this.name,
  });
}

class LocationCatalog {
  static const mockCities = [
    LocationData(
      latitude: 37.7749,
      longitude: -122.4194,
      name: 'San Francisco, USA',
    ),
    LocationData(
      latitude: 41.0082,
      longitude: 28.9784,
      name: 'Istanbul, Türkiye',
    ),
    LocationData(latitude: 51.5074, longitude: -0.1278, name: 'London, UK'),
  ];
}
