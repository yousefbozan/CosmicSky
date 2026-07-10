import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:stardust/core/errors/groq_api_exception.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/core/providers/service_providers.dart';
import 'package:stardust/core/utils/astronomy_utils.dart';
import 'package:stardust/features/sky_assistant/domain/entities/sky_chat_message.dart';
import 'package:stardust/features/sky_assistant/domain/services/sky_ai_service.dart';

class AiChatState {
  final List<SkyChatMessage> messages;
  final bool isSending;
  final String? errorMessage, lastQuestion;
  final int requestId;
  const AiChatState({
    this.messages = const [],
    this.isSending = false,
    this.errorMessage,
    this.lastQuestion,
    this.requestId = 0,
  });
  AiChatState copyWith({
    List<SkyChatMessage>? messages,
    bool? isSending,
    String? errorMessage,
    bool clearError = false,
    String? lastQuestion,
    int? requestId,
  }) => AiChatState(
    messages: messages ?? this.messages,
    isSending: isSending ?? this.isSending,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    lastQuestion: lastQuestion ?? this.lastQuestion,
    requestId: requestId ?? this.requestId,
  );
}

class AiChatController extends Notifier<AiChatState> {
  @override
  AiChatState build() => AiChatState(
    messages: [
      SkyChatMessage(
        id: 'welcome',
        text:
            'Merhaba, ben CosmicSyk gökyüzü asistanıyım. Bu gece görülebilen gök cisimlerini, en iyi gözlem saatlerini veya astronomiyle ilgili merak ettiklerini bana sorabilirsin.',
        fromUser: false,
        createdAt: DateTime.now(),
      ),
    ],
  );

  Future<void> send(String rawQuestion) async {
    final question = rawQuestion.trim();
    if (question.isEmpty || state.isSending) return;
    final id = state.requestId + 1;
    final user = SkyChatMessage(
      id: 'user_$id',
      text: question,
      fromUser: true,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(
      messages: [...state.messages, user],
      isSending: true,
      clearError: true,
      lastQuestion: question,
      requestId: id,
    );
    try {
      final context = await _buildContext();
      final response = await ref
          .read(skyAiServiceProvider)
          .complete(
            history: state.messages.where((m) => m.id != 'welcome').toList(),
            context: context,
          );
      if (state.requestId != id) return;
      state = state.copyWith(
        messages: [
          ...state.messages,
          SkyChatMessage(
            id: 'assistant_$id',
            text: response,
            fromUser: false,
            createdAt: DateTime.now(),
          ),
        ],
        isSending: false,
        clearError: true,
      );
    } on GroqApiException catch (error) {
      if (kDebugMode)
        debugPrint('Groq fallback used: true | Reason: ${error.safeCode}');
      if (state.requestId != id) return;
      final fallback = await const MockSkyAiService().complete(
        history: state.messages,
        context: await _buildContext(),
      );
      state = state.copyWith(
        messages: [
          ...state.messages,
          SkyChatMessage(
            id: 'fallback_$id',
            text: fallback,
            fromUser: false,
            createdAt: DateTime.now(),
          ),
        ],
        isSending: false,
        errorMessage: error.userMessage,
      );
    } catch (_) {
      if (state.requestId == id)
        state = state.copyWith(
          isSending: false,
          errorMessage: 'Yapay zekâ asistanına şu anda ulaşılamıyor.',
        );
    }
  }

  void cancel() =>
      state = state.copyWith(isSending: false, requestId: state.requestId + 1);
  void clear() => state = build();
  Future<void> retry() async {
    final q = state.lastQuestion;
    if (q == null) return;
    final messages = [...state.messages];
    if (messages.isNotEmpty && messages.last.fromUser == false)
      messages.removeLast();
    if (messages.isNotEmpty && messages.last.fromUser) messages.removeLast();
    state = state.copyWith(
      messages: messages,
      isSending: false,
      clearError: true,
    );
    await send(q);
  }

  Future<AiSkyContext> _buildContext() async {
    final lat = double.tryParse(ref.read(userLatitudeProvider)) ?? 37.7749,
        lon = double.tryParse(ref.read(userLongitudeProvider)) ?? -122.4194;
    final now = DateTime.now();
    final weather = await ref.read(weatherVisibilityProvider.future);
    final moon = await ref.read(moonPhaseDataProvider.future);
    final planets = await ref.read(visiblePlanetsProvider.future);
    final passes = await ref.read(issPassServiceProvider).passes(lat, lon, now);
    final phase = AstronomyUtils.calculateMoonPhase(now);
    final window = ref
        .read(observationWindowServiceProvider)
        .calculate(
          date: now,
          latitude: lat,
          longitude: lon,
          moonPhase: phase,
          visibilityScore: weather.observationQualityScore.toDouble(),
          beginnerMode: ref.read(beginnerModeProvider),
        );
    return AiSkyContext(
      locationName: ref.read(userLocationNameProvider),
      localTime: now,
      weatherDescription: weather.weatherDescription,
      cloudCoverPercent: weather.cloudCoverPercent,
      visibilityScore: weather.observationQualityScore.toDouble(),
      moonPhaseName: moon.phaseName,
      visiblePlanets: planets
          .where((p) => p.isVisible)
          .map(
            (p) =>
                '${p.name} (yükseklik ${p.altitude.toStringAsFixed(0)}°, azimut ${p.azimuth.toStringAsFixed(0)}°, kadir ${p.magnitude})',
          )
          .toList(),
      bestWindow: '${window.bestStartTime}–${window.bestEndTime}',
      issPass: passes.isEmpty
          ? null
          : '${DateFormat.Hm().format(passes.first.startTime)}; ${passes.first.direction}; en yüksek ${passes.first.maxAltitude.toStringAsFixed(0)}°',
      beginnerMode: ref.read(beginnerModeProvider),
      languageCode: ref.read(appLanguageCodeProvider),
    );
  }
}

final aiChatControllerProvider =
    NotifierProvider<AiChatController, AiChatState>(AiChatController.new);
