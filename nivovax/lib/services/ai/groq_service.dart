import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nivovax/services/security_service.dart';
import '../../core/ai_config.dart';

class GroqService {
  Future<String> getChatResponse(String message, {List<Map<String, String>>? history}) async {
    try {
      final List<Map<String, String>> messages = [
        {
          'role': 'system',
          'content': 'Sen Nivovax uygulamasının yardımsever AI asistanısın. Kullanıcılara kitap önerileri verir, okuma alışkanlıklarını geliştirmelerine yardımcı olur ve uygulama içindeki sorularını yanıtlarsın. Yanıtlarını samimi ve motive edici bir dille ver.',
        },
        if (history != null) ...history,
        {'role': 'user', 'content': message},
      ];

      return await _callApi(messages);
    } catch (e) {
      print('Groq Service Error: $e');
      return 'Bağlantı hatası oluştu. İnternetini kontrol edip tekrar deneyebilirsin.';
    }
  }

  Future<String> summarizeBook(String bookTitle, String author) async {
    final prompt = """
    Lütfen '$bookTitle' (Yazar: $author) adlı kitap hakkında kapsamlı bir özet ver. 
    Özet; kitabın ana temasını, önemli karakterlerini ve neden okunması gerektiğini içermeli. 
    Dil: Türkçe. Yanıtı doğrudan özet metni olarak ver, giriş cümlesi (İşte özet: vs.) kullanma.
    """;
    return await getChatResponse(prompt);
  }

  Future<String> generateBookContent(String bookTitle, String author) async {
    final prompt = """
    '$bookTitle' (Yazar: $author) adlı kitabın içeriğini (veya en azından ilk bölümünü/önemli bir kısmını) bulup getirir misin? 
    Eğer telif hakları nedeniyle tam metni veremiyorsan, kitabın en etkileyici kısımlarını ve detaylı bir bölüm analizini sun. 
    İçerik en az 2000 karakter civarında olsun ki kullanıcı okuma deneyimi yaşasın.
    Dil: Türkçe. Yanıtı doğrudan kitap içeriği olarak ver.
    """;
    return await getChatResponse(prompt);
  }

  Future<String> _callApi(List<Map<String, String>> messages) async {
    final secureKey = await SecurityService().getSecret('groq_api_key');
    final apiKey = (secureKey == null || secureKey == 'DECRYPTION_ERROR') 
        ? AiConfig.groqApiKey 
        : secureKey;

    final response = await http.post(
      Uri.parse(AiConfig.baseUrl),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': AiConfig.groqModel,
        'messages': messages,
        'temperature': 0.7,
        'max_tokens': 2048,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data['choices'][0]['message']['content'];
    } else {
      throw Exception('Groq API Error: ${response.statusCode}');
    }
  }
}
