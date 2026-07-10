import 'package:http/http.dart' as http;
import 'dart:convert';

class AstronomicDataApiService {
  static const String _baseUrl = 'https://api.astronomicapi.com';
  final String apiKey;
  final String secret;
  const AstronomicDataApiService({this.apiKey = '', this.secret = ''});

  // Get Celestial Objects Positions
  Future<Map<String, dynamic>> getCelestialBodies({
    required double latitude,
    required double longitude,
    required DateTime date,
  }) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final response = await http
          .get(
            Uri.parse(
              '$_baseUrl/api/v2/bodies?latitude=$latitude&longitude=$longitude&from_date=$dateStr&to_date=$dateStr',
            ),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Basic $apiKey',
              'X-Secret': secret,
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(
          'Failed to load celestial bodies: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Celestial Bodies Error: $e');
    }
  }

  // Get Sky Map Data
  Future<Map<String, dynamic>> getSkyMap({
    required double latitude,
    required double longitude,
    required DateTime date,
    required double zoomLevel,
  }) async {
    try {
      final dateStr = date.toIso8601String();
      final response = await http
          .get(
            Uri.parse(
              '$_baseUrl/api/v2/skymap?latitude=$latitude&longitude=$longitude&date=$dateStr&zoom=$zoomLevel',
            ),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Basic $apiKey',
              'X-Secret': secret,
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to load sky map: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Sky Map Error: $e');
    }
  }

  // Get Events (Eclipses, Conjunctions, etc.)
  Future<Map<String, dynamic>> getAstronomicEvents({
    required double latitude,
    required double longitude,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    try {
      final fromStr = fromDate.toIso8601String().split('T')[0];
      final toStr = toDate.toIso8601String().split('T')[0];
      final response = await http
          .get(
            Uri.parse(
              '$_baseUrl/api/v2/events?latitude=$latitude&longitude=$longitude&from_date=$fromStr&to_date=$toStr',
            ),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Basic $apiKey',
              'X-Secret': secret,
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to load events: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Events Error: $e');
    }
  }

  // Get Planet Positions
  Future<Map<String, dynamic>> getPlanetPositions({
    required double latitude,
    required double longitude,
    required DateTime date,
  }) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final response = await http
          .get(
            Uri.parse(
              '$_baseUrl/api/v2/planets?latitude=$latitude&longitude=$longitude&date=$dateStr',
            ),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Basic $apiKey',
              'X-Secret': secret,
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(
          'Failed to load planet positions: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Planet Positions Error: $e');
    }
  }

  // Get Constellation Data
  Future<Map<String, dynamic>> getConstellation(
    String constellationName,
  ) async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/api/v2/constellations/$constellationName'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Basic $apiKey',
              'X-Secret': secret,
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to load constellation: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Constellation Error: $e');
    }
  }

  // Get ISS Position
  Future<Map<String, dynamic>> getISSPosition() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/api/v2/iss-position'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Basic $apiKey',
              'X-Secret': secret,
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to load ISS position: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('ISS Position Error: $e');
    }
  }
}
