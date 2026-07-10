import 'package:http/http.dart' as http;
import 'dart:convert';

class NasaApiService {
  static const String _baseUrl = 'https://api.nasa.gov';
  final String apiKey;
  const NasaApiService({this.apiKey = ''});

  // Get Astronomy Picture of the Day
  Future<Map<String, dynamic>> getApod() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/planetary/apod?api_key=$apiKey'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to load APOD: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('APOD Error: $e');
    }
  }

  // Get Near Earth Objects
  Future<Map<String, dynamic>> getNearEarthObjects() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/neo/rest/v1/neo/browse?api_key=$apiKey'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to load NEOs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('NEO Error: $e');
    }
  }

  // Get Mars Rover Images
  Future<Map<String, dynamic>> getMarsRoverPhotos(String rover) async {
    try {
      final response = await http
          .get(
            Uri.parse(
              '$_baseUrl/mars-photos/api/v1/rovers/$rover/latest_photos?api_key=$apiKey',
            ),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to load Mars photos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Mars Rover Error: $e');
    }
  }

  // Get Solar Flare Data
  Future<List<dynamic>> getSolarFlareData() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/DONKI/FLR?api_key=$apiKey'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data is List ? data : [];
      } else {
        throw Exception(
          'Failed to load solar flare data: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Solar Flare Error: $e');
    }
  }

  // Get Imagery Assets
  Future<Map<String, dynamic>> getImageryAssets(double lat, double lon) async {
    try {
      final response = await http
          .get(
            Uri.parse(
              '$_baseUrl/planetary/assets?lon=$lon&lat=$lat&api_key=$apiKey',
            ),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to load imagery: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Imagery Error: $e');
    }
  }
}
