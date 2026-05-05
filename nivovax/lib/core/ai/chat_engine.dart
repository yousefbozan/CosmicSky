import '../../services/ai/groq_service.dart';

class ChatEngine {
  final GroqService _groqService = GroqService();

  Future<String> generateResponse({
    required String message,
    String? conversationId,
    Map<String, dynamic>? context,
    List<Map<String, String>>? history,
  }) async {
    // Groq API'sini kullanarak yanıt üret
    return await _groqService.getChatResponse(message, history: history);
  }
}

