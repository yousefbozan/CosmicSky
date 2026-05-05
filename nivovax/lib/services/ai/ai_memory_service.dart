import '../../core/ai/memory_engine.dart';

class AiMemoryService {
  final MemoryEngine _memoryEngine;

  AiMemoryService({required MemoryEngine memoryEngine}) 
      : _memoryEngine = memoryEngine;

  Future<void> saveMemory({
    required String userId,
    required String type,
    required String content,
    Map<String, dynamic>? metadata,
  }) async {
    await _memoryEngine.processMemory(
      userId: userId,
      type: type,
      content: content,
      metadata: metadata,
    );
  }

  List<Map<String, dynamic>> getMemories({
    required String userId,
    String? type,
    int limit = 10,
  }) {
    return _memoryEngine.retrieveMemories(
      userId: userId,
      type: type,
      limit: limit,
    );
  }
}
