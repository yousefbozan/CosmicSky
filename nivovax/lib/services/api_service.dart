import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Backend URL (gerçek IP adresi, emülatör yok)
  static const String baseUrl = 'http://192.168.1.107:3000';

  static Future<List<dynamic>> getComments(
    String bookId, {
    http.Client? client,
  }) async {
    final http.Client httpClient = client ?? http.Client();
    final bool shouldClose = client == null;
    try {
      final response = await httpClient.get(
        Uri.parse('$baseUrl/comments/$bookId'),
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Yorumlar yüklenemedi: ${response.statusCode}');
      }
    } catch (e) {
      print('Yorumları çekerken hata oluştu: $e');
      return [];
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  static Future<String> getBookText(
    String bookId, {
    http.Client? client,
  }) async {
    final http.Client httpClient = client ?? http.Client();
    final bool shouldClose = client == null;
    try {
      final response = await httpClient.get(
        Uri.parse('$baseUrl/books/$bookId/text'),
      );
      if (response.statusCode == 200) {
        final body = response.body;
        final trimmed = body.trimLeft();
        if (!trimmed.startsWith('{') && !trimmed.startsWith('[')) {
          return body;
        }

        final result = json.decode(body);
        if (result is String) return result;
        if (result is Map<String, dynamic>) {
          if (result['text'] is String) return result['text'];
          if (result['content'] is String) return result['content'];
          if (result['pages'] is List) {
            return List<String>.from(result['pages']).join('\n\n');
          }
        }
      }
    } catch (e) {
      print('Kitap metni çekerken hata oluştu: $e');
    } finally {
      if (shouldClose) httpClient.close();
    }
    return '';
  }

  static Future<bool> postComment(
    dynamic bookId,
    String userName,
    String comment, {
    http.Client? client,
  }) async {
    final http.Client httpClient = client ?? http.Client();
    final bool shouldClose = client == null;
    try {
      final response = await httpClient.post(
        Uri.parse('$baseUrl/comments'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'bookId': bookId.toString(),
          'userName': userName,
          'comment': comment,
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('Yorum gönderilirken hata oluştu: $e');
      return false;
    } finally {
      if (shouldClose) httpClient.close();
    }
  }
}
