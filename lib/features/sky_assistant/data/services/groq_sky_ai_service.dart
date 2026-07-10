import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:stardust/core/config/groq_config.dart';
import 'package:stardust/core/errors/groq_api_exception.dart';
import 'package:stardust/features/sky_assistant/domain/entities/sky_chat_message.dart';
import 'package:stardust/features/sky_assistant/domain/services/sky_ai_service.dart';

class GroqSkyAiService implements SkyAiService {
  final http.Client client;
  GroqSkyAiService({http.Client? client}) : client = client ?? http.Client();
  static const _systemPrompt =
      'Sen CosmicSyk uygulamasının yapay zekâ destekli astronomi asistanısın. Her zaman doğal, anlaşılır ve bilimsel olarak doğru Türkçe cevap ver. Kullanıcının sorusuna doğrudan cevap ver. Her soruya aynı kalıp cevabı verme. Kullanıcının konumu, yerel zamanı, hava durumu, Ay fazı, görüş puanı, görülebilen gezegenler ve ISS geçiş bilgileri sağlanmışsa bunları kullan. Veri sağlanmamışsa bunu açıkça belirt ve olay uydurma. Astronomiyle astrolojiyi birbirine karıştırma. Başlangıç modunda sade anlat. Profesyonel modda gerektiğinde azimut, yükseklik, parlaklık ve gözlem zamanı gibi teknik bilgiler ekle. Kullanıcı başka bir dil istemedikçe yalnızca Türkçe cevap ver. Güneş gözlemi gibi riskli konularda güvenlik uyarısı ekle.';

  @override
  Future<String> complete({
    required List<SkyChatMessage> history,
    required AiSkyContext context,
  }) async {
    if (!GroqConfig.canUseGroq)
      throw const GroqApiException(
        GroqErrorKind.configuration,
        'groq_not_configured',
      );
    final messages = <Map<String, String>>[
      {
        'role': 'system',
        'content': '$_systemPrompt\n\n${AiContextBuilder.build(context)}',
      },
      for (final message in history.takeLast(20))
        {'role': message.role, 'content': message.text},
    ];
    try {
      final headers = <String, String>{'Content-Type': 'application/json'};
      if (!GroqConfig.usesBackend)
        headers['Authorization'] = 'Bearer ${GroqConfig.apiKey}';
      if (kDebugMode)
        debugPrint(
          'AI provider: Groq | Model: ${GroqConfig.model} | Request messages: ${messages.length}',
        );
      final response = await client
          .post(
            GroqConfig.endpoint,
            headers: headers,
            body: jsonEncode({
              'model': GroqConfig.model,
              'messages': messages,
              'temperature': .7,
              'max_completion_tokens': 900,
            }),
          )
          .timeout(GroqConfig.timeout);
      if (kDebugMode) debugPrint('Groq HTTP status: ${response.statusCode}');
      if (response.statusCode != 200) throw _fromStatus(response.statusCode);
      final result = parseResponseContent(response.body);
      if (kDebugMode) debugPrint('Groq fallback used: false');
      return result;
    } on TimeoutException {
      throw const GroqApiException(GroqErrorKind.timeout, 'groq_timeout');
    } on SocketException {
      throw const GroqApiException(GroqErrorKind.connection, 'groq_connection');
    } on GroqApiException {
      rethrow;
    } catch (_) {
      throw const GroqApiException(GroqErrorKind.unknown, 'groq_unknown');
    }
  }

  static String parseResponseContent(String body) {
    final root = jsonDecode(body) as Map<String, dynamic>;
    final choices = root['choices'] as List?;
    final message = choices?.isNotEmpty == true
        ? (choices!.first as Map<String, dynamic>)['message']
              as Map<String, dynamic>?
        : null;
    final content = message?['content'] as String?;
    if (content == null || content.trim().isEmpty)
      throw const GroqApiException(
        GroqErrorKind.service,
        'groq_empty_response',
      );
    return content.trim();
  }

  GroqApiException _fromStatus(int status) => switch (status) {
    400 => const GroqApiException(GroqErrorKind.invalidRequest, 'groq_400'),
    401 => const GroqApiException(GroqErrorKind.unauthorized, 'groq_401'),
    403 => const GroqApiException(GroqErrorKind.forbidden, 'groq_403'),
    429 => const GroqApiException(GroqErrorKind.rateLimited, 'groq_429'),
    >= 500 => const GroqApiException(GroqErrorKind.service, 'groq_5xx'),
    _ => const GroqApiException(GroqErrorKind.unknown, 'groq_http'),
  };
}

class AiContextBuilder {
  static String build(AiSkyContext c) {
    final lines = <String>[
      'Yerel saat: ${c.localTime.toLocal()}',
      'Deneyim modu: ${c.beginnerMode ? 'Başlangıç' : 'Profesyonel'}',
      'Yanıt dili: Türkçe',
    ];
    void add(String label, Object? value) {
      if (value != null && '$value'.trim().isNotEmpty)
        lines.add('$label: $value');
    }

    add('Konum', c.locationName);
    add('Hava durumu', c.weatherDescription);
    add(
      'Bulut oranı',
      c.cloudCoverPercent == null
          ? null
          : '%${c.cloudCoverPercent!.toStringAsFixed(0)}',
    );
    add(
      'Görüş puanı',
      c.visibilityScore == null
          ? null
          : '%${c.visibilityScore!.toStringAsFixed(0)}',
    );
    add('Ay fazı', c.moonPhaseName);
    add(
      'Görülebilen gezegenler',
      c.visiblePlanets.isEmpty ? null : c.visiblePlanets.join(', '),
    );
    add('En iyi gözlem aralığı', c.bestWindow);
    add('Yaklaşan ISS geçişi', c.issPass);
    return lines.join('\n');
  }
}

extension<T> on Iterable<T> {
  Iterable<T> takeLast(int count) {
    final list = toList();
    return list.skip(list.length > count ? list.length - count : 0);
  }
}
