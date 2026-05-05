import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';

class LocationService {
  Future<String?> getCurrentCity() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return 'Konum Kapalı';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return 'İzin Yok';
      }

      Position position = await Geolocator.getCurrentPosition();
      
      // Reverse Geocoding API (BigDataCloud is free for client-side without key for small usage)
      final url = 'https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=${position.latitude}&longitude=${position.longitude}&localityLanguage=tr';
      
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['city'] ?? data['locality'] ?? 'Bilinmiyor';
      }
      return 'Bilinmiyor';
    } catch (e) {
      debugPrint('Location Error: $e');
      return 'Hata';
    }
  }
}
