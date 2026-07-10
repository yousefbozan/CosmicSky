class GroqConfig {
  static const apiKey = String.fromEnvironment('GROQ_API_KEY');
  static const model = String.fromEnvironment(
    'GROQ_MODEL',
    defaultValue: 'openai/gpt-oss-120b',
  );
  static const backendUrl = String.fromEnvironment('GROQ_BACKEND_URL');
  static const directEndpoint =
      'https://api.groq.com/openai/v1/chat/completions';
  static const timeout = Duration(seconds: 25);

  static bool get usesBackend => backendUrl.trim().isNotEmpty;
  static bool get canUseGroq => usesBackend || apiKey.trim().isNotEmpty;
  static Uri get endpoint =>
      Uri.parse(usesBackend ? backendUrl : directEndpoint);

  const GroqConfig._();
}
