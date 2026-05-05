import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'ai/groq_service.dart';

class CloudAiService {
  final GroqService _groqService = GroqService();

  Future<List<Map<String, dynamic>>> fetchRecommendations() async {
    try {
      final prompt = """
      Kullanıcı için 3 tane kitap önerisi yap. 
      Yanıtı SADECE aşağıdaki JSON formatında ver, başka hiçbir metin ekleme:
      [
        {"title": "Kitap Adı", "author": "Yazar Adı", "reason": "Neden önerildiği", "category": "Kategori"}
      ]
      Türler: Roman, Yazılım, Felsefe.
      """;
      final response = await _groqService.getChatResponse(prompt);
      
      // JSON'u temizle (bazı modeller markdown block ekleyebiliyor)
      String cleanJson = response;
      if (cleanJson.contains('```json')) {
        cleanJson = cleanJson.split('```json')[1].split('```')[0];
      } else if (cleanJson.contains('```')) {
        cleanJson = cleanJson.split('```')[1].split('```')[0];
      }
      
      final List<dynamic> decoded = jsonDecode(cleanJson.trim());
      return decoded.map((e) => e as Map<String, dynamic>).toList();
    } catch (e) {
      debugPrint("Beklenmedik AI Hatası: $e");
      return [];
    }
  }
}
