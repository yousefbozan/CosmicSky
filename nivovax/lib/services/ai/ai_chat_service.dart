import '../../models/ai/ai_message.dart';
import '../../core/ai/chat_engine.dart';

class AiChatService {
  final ChatEngine _chatEngine;
  final List<AiMessage> _localMessages =
      []; // Local storage (gerçekte Firestore)

  AiChatService({required ChatEngine chatEngine}) : _chatEngine = chatEngine;

  Future<String> chat(String message, String? conversationId) async {
    // Geçmiş mesajları hazırla
    final List<Map<String, String>> history = _localMessages.map((m) => {
      'role': m.role,
      'content': m.content,
    }).toList();

    // Save user message locally
    final userMessage = AiMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: 'user',
      role: 'user',
      content: message,
      timestamp: DateTime.now(),
    );
    _localMessages.add(userMessage);

    // Get AI response
    final response = await _chatEngine.generateResponse(
      message: message,
      conversationId: conversationId,
      history: history,
    );

    // Save AI response locally
    final aiMessage = AiMessage(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      userId: 'user',
      role: 'assistant',
      content: response,
      timestamp: DateTime.now(),
    );
    _localMessages.add(aiMessage);

    return response;
  }

  List<AiMessage> getChatHistory() {
    return _localMessages;
  }
}
