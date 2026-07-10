import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stardust/features/space_news/domain/entities/space_news_article.dart';
import 'package:stardust/features/space_news/domain/repositories/space_news_repository.dart';
import 'package:stardust/core/localization/data_translations.dart';

class MockSpaceNewsRepository implements SpaceNewsRepository {
  final SharedPreferences _prefs;
  static const String _bookmarkKey = 'stardust_news_bookmarks';

  MockSpaceNewsRepository(this._prefs);

  List<SpaceNewsArticle> _buildMockNews() {
    // Get the current device locale
    final String locale = WidgetsBinding.instance.window.locale.languageCode;
    final String langCode = locale == 'tr' ? 'tr' : 'en';

    return [
      SpaceNewsArticle(
        id: 'news_1',
        title: DataTranslations.translate('news_title_1', langCode),
        summary: DataTranslations.translate('news_summary_1', langCode),
        source: DataTranslations.translate('news_source_1', langCode),
        url: 'https://www.nasa.gov',
        imageUrl:
            'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=400',
        publishedAt: DateTime.now().subtract(const Duration(hours: 4)),
      ),
      SpaceNewsArticle(
        id: 'news_2',
        title: DataTranslations.translate('news_title_2', langCode),
        summary: DataTranslations.translate('news_summary_2', langCode),
        source: DataTranslations.translate('news_source_2', langCode),
        url: 'https://www.esa.int',
        imageUrl:
            'https://images.unsplash.com/photo-1506703719100-a0f3a48c0f86?w=400',
        publishedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      SpaceNewsArticle(
        id: 'news_3',
        title: DataTranslations.translate('news_title_3', langCode),
        summary: DataTranslations.translate('news_summary_3', langCode),
        source: DataTranslations.translate('news_source_3', langCode),
        url: 'https://www.nasa.gov',
        imageUrl:
            'https://images.unsplash.com/photo-1614313913007-2b4ae8ce32d6?w=400',
        publishedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      SpaceNewsArticle(
        id: 'news_4',
        title: DataTranslations.translate('news_title_4', langCode),
        summary: DataTranslations.translate('news_summary_4', langCode),
        source: DataTranslations.translate('news_source_4', langCode),
        url: 'https://spacex.com',
        imageUrl:
            'https://images.unsplash.com/photo-1541185933-ef5d8ed016c2?w=400',
        publishedAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
  }

  List<String> _getBookmarkedIds() {
    final rawList = _prefs.getStringList(_bookmarkKey);
    return rawList ?? [];
  }

  @override
  Future<List<SpaceNewsArticle>> getLatestNews() async {
    final bookmarks = _getBookmarkedIds();
    final staticNews = _buildMockNews();
    return staticNews.map((article) {
      return article.copyWith(isBookmarked: bookmarks.contains(article.id));
    }).toList();
  }

  @override
  Future<List<SpaceNewsArticle>> getBookmarkedNews() async {
    final bookmarks = _getBookmarkedIds();
    final staticNews = _buildMockNews();
    return staticNews
        .where((article) => bookmarks.contains(article.id))
        .map((article) => article.copyWith(isBookmarked: true))
        .toList();
  }

  @override
  Future<void> bookmarkArticle(String articleId) async {
    final bookmarks = _getBookmarkedIds();
    if (!bookmarks.contains(articleId)) {
      bookmarks.add(articleId);
      await _prefs.setStringList(_bookmarkKey, bookmarks);
    }
  }

  @override
  Future<void> unbookmarkArticle(String articleId) async {
    final bookmarks = _getBookmarkedIds();
    if (bookmarks.contains(articleId)) {
      bookmarks.remove(articleId);
      await _prefs.setStringList(_bookmarkKey, bookmarks);
    }
  }
}
