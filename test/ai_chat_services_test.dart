import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:stardust/features/sky_assistant/data/services/groq_sky_ai_service.dart';
import 'package:stardust/features/sky_assistant/domain/entities/sky_chat_message.dart';
import 'package:stardust/features/sky_assistant/domain/services/sky_ai_service.dart';

void main() {
  final context = AiSkyContext(
    localTime: DateTime(2026, 7, 10, 22),
    visibilityScore: 82,
    visiblePlanets: const ['Venüs'],
    moonPhaseName: 'Hilal',
    issPass: '22.10',
    beginnerMode: true,
    languageCode: 'tr',
  );

  test('Groq cevabı choices[0].message.content alanından okunur', () {
    final body = jsonEncode({
      'choices': [
        {
          'message': {'content': 'Gerçek Türkçe yanıt'},
        },
      ],
    });
    expect(GroqSkyAiService.parseResponseContent(body), 'Gerçek Türkçe yanıt');
  });

  test('bağlam null değerleri dışarıda bırakır', () {
    final text = AiContextBuilder.build(context);
    expect(text, contains('Görüş puanı: %82'));
    expect(text, isNot(contains('null')));
  });

  test('mock servis farklı soru kategorilerine farklı yanıt verir', () async {
    Future<String> ask(String question) => const MockSkyAiService().complete(
      history: [
        SkyChatMessage(
          text: question,
          fromUser: true,
          createdAt: DateTime(2026),
        ),
      ],
      context: context,
    );
    final visible = await ask('Bu gece ne görebilirim?');
    final moon = await ask('Ay neden bazen turuncu görünür?');
    final plan = await ask('Bana beş dakikalık bir gözlem planı hazırla.');
    expect({visible, moon, plan}.length, 3);
    expect(moon, contains('turuncu'));
    expect(plan, contains('gözlem planı'));
  });
}
