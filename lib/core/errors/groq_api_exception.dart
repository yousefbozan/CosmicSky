enum GroqErrorKind {
  invalidRequest,
  unauthorized,
  forbidden,
  rateLimited,
  service,
  timeout,
  connection,
  configuration,
  unknown,
}

class GroqApiException implements Exception {
  final GroqErrorKind kind;
  final String safeCode;
  const GroqApiException(this.kind, this.safeCode);

  String get userMessage => switch (kind) {
    GroqErrorKind.timeout => 'İstek zaman aşımına uğradı. Lütfen tekrar dene.',
    GroqErrorKind.rateLimited =>
      'Çok fazla istek gönderildi. Biraz sonra tekrar dene.',
    GroqErrorKind.configuration => 'Yapay zekâ yapılandırması bulunamadı.',
    GroqErrorKind.connection =>
      'Bağlantı kurulamadı. Demo yanıtı gösteriliyor.',
    _ => 'Yapay zekâ asistanına şu anda ulaşılamıyor.',
  };

  @override
  String toString() => 'GroqApiException($safeCode)';
}
