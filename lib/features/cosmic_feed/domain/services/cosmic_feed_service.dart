import 'package:stardust/features/cosmic_feed/domain/entities/cosmic_feed_item.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

abstract class CosmicFeedService {
  Future<List<CosmicFeedItem>> latest();
}

class LiveCosmicFeedService implements CosmicFeedService {
  final String apiKey;
  final SharedPreferences prefs;
  final http.Client client;
  LiveCosmicFeedService(this.apiKey, this.prefs, {http.Client? client})
    : client = client ?? http.Client();
  @override
  Future<List<CosmicFeedItem>> latest() async {
    try {
      final response = await client
          .get(
            Uri.https('api.nasa.gov', '/planetary/apod', {'api_key': apiKey}),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) throw Exception('NASA APOD unavailable');
      final j = jsonDecode(response.body) as Map<String, dynamic>;
      final item = CosmicFeedItem(
        id: 'apod_${j['date']}',
        title: j['title'] as String? ?? 'Astronomy Picture of the Day',
        category: 'NASA APOD',
        imageUrl: j['media_type'] == 'image'
            ? j['url'] as String? ?? ''
            : j['thumbnail_url'] as String? ?? '',
        summary: j['explanation'] as String? ?? '',
        whyItMatters:
            'A daily window into current astronomy, selected by NASA.',
        publishedAt: DateTime.tryParse(j['date'] as String? ?? ''),
        sourceName: 'NASA',
        sourceUrl: j['hdurl'] as String? ?? j['url'] as String?,
      );
      await prefs.setString('cache_cosmic_feed', jsonEncode([item.toJson()]));
      return [item];
    } catch (_) {
      final cached = prefs.getString('cache_cosmic_feed');
      if (cached != null) {
        try {
          return (jsonDecode(cached) as List)
              .map((e) => CosmicFeedItem.fromJson(e as Map<String, dynamic>))
              .toList();
        } catch (_) {}
      }
      return const MockCosmicFeedService().latest();
    }
  }
}

class MockCosmicFeedService implements CosmicFeedService {
  const MockCosmicFeedService();

  @override
  Future<List<CosmicFeedItem>> latest() async {
    return const [
      CosmicFeedItem(
        id: 'apod_placeholder',
        title: 'NASA Günün Astronomi Görseli',
        category: 'APOD',
        imageUrl:
            'https://images.unsplash.com/photo-1462331940025-496dfbfc7564?w=800',
        summary:
            'Bu geceyi daha geniş evrenle ilişkilendirmek için seçilmiş bir derin gökyüzü görüntüsü.',
        whyItMatters:
            'APOD, günlük eğitim ve duygusal bağlam için uygun bir içerik kaynağıdır.',
      ),
      CosmicFeedItem(
        id: 'meteor_shower',
        title: 'Yaklaşan Meteor Yağmuru',
        category: 'Meteor yağmuru',
        imageUrl:
            'https://images.unsplash.com/photo-1534796636912-3b95b3ab5986?w=800',
        summary:
            'En yüksek etkinlik, şehir ışıklarından uzaktaki karanlık gökyüzünde gece yarısından sonra bekleniyor.',
        whyItMatters:
            'Meteor yağmurları sabrı ödüllendirir ve ekipmansız başlangıç gözlemcileri için kolaydır.',
      ),
      CosmicFeedItem(
        id: 'iss_pass',
        title: 'ISS Geçiş Uyarısı',
        category: 'Uydu',
        imageUrl:
            'https://images.unsplash.com/photo-1446776811953-b23d57bd21aa?w=800',
        summary:
            'Bu hafta parlak bir Uluslararası Uzay İstasyonu geçişi gökyüzünden geçebilir.',
        whyItMatters:
            'ISS geçişleri kısa, parlak ve zamana duyarlı olduğundan uyarılar önemlidir.',
      ),
      CosmicFeedItem(
        id: 'moon_event',
        title: 'Ay Olayı',
        category: 'Ay',
        imageUrl:
            'https://images.unsplash.com/photo-1522030299830-16b8d3d049fe?w=800',
        summary:
            'Sonlandırıcı çizgisi Ay kraterlerini keskin kontrastla belirginleştirecek.',
        whyItMatters:
            'Ay, soluk cisimler görünmediğinde bile güvenilir bir gözlem hedefi sunar.',
      ),
    ];
  }
}
