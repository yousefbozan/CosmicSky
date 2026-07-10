import 'package:stardust/features/sky_assistant/domain/entities/sky_chat_message.dart';

class AiSkyContext {
  final String? locationName,
      weatherDescription,
      moonPhaseName,
      bestWindow,
      issPass;
  final DateTime localTime;
  final double? cloudCoverPercent, visibilityScore;
  final List<String> visiblePlanets;
  final bool beginnerMode;
  final String languageCode;
  const AiSkyContext({
    this.locationName,
    required this.localTime,
    this.weatherDescription,
    this.cloudCoverPercent,
    this.visibilityScore,
    this.moonPhaseName,
    this.visiblePlanets = const [],
    this.bestWindow,
    this.issPass,
    required this.beginnerMode,
    required this.languageCode,
  });
}

abstract class SkyAiService {
  Future<String> complete({
    required List<SkyChatMessage> history,
    required AiSkyContext context,
  });
}

class MockSkyAiService implements SkyAiService {
  const MockSkyAiService();
  @override
  Future<String> complete({
    required List<SkyChatMessage> history,
    required AiSkyContext context,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final question =
        history.where((m) => m.fromUser).lastOrNull?.text.toLowerCase() ?? '';
    final score = context.visibilityScore?.toStringAsFixed(0);
    final planets = context.visiblePlanets.isEmpty
        ? 'gezegen verisi bulunmuyor'
        : context.visiblePlanets.join(', ');
    final sky =
        '${score == null ? 'Canlı görüş verisine ulaşamadım.' : 'Bu gece görüş puanın %$score.'} Görülebilen hedefler: $planets. ${context.moonPhaseName == null ? '' : 'Ay ${context.moonPhaseName} evresinde.'}';
    if (question.contains('iss'))
      return 'Geçici çevrimdışı yanıt: ${context.issPass == null ? 'Yaklaşan ISS geçiş verisi bulunmuyor.' : 'Yaklaşan ISS geçişi: ${context.issPass}.'} ISS, yanıp sönmeden ilerleyen parlak bir nokta gibi görünür.';
    if (question.contains('ay'))
      return 'Geçici çevrimdışı yanıt: ${context.moonPhaseName == null ? 'Ay evresi verisi bulunmuyor.' : 'Ay şu anda ${context.moonPhaseName} evresinde.'} Ay ufka yakınken atmosferde daha uzun yol alan ışık nedeniyle turuncu görünebilir.';
    if (question.contains('plan') || question.contains('dakika'))
      return 'Geçici çevrimdışı gözlem planı: İlk iki dakika gözlerinizi karanlığa alıştırın. Sonra parlak gezegenleri inceleyin: $planets. Kalan sürede Ay’ı veya açık bir takımyıldızı gözlemleyin.';
    if (question.contains('gezegen') || question.contains('venüs'))
      return 'Geçici çevrimdışı yanıt: Görülebilen gezegen verileri: $planets. Hedefin yükseklik ve azimutunu Gökyüzü Haritası’ndan doğrulayın.';
    if (question.contains('hava') ||
        question.contains('görüş') ||
        question.contains('bulut'))
      return 'Geçici çevrimdışı yanıt: $sky ${context.weatherDescription == null ? '' : 'Hava durumu: ${context.weatherDescription}.'}';
    if (question.contains('teleskop') || question.contains('dürbün'))
      return 'Geçici çevrimdışı yanıt: Parlak Ay ve gezegenler için düşük büyütmeyle başlayın. Teleskobu güvenli bir Güneş filtresi olmadan Güneş’e kesinlikle yöneltmeyin.';
    return 'Geçici çevrimdışı astronomi yanıtı: $sky ${context.beginnerMode ? 'Önce parlak hedeflerle başlayın ve gözlerinizin karanlığa alışması için 10 dakika bekleyin.' : 'Azimut ve yükseklik değerlerini Gökyüzü Haritası üzerinden doğrulayın.'}';
  }
}
