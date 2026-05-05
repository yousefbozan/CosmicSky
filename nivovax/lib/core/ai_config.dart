class AiConfig {
  static const String groqApiKey = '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';
  
  // Render'a yüklediğin backend URL'sini buraya yaz:
  static const String backendUrl = 'https://nivovax-ai.onrender.com/v1/chat/completions';
  
  // Direkt Groq mu yoksa Backend mi kullanılacak?
  static const bool useBackend = false; // Render'a yükledikten sonra bunu true yap!

  static String get baseUrl => useBackend ? backendUrl : groqBaseUrl;
  
  static const String groqBaseUrl = 'https://api.groq.com/openai/v1/chat/completions';
  static const String groqModel = 'llama-3.3-70b-versatile';
}
