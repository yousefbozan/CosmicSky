import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stardust/features/space_news/domain/entities/space_news_article.dart';
import 'package:stardust/features/space_news/domain/repositories/space_news_repository.dart';
import 'package:stardust/features/space_news/data/repositories/mock_space_news_repository.dart';

class ApiSpaceNewsRepository implements SpaceNewsRepository {
  final SharedPreferences _prefs;
  final MockSpaceNewsRepository _mockFallback;
  static const String _apiEndpoint =
      'https://api.spaceflightnewsapi.net/v4/articles/?limit=10';

  ApiSpaceNewsRepository(this._prefs)
    : _mockFallback = MockSpaceNewsRepository(_prefs);

  @override
  Future<List<SpaceNewsArticle>> getLatestNews() async {
    try {
      final response = await http
          .get(Uri.parse(_apiEndpoint))
          .timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            jsonDecode(response.body) as Map<String, dynamic>;
        final List<dynamic> results = data['results'] as List;

        final bookmarks = _prefs.getStringList('stardust_news_bookmarks') ?? [];

        return results.map((item) {
          final idString = item['id'].toString();
          return SpaceNewsArticle(
            id: 'api_$idString',
            title: item['title'] as String,
            summary: item['summary'] as String? ?? 'No details provided.',
            source: item['news_site'] as String? ?? 'Space Feed',
            url: item['url'] as String,
            imageUrl:
                item['image_url'] as String? ??
                'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=400',
            publishedAt: DateTime.parse(item['published_at'] as String),
            isBookmarked: bookmarks.contains('api_$idString'),
          );
        }).toList();
      }
    } catch (_) {
      // Fail silently and return cached/seeded mock entries
    }
    return _mockFallback.getLatestNews();
  }

  @override
  Future<List<SpaceNewsArticle>> getBookmarkedNews() {
    return _mockFallback.getBookmarkedNews();
  }

  @override
  Future<void> bookmarkArticle(String articleId) {
    return _mockFallback.bookmarkArticle(articleId);
  }

  @override
  Future<void> unbookmarkArticle(String articleId) {
    return _mockFallback.unbookmarkArticle(articleId);
  }
}
